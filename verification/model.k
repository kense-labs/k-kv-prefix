import std;
import kv_prefix from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let keys = ["\0", "\0\xff", "a", "a\0", "a\xfe", "a\xff", "a\xff\0", "b", "\xfe", "\xff", "\xff\0", "\xff\xff"];
    let prefixes = ["", "\0", "\0\xff", "a", "a\0", "a\xfe", "a\xff", "b", "c", "\xfe", "\xff", "\xff\xff"];
    var log = str(""); var ops = str(""); var k = 0;
    for x in keys.len { let i = keys.len - 1 - x; assert(prefix_log::add_op(ops, keys[i], str(i), false) == 0); }
    assert(prefix_log::commit_batch(log, 0, 1, ops) == 0);
    ops.clear(); for i in keys.len { if i % 2 == 0 { assert(prefix_log::add_op(ops, keys[i], "", true) == 0); } }
    assert(prefix_log::commit_batch(log, 1, 2, ops) == 0);
    for prefix in prefixes {
        var high = str(""); assert(kv_prefix::bounds(prefix, high) == 0);
        for key in keys {
            let match_key = compare(key, prefix) >= 0 && (high.len == 0 || compare(key, high) < 0);
            law(k, starts_with(key, prefix), match_key, true); k += 1;
        }
        for t in 5 { for mode in 3 {
            let rev = t - 1; var rows: kv_prefix::Entry[>..] = [kv_prefix::Entry { 1, 2, 3, 99 }];
            var copy = str(log); if mode == 1 { copy.pop(); } if mode == 2 { copy[0] ^= 1; }
            let rc = kv_prefix::prefix_range(copy, rev, prefix, rows);
            let code = if rev < 0 { 1 } else if mode == 1 { 4 } else if mode == 2 { 2 } else if rev > 2 { 8 } else { 0 };
            var post = rows.len == 1 && rows[0].revision == 99;
            if code == 0 {
                post = true; var j = 0;
                for i in keys.len { if rev == 0 || (rev == 2 && i % 2 == 0) || !starts_with(keys[i], prefix) { continue; }
                    post = post && j < rows.len && copy[rows[j].key..rows[j].value] == keys[i] && copy[rows[j].value..rows[j].end] == str(i) && rows[j].revision == 1; j += 1;
                }
                post = post && rows.len == j;
            }
            law(k, code == 0, rc == 0, rc == code && post); k += 1;
        } }
    }
}
