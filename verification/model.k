import std;
import observe_redact from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let policy = ["token", "secret"];
    let names = ["token", "TOKEN", "secreT", "t\\u006fken", "tokens", "msg"];
    let values = ["null", "123", "false", "\"s\"", "[1,2]", "{\"p\":1}"];
    var n = 0;
    for key in 6 { for value in 6 { for broken in 2 { for size in 3 {
        var record = str("{\"nested\":[{\"", names[key], "\":", values[value], "}]}");
        let gold = str("!{\"nested\":[{\"", names[key], "\":", if key < 4 { "\"[REDACTED]\"" } else { values[value] }, "}]}");
        if broken == 1 { record.pop(); }
        var out = str("!"); var hits = 99;
        let rc = observe_redact::mask_fields(record, policy, gold.len + size - 1, out, hits); let ok = broken == 0 && size > 0;
        law(n, ok, rc == 0, if ok { out[..] == gold[..] && hits == (if key < 4 { 1 } else { 0 }) } else { out[..] == "!" && hits == 99 }); n += 1;
    } } } }
}
