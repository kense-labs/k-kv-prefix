namespace kv_prefix;
import std;
import .internal.prefix_log;
struct Entry { key: i64, value: i64, end: i64, revision: i64 }
inline fn prefix_diagnostic(rc: i64) -> const u8[:] {
    if rc == 8 { return "future revision"; } if rc == 9 { return "empty logical key"; } return prefix_log::batch_diagnostic(rc);
}
// Return [prefix,upper) in unsigned byte ordering. Empty upper denotes infinity.
inline fn bounds(prefix: const u8[:], upper: u8[>..]&) -> i64 {
    if prefix.len > 4096 { return 1; }
    var n = prefix.len; while n > 0 && prefix[n - 1] == 255 { n -= 1; }
    upper.clear(); if n > 0 { upper.append(prefix[..n - 1]); upper.push(prefix[n - 1] + 1); } return 0;
}
// Encode the scope length to keep scopes disjoint even when the names overlap.
inline fn scoped_key(scope: const u8[:], key: const u8[:], out: u8[>..]&) -> i64 {
    if scope.len == 0 || scope.len > 255 || key.len + scope.len + 1 > 4096 { return 1; }
    out.clear(); out.push(scope.len as u8); out.append(scope); out.append(key); return 0;
}
fn prefix_range(log: const u8[:], at: i64, prefix: const u8[:], out: Entry[>..]&) -> i64 {
    var high: u8[>..] = []; if bounds(prefix, high) != 0 || at < 0 { return 1; }
    var state = prefix_log::Recovery { .. }; var all: prefix_log::Row[>..] = [];
    let code = prefix_log::replay(log, all, state); if code != 0 { return code; } if state.torn { return 4; }
    if at > state.latest { return 8; }
    var live: prefix_log::Row[>..] = [];
    prefix_log::range_rows(log, all, at, prefix, high, live);
    out.clear(); for item in live { out.push(Entry { item.key, item.value, item.end, item.revision }); } return 0;
}
fn scoped_range(log: const u8[:], at: i64, scope: const u8[:], prefix: const u8[:], out: Entry[>..]&) -> i64 {
    var low:  u8[>..]    = []; if scoped_key(scope, prefix, low) != 0 { return 1; }
    var rows: Entry[>..] = []; let code = prefix_range(log, at, low, rows); if code != 0 { return code; }
    let skip = scope.len + 1;
    for row in rows { if row.key + skip >= row.value { return 9; } }
    out.clear(); for r in rows { out.push(Entry { r.key + skip, r.value, r.end, r.revision }); } return 0;
}
