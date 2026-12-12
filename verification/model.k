import std;
import net_ip from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 256 { let ip = str("10.0.0.", i);
        law(i, i >= 64 && i < 128, net_ip::contains_ip("10.0.0.64/26", ip), !net_ip::contains_ip("::/0", ip)); }
}
