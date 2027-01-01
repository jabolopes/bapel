pub module bapel.sync

imports {
  bapel.core
  bapel.region
}

impls {
  "sync_impl.h"
}

extern {
  pub type Mutex ['r: Region, 'a]

  impl ['r: Region, 'a] (Mutex 'r 'a) {
    fn mk(reg: RegionHandle 'r, val: 'a) -> Mutex 'r 'a
    fn lock ['ret](self: Self, f: Ptr 'a -> 'ret) -> 'ret
  }

  pub type SyncRegion ['p: Region, 't: Region -> Type]

  impl ['p: Region, 't: Region -> Type] (SyncRegion 'p 't) {
    fn mk(parent: RegionHandle 'p, init: forall ['c: Region] RegionHandle 'c -> 't 'c) -> SyncRegion 'p 't
    fn lock ['ret](self: Self, f: forall ['c: Region] RegionHandle 'c -> Ptr ('t 'c) -> 'ret) -> 'ret
  }
}
