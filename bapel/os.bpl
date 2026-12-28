module bapel.os

imports {
  bapel.collections
  bapel.core
  bapel.region
}

impls {
  "os_impl.h"
}

extern {
  pub exec: forall ['r: Region, 'c: Region, 'a: Region, 'b: Region] (RegionHandle 'r, String 'c, Ptr (Vec 'a (String 'b))) -> (i64, String 'r)
  pub monotonic_now_ns: () -> i64
  pub add_infer_ns: i64 -> ()
  pub add_typecheck_ns: i64 -> ()
  pub infer_total_ns: () -> i64
  pub typecheck_total_ns: () -> i64
}
