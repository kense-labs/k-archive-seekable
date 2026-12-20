namespace archive_seekable_core;

import std;

fn overlap(a0: i64, a1: i64, b0: i64, b1: i64) -> i64, i64 {
    let lo = max(a0, b0);
    let hi = min(a1, b1);
    return lo, hi;
}
