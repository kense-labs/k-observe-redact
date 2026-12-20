import std;
import observe_redact from "..";
fn main() {
    let policy = ["authorization", "token", "password"];
    let record = "{\"Authorization\":\"test\",\"meta\":[{\"to\\u006ben\":{\"nested\":true}},{\"password\":null}],\"tokens\":7}";
    var out = str(""); var count = 0;
    assert(observe_redact::mask_fields(record, policy, 4096, out, count) == 0 && count == 3);
    assert(out[..] == "{\"Authorization\":\"[REDACTED]\",\"meta\":[{\"to\\u006ben\":\"[REDACTED]\"},{\"password\":\"[REDACTED]\"}],\"tokens\":7}");
    let old = str(out);
    assert(observe_redact::mask_fields("{\"token\":1,\"to\\u006ben\":2}", policy, 4096, out, count) == 1 && count == 3 && out[..] == old[..]);
    assert(observe_redact::mask_fields(record, policy, out.len, out, count) == 3 && out[..] == old[..]);
    var copy = str(""); assert(observe_redact::mask_fields(old, policy, 4096, copy, count) == 0 && copy[..] == old[..]);
    var u_out = str(""); var u_cnt = 0;
    assert(observe_redact::mask_fields("{\"note\":\"café中😀\",\"token\":\"sec\"}", policy, 4096, u_out, u_cnt) == 0 && u_cnt == 1);
    print("E2E OK");
}
