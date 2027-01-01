pub module bapel.fs

imports {
  bapel.collections
  bapel.core
  bapel.region
}

impls {
  "fs_impl.h"
}

extern {
  pub exists: String -> bool
  pub is_directory: String -> bool
  pub list_dir: forall ['r: Region] (RegionHandle 'r, String) -> Vec 'r (String 'r)
  pub create_directories: String -> bool
  pub remove: String -> bool
  pub copy: (String, String) -> bool
  pub current_path: forall ['r: Region] RegionHandle 'r -> String 'r
  pub set_current_path: String -> bool
  pub extension: forall ['r: Region] (RegionHandle 'r, String) -> String 'r
  pub parent_path: forall ['r: Region] (RegionHandle 'r, String) -> String 'r
  pub stem: forall ['r: Region] (RegionHandle 'r, String) -> String 'r
  pub join: forall ['r: Region] (RegionHandle 'r, String, String) -> String 'r
  pub lexically_normal: forall ['r: Region] (RegionHandle 'r, String) -> String 'r
  pub read_file: forall ['r: Region] (RegionHandle 'r, String) -> Optional (String 'r)
  pub write_file: (String, String) -> bool
}
