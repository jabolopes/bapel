pub module bapel.os

imports {
  bapel.collections
  bapel.core
  bapel.region
}

impls {
  "os_impl.h"
}

extern {
  pub exec: forall ['r: Region] (RegionHandle 'r, String, Ptr (Vec String)) -> (i64, String 'r)
  pub monotonic_now_ns: () -> i64
  pub add_infer_ns: i64 -> ()
  pub add_typecheck_ns: i64 -> ()
  pub infer_total_ns: () -> i64
  pub typecheck_total_ns: () -> i64
}
