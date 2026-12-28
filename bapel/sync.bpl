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

  pub type SyncRegion ['p: Region, 't: Region -> Type]

  pub sync_region_mk: forall ['p: Region, 't: Region -> Type] (
    RegionHandle 'p,
    forall ['c: Region] RegionHandle 'c -> 't 'c
  ) -> SyncRegion 'p 't

  pub sync_region_lock: forall ['p: Region, 't: Region -> Type, 'ret] (
    SyncRegion 'p 't,
    forall ['c: Region] RegionHandle 'c -> Ptr ('t 'c) -> 'ret
  ) -> 'ret
}
