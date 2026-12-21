namespace observe_redact;
import std;
import .internal.redact_tree;
inline fn redact_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid log record"; } if rc == 2 { return "invalid field policy"; } return "output full";
}
inline fn folded(c: u8) -> u8 { return if c >= 65 && c <= 90 { c + 32 } else { c }; }
inline fn equal_key(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    for i in a.len { if folded(a[i]) != folded(b[i]) { return false; } } return true;
}
// Input is one JSON object without literal line breaks. On failure never forward the input.
fn mask_fields(line: const u8[:], fields: const (const u8[:])[:], limit: i64, out: u8[>..]&, masked: i64&) -> i64 {
    if fields.len == 0 || fields.len > 64 { return 2; }
    for f in fields { if f.len < 1 || f.len > 128 { return 2; } }
    if line.len > 262144 { return 1; }
    for c in line { if c == 10 || c == 13 { return 1; } }
    var nodes: redact_tree::Node[>..] = []; var keys = str(""); var path = str(""); var offset = 0;
    if redact_tree::parse(line, 48, nodes, keys, path, offset) != 0 || nodes.len == 0 || nodes[0].kind != 123 { return 1; }
    var buf = str(""); var start = 0; var pos = 1; var hits = 0;
    let nlen = nodes.len; let klen = keys.len; let llen = line.len;
    while pos >= 0 && pos < nlen {
        let node = nodes[pos]; var found = false;
        if node.parent >= 0 && node.parent < nlen && nodes[node.parent].kind == 123 && node.key >= 0 && node.end_key >= node.key && node.end_key <= klen {
            let k = keys[node.key..node.end_key];
            for field in fields { if equal_key(k, field) { found = true; break; } }
        }
        if found && start >= 0 && start <= node.start && node.start <= llen {
            buf.append(line[start..node.start]); buf.append("\"[REDACTED]\""); start = node.stop; pos = node.next; hits += 1;
        } else { pos += 1; }
    }
    if start >= 0 && start <= llen { buf.append(line[start..]); }
    if limit < out.len || buf.len > limit - out.len { return 3; }
    out.append(buf); masked = hits; return 0;
}
