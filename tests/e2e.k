import std;
import archive_seekable from "..";

fn main() {
    let backing = "xxABCyyDEFzz";
    var idx = archive_seekable::SeekIndex { .. };
    assert(archive_seekable::add_frame(idx, 2, 3)); // "ABC" -> [0..3)
    assert(archive_seekable::add_frame(idx, 7, 3)); // "DEF" -> [3..6)

    var sl = archive_seekable::ReadSlice { .. };
    assert(archive_seekable::read_at(idx, backing, 1, 4, sl) == 0);
    assert(sl.data[..] == "BCDE" && sl.frames_touched == 2);

    let rc_o = archive_seekable::read_at(idx, backing, 4, 4, sl);
    assert(rc_o == 1 && archive_seekable::seekable_diagnostic(rc_o) == "out_of_range");

    // Invalid frame, >63 req_len, corrupt backing bounds & diagnostic
    assert(!archive_seekable::add_frame(idx, -1, 3));
    var big = archive_seekable::SeekIndex { .. };
    assert(archive_seekable::add_frame(big, 0, 100));
    assert(archive_seekable::read_at(big, backing, 0, 64, sl) == 1);
    assert(archive_seekable::read_at(idx, "hi", 0, 3, sl) == 2);
    assert(archive_seekable::seekable_diagnostic(2) == "corrupt_frame_table");
    print("E2E OK");
}
