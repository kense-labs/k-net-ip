import std;
import net_ip from "..";

fn main() {
    assert(net_ip::contains_ip("2001:db8::/32", "2001:db8::a") && !net_ip::contains_ip("::1/128", "::2"));
    assert(net_ip::contains_ip("0.0.0.0/0", "127.0.0.1") && !net_ip::contains_ip("1.2.3.4/32", "1.2.3.04"));
    var t = net_ip::Ranger { .. }; var rows: net_ip::Match[>..] = []; var old = -5;
    for family in 2 {
        let ip = if family == 0 { "10.42.1.7" } else { "fd00:42::7" };
        let max = if family == 0 { 32 } else { 128 };
        for i in (max + 1) {
            let width = max - i;
            assert(net_ip::insert(t, str(ip, "/", width), width) == 0);
        }
        assert(net_ip::containing_networks(t, ip, rows) == 0 && rows.len == max + 1);
        for i in rows.len { assert(rows[i].bits == i && rows[i].value == i); }
        assert(net_ip::containing_networks(t, if family == 0 { "10.42.1.6" } else { "fd00:42::6" }, rows) == 0 && rows.len == max);
        assert(net_ip::remove(t, str(ip, "/", max + 1), old) == 2 && old == -5);
        for i in (max + 1) { assert(net_ip::remove(t, str(ip, "/", i), old) == 0 && old == i); }
        assert(t.size == 0 && t.roots[family] == -1);
        old = -5;
    }
    assert(t.nodes.len == 129);
    for i in 4096 {
        let cidr = str("10.42.", i / 256, ".", i % 256, "/32");
        assert(net_ip::insert(t, cidr, i) == 0);
    }
    let peak = t.nodes.len;
    for pass in 2 {
        for i in 4096 {
            let id = (i * 107) % 4096;
            let ip = str("10.42.", id / 256, ".", id % 256);
            assert(net_ip::containing_networks(t, ip, rows) == 0 && rows.len == 1 && rows[0].value == id);
            let cidr = str(ip, "/32");
            assert(net_ip::remove(t, cidr, old) == 0 && old == id);
            if pass == 0 { assert(net_ip::insert(t, cidr, id) == 0); }
        }
    }
    assert(t.size == 0 && t.nodes.len == peak);
    assert(net_ip::insert(t, "fd00::1/64", 23) == 0);
    assert(net_ip::insert(t, "fd00::a/64", -1) == 0 && t.size == 1);
    assert(net_ip::containing_networks(t, "fd00::7", rows) == 0 && rows.len == 1 && rows[0].value == -1);
    for bad in split(":::1,1:::,::2::3,ffff::1:2:3:4:5:6:7,fe80::2%lo,127.0.01.2,256.1.1.1", ',') {
        assert(net_ip::ip_diagnostic(net_ip::containing_networks(t, bad, rows)) == "invalid address");
        assert(rows.len == 1 && rows[0].value == -1);
    }
    assert(net_ip::insert(t, "::/129", 8) == 2 && net_ip::insert(t, "127.0.0.1/+2", 8) == 2 && t.size == 1);
    var second = net_ip::Ranger { .. };
    assert(net_ip::insert(second, "fd00::/64", 77) == 0);
    assert(net_ip::remove(t, "fd00::/65", old) == 3);
    assert(net_ip::containing_networks(second, "fd00::7", rows) == 0 && rows.len == 1 && rows[0].value == 77);
    assert(net_ip::containing_networks(t, "fd00::7", rows) == 0 && rows.len == 1 && rows[0].value == -1);
    for rc in 5 { assert(net_ip::ip_diagnostic(rc).len > 0); }
    print("E2E OK");
}
