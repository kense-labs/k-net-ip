import std;
import net_ip from "..";

fn main() {
    assert(net_ip::contains_ip("2001:db8::/32", "2001:db8::a") && !net_ip::contains_ip("::1/128", "::2"));
    assert(net_ip::contains_ip("0.0.0.0/0", "127.0.0.1") && !net_ip::contains_ip("1.2.3.4/32", "1.2.3.04"));
    print("E2E OK");
}
