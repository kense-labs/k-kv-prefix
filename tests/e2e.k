import std;
import kv_prefix from "..";
import os;
fn fixture() -> u8[>..] {
    let path = str("kv-", random_seed()); var log = str(""); var ops = str("");
    assert(prefix_log::add_op(ops, "ns/b", "old", false) == 0);
    assert(prefix_log::add_op(ops, "ns/a", "", false) == 0);
    assert(prefix_log::add_op(ops, "ns2/x", "other", false) == 0);
    assert(prefix_log::commit_file(path, log, 0, 2, ops) == 0);
    let before = str(log); ops.clear();
    assert(prefix_log::add_op(ops, "ns/b", "new", false) == 0);
    assert(prefix_log::add_op(ops, "ns/a", "", true) == 0);
    let valid = str(ops); assert(prefix_log::add_op(ops, "ns/a", "again", false) == 0);
    assert(prefix_log::commit_file(path, log, 2, 5, ops) == 6 && log[..] == before[..]);
    var disk = str(""); assert(read_file(path, disk) && disk[..] == before[..]);
    assert(prefix_log::commit_file(path, log, 2, 5, valid) == 0);
    var rows: prefix_log::Row[>..] = []; assert(prefix_log::range_at(log, 2, "ns/", "ns0", rows) == 0 && rows.len == 2);
    assert(log[rows[0].key..rows[0].value] == "ns/a" && rows[0].end == rows[0].value && log[rows[1].value..rows[1].end] == "old");
    assert(prefix_log::range_at(log, 5, "ns/", "ns0", rows) == 0 && rows.len == 1 && log[rows[0].value..rows[0].end] == "new");
    assert(prefix_log::range_at(log, 5, "z", "", rows) == 0 && rows.len == 0);
    assert(write_file(path, log[..log.len - 1])); disk.clear(); assert(read_file(path, disk) && delete_file(path));
    var state = prefix_log::Recovery { .. }; assert(prefix_log::replay(disk, rows, state) == 0 && state.torn && state.latest == 2 && rows.len == 3 && state.valid == before.len);
    assert(prefix_log::commit_batch(disk, 2, 5, valid) == 4);
    var recovered = str(disk[..state.valid]); assert(prefix_log::commit_batch(recovered, 2, 5, valid) == 0 && recovered[..] == log[..]); return recovered;
}
fn main() {
    var log = fixture(); var out: kv_prefix::Entry[>..] = [];
    assert(kv_prefix::prefix_range(log, 5, "ns/", out) == 0 && out.len == 1 && log[out[0].key..out[0].value] == "ns/b" && out[0].revision == 5);
    var ops = str("");
    for scope in ["pod", "pod/a", "pod\0"] {
        for name in ["a", "a/b", "a\xff", "b"] {
            var key = str(""); assert(kv_prefix::scoped_key(scope, name, key) == 0 && prefix_log::add_op(ops, key, scope, false) == 0);
        }
    }
    assert(prefix_log::commit_batch(log, 5, 6, ops) == 0);
    for scope in ["pod", "pod/a", "pod\0"] {
        assert(kv_prefix::scoped_range(log, 6, scope, "a", out) == 0 && out.len == 3);
        for row in out { assert(log[row.value..row.end] == scope && row.revision == 6); }
        assert(log[out[2].key..out[2].value] == "a\xff");
    }
    assert(kv_prefix::scoped_range(log, 6, "", "", out) == 1 && out.len == 3);
    assert(kv_prefix::prefix_range(log, 7, "", out) == 8 && out.len == 3);
    for rc in 9 { assert(kv_prefix::prefix_diagnostic(rc).len > 0); }
    assert(kv_prefix::prefix_diagnostic(8) == "future revision"); print("E2E OK");
}
