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

  // TODO: Move mutex_mk back to Mutex.mk once cpp/term.bpl excludes Region
  // params when splitting impl_tparams vs method_tparams on inherent calls.
  pub mutex_mk: forall ['r: Region, 'a] (RegionHandle 'r, 'a) -> Mutex 'r 'a

  impl ['r: Region, 'a] (Mutex 'r 'a) {
    fn lock ['ret](self: Self, f: Ptr 'a -> 'ret) -> 'ret
  }
}
