namespace archive_seekable;

import std;
import .internal.archive_seekable_core;

struct FrameEntry {
    raw_off: i64 = 0,
    raw_len: i64 = 0,
    log_off: i64 = 0,
    log_len: i64 = 0,
}

struct SeekIndex {
    frames:    FrameEntry[8] = [FrameEntry { .. }; 8],
    count:     i64           = 0,
    total_len: i64           = 0,
}

struct ReadSlice {
    data:           u8[..63] = "",
    frames_touched: i64      = 0,
}

inline fn seekable_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "out_of_range"; }
    return "corrupt_frame_table";
}

inline fn add_frame(idx: SeekIndex&, raw_off: i64, len: i64) -> bool {
    if idx.count >= 8 || raw_off < 0 || len <= 0 {
        return false;
    }
    idx.frames[(idx.count) & 7] = FrameEntry { raw_off: raw_off, raw_len: len, log_off: idx.total_len, log_len: len };
    idx.count += 1;
    idx.total_len += len;
    return true;
}

inline fn reset_index(idx: SeekIndex&) {
    idx.count = 0;
    idx.total_len = 0;
}

inline fn frame_count(idx: const SeekIndex&) -> i64 {
    return idx.count;
}

inline fn total_size(idx: const SeekIndex&) -> i64 {
    return idx.total_len;
}

inline fn frame_for_offset(idx: const SeekIndex&, offset: i64) -> i64 {
    if offset < 0 || offset >= idx.total_len {
        return -1;
    }
    for i in idx.count {
        let f = idx.frames[i & 7];
        if offset >= f.log_off && offset < f.log_off + f.log_len {
            return i;
        }
    }
    return -1;
}

inline fn validate_index(idx: const SeekIndex&, backing_len: i64) -> i64 {
    for i in idx.count {
        let f = idx.frames[i & 7];
        if f.raw_off < 0 || f.raw_len <= 0 || f.raw_off + f.raw_len > backing_len {
            return 2;
        }
    }
    return 0;
}

inline fn read_at(idx: SeekIndex&, backing: const u8[:], offset: i64, req_len: i64, out: ReadSlice&) -> i64 {
    out.data = "";
    out.frames_touched = 0;
    if offset < 0 || req_len <= 0 || offset + req_len > idx.total_len || req_len > 63 {
        return 1;
    }
    var buf:     u8[63] = [0; 63];
    var blen:    i64    = 0;
    var touched: i64    = 0;
    let req_end = offset + req_len;
    let back_len = backing.len;
    for i in idx.count {
        let f = idx.frames[i & 7];
        let lo, hi = archive_seekable_core::overlap(offset, req_end, f.log_off, f.log_off + f.log_len);
        if hi > lo {
            let chunk = hi - lo;
            let local_st = f.raw_off + (lo - f.log_off);
            if local_st + chunk > back_len {
                return 2;
            }
            for j in chunk {
                buf[blen + j] = backing[local_st + j];
            }
            blen += chunk;
            touched += 1;
        }
    }
    out.data = buf[0..blen];
    out.frames_touched = touched;
    return 0;
}
