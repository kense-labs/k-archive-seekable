import std;
import archive_seekable from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let backing = "_012_345_";
    let logical = "012345";
    var idx = archive_seekable::SeekIndex { .. };
    assert(archive_seekable::add_frame(idx, 1, 3));
    assert(archive_seekable::add_frame(idx, 5, 3));

    var n: i64 = 0;
    for off in 0..8 {
        for rlen in 1..5 {
            let expected = off + rlen <= 6;
            var sl = archive_seekable::ReadSlice { .. };
            let rc = archive_seekable::read_at(idx, backing, off, rlen, sl);
            let actual = rc == 0;
            let post = if expected {
                sl.data[..] == logical[off..off + rlen] && sl.frames_touched >= 1
            } else {
                sl.frames_touched == 0 && rc != 0
            };
            law(n, expected, actual, post);
            n += 1;
        }
    }
    let meta_ok = archive_seekable::frame_count(idx) == 2 &&
                  archive_seekable::total_size(idx) == 6 &&
                  archive_seekable::frame_for_offset(idx, 0) == 0 &&
                  archive_seekable::frame_for_offset(idx, 4) == 1 &&
                  archive_seekable::frame_for_offset(idx, 6) == -1 &&
                  archive_seekable::validate_index(idx, backing.len) == 0 &&
                  archive_seekable::validate_index(idx, 4) == 2;
    archive_seekable::reset_index(idx);
    law(n, true, meta_ok, meta_ok && archive_seekable::frame_count(idx) == 0);
}
