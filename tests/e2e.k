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
    print("E2E OK");
}
