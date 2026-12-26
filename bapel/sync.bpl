module bapel.sync

imports {
  bapel.core
}

impls {
  "sync_impl.h"
}

extern {
  pub type Mutex ['a]

  impl ['a] (Mutex 'a) {
    fn mk(val: 'a) -> Mutex 'a
    fn lock ['r](self: Self, f: Ptr 'a -> 'r) -> 'r
  }
}
