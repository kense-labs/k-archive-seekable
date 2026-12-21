namespace archive_seekable_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn overlap(a0: i64, a1: i64, b0: i64, b1: i64) -> i64, i64 {
    let lo = max(a0, b0);
    let hi = min(a1, b1);
    return lo, hi;
}
