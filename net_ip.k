namespace net_ip;

import std;

fn parse(s: const u8[:], out: u8[:]) -> i64 {
    if s.len == 0 || s.len > 39 || out.len < 16 { return 0; }
    if !contains(s, ':') {
        if ends_with(s, ".") { return 0; } var n = 0;
        for part in split(s, '.') { if part.len == 0 || part.len > 3 || n >= 4 || (part.len > 1 && part[0] == '0') { return 0; }
            var x = 0; for c in part { if c < '0' || c > '9' { return 0; } x = x * 10 + c - 48; } if x > 255 { return 0; } out[n] = x as u8; n += 1; }
        return if n == 4 { 4 } else { 0 }; }
    let left, right, gap = split_once(s, "::"); var count = 0;
    for i in 16 { out[i] = 0; }
    for side in 2 { let text = if side == 0 { left } else { right };
        if text.len == 0 { continue; } if text[0] == ':' || ends_with(text, ":") { return 0; }
        var part_count = 1; for c in text { if c == ':' { part_count += 1; } }
        if count + part_count > 8 { return 0; }
        var j = if side == 0 { 0 } else { 8 - part_count };
        for part in split(text, ':') { if part.len == 0 || part.len > 4 { return 0; } var x = 0;
            for c in part { let d = ascii::hex_value(c); if d < 0 { return 0; } x = x * 16 + d; }
            out[2 * j] = (x >> 8) as u8; out[2 * j + 1] = x as! u8; j += 1; count += 1; } }
    if (gap && count < 8) || (!gap && count == 8) { return 16; } return 0;
}
inline fn prefix(cidr: const u8[:], data: u8[:], width: i64&) -> i64 {
    if cidr.len > 43 { return 1; }
    let base, mask, has = split_once(cidr, '/');
    let n = parse(base, data);
    if n == 0 { return 1; }
    if !has || mask.len == 0 || mask.len > 3 { return 2; }
    var bits = 0;
    for c in mask {
        if c < '0' || c > '9' { return 2; }
        bits = bits * 10 + c - 48;
    }
    if bits > n * 8 { return 2; }
    width = bits;
    return 0;
}
fn bit_at(data: const u8[:], pos: i64) -> i64 {
    return ((data[pos / 8] as i64) >> (7 - pos % 8)) & 1;
}
inline fn contains_ip(cidr: const u8[:], ip: const u8[:]) -> bool {
    var a: u8[16] = [0; 16]; var b: u8[16] = [0; 16]; var width = 0;
    if prefix(cidr, a, width) != 0 || parse(ip, b) == 0 || contains(ip, ':') != contains(cidr, ':') { return false; }
    for i in width { if bit_at(a, i) != bit_at(b, i) { return false; } }
    return true;
}
inline fn ip_diagnostic(code: i64) -> const u8[:] {
    if code == 0 { return "ok"; }
    if code == 1 { return "invalid address"; }
    if code == 2 { return "invalid prefix length"; }
    if code == 3 { return "prefix not found"; }
    return "unknown";
}

struct Branch { child: i64[2] = [-1; 2], present: bool = false, value: i64 = 0 }
struct Ranger { roots: i64[2] = [-1; 2], free: i64 = -1, size: i64 = 0, nodes: Branch[>..] = [] }
struct Match { bits: i64, value: i64 }

fn allocate(t: Ranger&) -> i64 {
    let node = Branch { .. };
    if t.free == -1 { t.nodes.push(node); return t.nodes.len - 1; }
    let id = t.free;
    t.free = t.nodes[id].child[0];
    t.nodes[id] = node;
    return id;
}

fn insert(t: Ranger&, cidr: const u8[:], value: i64) -> i64 {
    var addr: u8[16] = [0; 16]; var width = 0;
    let rc = prefix(cidr, addr, width);
    if rc != 0 { return rc; }
    let family = if contains(cidr, ':') { 1 } else { 0 };
    var id = t.roots[family];
    if id < 0 { id = allocate(t); t.roots[family] = id; }
    for i in width {
        let bit = bit_at(addr, i);
        var next = t.nodes[id].child[bit];
        if next < 0 { next = allocate(t); t.nodes[id].child[bit] = next; }
        id = next;
    }
    if !t.nodes[id].present { t.size += 1; }
    t.nodes[id].present = true;
    t.nodes[id].value = value;
    return 0;
}

fn remove(t: Ranger&, cidr: const u8[:], old: i64&) -> i64 {
    var addr: u8[16] = [0; 16]; var width = 0;
    let rc = prefix(cidr, addr, width);
    if rc != 0 { return rc; }
    let family = if contains(cidr, ':') { 1 } else { 0 };
    var path: i64[129] = [-1; 129];
    var id = t.roots[family];
    for i in width {
        if id < 0 { return 3; }
        path[i] = id;
        id = t.nodes[id].child[bit_at(addr, i)];
    }
    if id < 0 || !t.nodes[id].present { return 3; }
    old = t.nodes[id].value;
    t.nodes[id].present = false;
    t.size -= 1;
    // Recycle only the empty suffix. A removed parent may still have routes below it.
    var depth = width;
    while !t.nodes[id].present && t.nodes[id].child[0] < 0 && t.nodes[id].child[1] < 0 {
        t.nodes[id].child[0] = t.free;
        t.free = id;
        if depth == 0 { t.roots[family] = -1; break; }
        depth -= 1;
        id = path[depth];
        t.nodes[id].child[bit_at(addr, depth)] = -1;
    }
    return 0;
}

fn containing_networks(t: const Ranger&, ip: const u8[:], out: Match[>..]&) -> i64 {
    var addr: u8[16] = [0; 16];
    let n = parse(ip, addr);
    if n == 0 { return 1; }
    var id = t.roots[if n == 4 { 0 } else { 1 }];
    out.clear();
    for depth in (n * 8 + 1) {
        if id < 0 { break; }
        if t.nodes[id].present { out.push(Match { bits: depth, value: t.nodes[id].value }); }
        if depth == n * 8 { break; }
        id = t.nodes[id].child[bit_at(addr, depth)];
    }
    return 0;
}
