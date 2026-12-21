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

    // frame_count, total_size, frame_for_offset, validate_index, reset_index
    assert(archive_seekable::frame_count(idx) == 2 && archive_seekable::total_size(idx) == 6);
    assert(archive_seekable::frame_for_offset(idx, 0) == 0);
    assert(archive_seekable::frame_for_offset(idx, 4) == 1);
    assert(archive_seekable::frame_for_offset(idx, 6) == -1);
    assert(archive_seekable::validate_index(idx, backing.len) == 0);
    assert(archive_seekable::validate_index(idx, 4) == 2);
    archive_seekable::reset_index(idx);
    assert(archive_seekable::frame_count(idx) == 0 && archive_seekable::total_size(idx) == 0);
    print("E2E OK");
}
