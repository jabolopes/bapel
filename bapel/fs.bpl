module bapel.fs

imports {
  bapel.core
  bapel.region
}

impls {
  "fs_impl.h"
}

extern {
  pub exists: forall ['p: Region] String 'p -> bool
  pub create_directories: forall ['p: Region] String 'p -> bool
  pub remove: forall ['p: Region] String 'p -> bool
  pub copy: forall ['a: Region, 'b: Region] (String 'a, String 'b) -> bool
  pub current_path: forall ['r: Region] RegionHandle 'r -> String 'r
  pub set_current_path: forall ['p: Region] String 'p -> bool
  pub extension: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
  pub parent_path: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
  pub stem: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
  pub join: forall ['r: Region, 'a: Region, 'b: Region] (RegionHandle 'r, String 'a, String 'b) -> String 'r
  pub lexically_normal: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> String 'r
  pub read_file: forall ['r: Region, 'p: Region] (RegionHandle 'r, String 'p) -> Optional (String 'r)
  pub write_file: forall ['p: Region, 'c: Region] (String 'p, String 'c) -> bool
}
