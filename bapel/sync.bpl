module bapel.sync

imports {
  bapel.core
  bapel.region
}

impls {
  "sync_impl.h"
}

extern {
  pub type Mutex ['r: Region, 'a]

  pub mutex_mk: forall ['r: Region, 'a] (RegionHandle 'r, 'a) -> Mutex 'r 'a

  impl ['r: Region, 'a] (Mutex 'r 'a) {
    fn lock ['ret](self: Self, f: Ptr 'a -> 'ret) -> 'ret
  }
}
