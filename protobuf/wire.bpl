pub module protobuf.wire

imports {
  bapel.core
  bapel.region
}

impls {
  "wire_impl.h"
}

flags {
  "-lprotobuf"
}

extern {
  pub type WireWriter ['r: Region]
  impl ['r: Region] (WireWriter 'r) {
    fn mk(reg: RegionHandle 'r) -> WireWriter 'r
    fn write_varint(self: &Self, field_num: i32, val: i64) -> ()
    fn write_i32(self: &Self, field_num: i32, val: i32) -> ()
    fn write_bool(self: &Self, field_num: i32, val: bool) -> ()
    fn write_string(self: &Self, field_num: i32, val: String) -> ()
    fn finish ['o: Region] (self: &Self, reg: RegionHandle 'o) -> String 'o
  }

  pub type WireReader
  impl WireReader {
    fn mk(bytes: String) -> WireReader
    fn read_tag(self: &Self) -> i32
    fn read_varint(self: &Self) -> i64
    fn read_i32(self: &Self) -> i32
    fn read_bool(self: &Self) -> bool
    fn read_string ['r: Region] (self: &Self, reg: RegionHandle 'r) -> String 'r
    fn skip_field(self: &Self, tag: i32) -> bool
  }

  pub wire_tag_field_number: i32 -> i32
}
