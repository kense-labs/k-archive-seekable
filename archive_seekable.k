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

inline fn read_at(idx: SeekIndex&, backing: const u8[:], offset: i64, req_len: i64, out: ReadSlice&) -> i64 {
    out = ReadSlice { .. };
    if offset < 0 || req_len <= 0 || offset + req_len > idx.total_len {
        return 1;
    }
    if req_len > 63 {
        return 1;
    }
    var buf:     u8[>..] = [];
    var touched: i64     = 0;
    let req_end = offset + req_len;
    for i in idx.count {
        let f = idx.frames[(i) & 7];
        let lo, hi = archive_seekable_core::overlap(offset, req_end, f.log_off, f.log_off + f.log_len);
        if hi > lo {
            let local_st = f.raw_off + (lo - f.log_off);
            let local_en = local_st + (hi - lo);
            if local_en > backing.len {
                return 2;
            }
            buf.append(archive_seekable_core::_k_sub(backing[..], local_st, local_en));
            touched += 1;
        }
    }
    out = ReadSlice { data: buf[..], frames_touched: touched };
    return 0;
}
