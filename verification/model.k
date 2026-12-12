import std;
import net_ip from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 256 { let ip = str("10.0.0.", i);
        law(i, i >= 64 && i < 128, net_ip::contains_ip("10.0.0.64/26", ip), !net_ip::contains_ip("::/0", ip)); }
    // Six actions per step: put/remove for a parent, its child and a disjoint IPv6 host.
    for trace in 1296 {
        var t = net_ip::Ranger { .. };
        var rows:  net_ip::Match[>..] = [];
        var slots: i64[3]             = [0; 3];
        var code = trace; var post = true;
        for step in 4 {
            let action = code % 6; code = code / 6;
            let index = action % 3;
            let route = if index == 0 { "10.42.5.1/16" } else { if index == 1 { "10.42.5.1/32" } else { "fd00::1/128" } };
            if action < 3 {
                slots[index] = step + 1;
                if net_ip::insert(t, route, step + 1) != 0 { post = false; }
            } else {
                var old = -1;
                let rc = net_ip::remove(t, route, old);
                if slots[index] == 0 { if rc != 3 || old != -1 { post = false; } }
                else { if rc != 0 || old != slots[index] { post = false; } }
                slots[index] = 0;
            }
            var size = 0;
            for x in slots { if x != 0 { size += 1; } }
            if net_ip::insert(t, "10.42.0.0/33", 99) != 2 || t.size != size { post = false; }
            for query in 3 {
                let ip = if query == 0 { "10.42.5.1" } else { if query == 1 { "10.42.9.2" } else { "fd00::1" } };
                if net_ip::containing_networks(t, ip, rows) != 0 { post = false; }
                var count = 0;
                for j in 3 {
                    if slots[j] == 0 || (j == 0 && query == 2) || (j == 1 && query != 0) || (j == 2 && query != 2) { continue; }
                    let bits = if j == 0 { 16 } else { if j == 1 { 32 } else { 128 } };
                    if count >= rows.len || rows[count].bits != bits || rows[count].value != slots[j] { post = false; }
                    count += 1;
                }
                if rows.len != count { post = false; }
            }
        }
        let rc = net_ip::containing_networks(t, "10.42.5.1", rows);
        law(256 + trace, slots[0] != 0 || slots[1] != 0, rows.len > 0, post && rc == 0);
    }
}
