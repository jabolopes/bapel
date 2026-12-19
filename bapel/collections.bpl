module bapel.collections

imports {
  bapel.core
  bapel.region
}

impls {
  "collections_impl.h"
}

extern {
  pub type Slice ['r: Region, 'a] = struct { data: 'r.Ptr 'a, len: i64 }
  impl ['r: Region, 'a] (Slice 'r 'a) {
    fn size(s: Slice 'r 'a) -> i64
    fn get(s: Slice 'r 'a, i: i64) -> 'a
  }

  pub type MutSlice ['r: Region, 'a] = struct { data: 'r.MutPtr 'a, len: i64 }
  impl ['r: Region, 'a] (MutSlice 'r 'a) {
    fn size(s: MutSlice 'r 'a) -> i64
    fn get(s: MutSlice 'r 'a, i: i64) -> 'a
    fn set(s: MutSlice 'r 'a, i: i64, v: 'a) -> ()
  }

  pub type Vec ['r: Region, 'a]
  impl ['r: Region, 'a] (Vec 'r 'a) {
    fn empty() -> Vec 'r 'a
    fn mk(r: RegionHandle 'r) -> Vec 'r 'a
    fn push(v: Ptr (Vec 'r 'a), elem: 'a) -> bool
    fn pop_back(v: Ptr (Vec 'r 'a)) -> ()
    fn size(v: Ptr (Vec 'r 'a)) -> i64
    fn get(v: Ptr (Vec 'r 'a), i: i64) -> 'a
    fn get_ptr(v: Ptr (Vec 'r 'a), i: i64) -> 'r.MutPtr 'a
    fn set(v: Ptr (Vec 'r 'a), i: i64, elem: 'a) -> ()
    fn sort(v: Ptr (Vec 'r 'a)) -> ()
    fn as_slice(v: Ptr (Vec 'r 'a)) -> Slice 'r 'a
    fn as_mut_slice(v: Ptr (Vec 'r 'a)) -> MutSlice 'r 'a
  }

  pub type Map ['r: Region, 'k, 'v]
  impl ['r: Region, 'k, 'v] (Map 'r 'k 'v) {
    fn mk(r: RegionHandle 'r) -> Map 'r 'k 'v
    fn insert(m: Ptr (Map 'r 'k 'v), k: 'k, v: 'v) -> bool
    fn contains(m: Ptr (Map 'r 'k 'v), k: Ptr 'k) -> bool
    fn remove(m: Ptr (Map 'r 'k 'v), k: Ptr 'k) -> bool
    fn get(m: Ptr (Map 'r 'k 'v), k: Ptr 'k) -> Optional 'v
    fn size(m: Ptr (Map 'r 'k 'v)) -> i64
    fn keys(m: Ptr (Map 'r 'k 'v)) -> Vec 'r 'k
  }

  pub type Set ['r: Region, 'k]
  impl ['r: Region, 'k] (Set 'r 'k) {
    fn mk(r: RegionHandle 'r) -> Set 'r 'k
    fn insert(s: Ptr (Set 'r 'k), k: 'k) -> bool
    fn contains(s: Ptr (Set 'r 'k), k: Ptr 'k) -> bool
    fn remove(s: Ptr (Set 'r 'k), k: Ptr 'k) -> bool
    fn size(s: Ptr (Set 'r 'k)) -> i64
    fn values(s: Ptr (Set 'r 'k)) -> Vec 'r 'k
  }
}

pub type VecIter ['r: Region, 'a] = struct {
  vec: Vec 'r 'a,
  idx: i64
}

impl ['r: Region, 'a] Iterator 'a for (VecIter 'r 'a) {
  fn next(self: &Self) -> Optional 'a {
    let i = self.idx;
    if i < self.vec.size () {
      self.idx <- i + 1;
      Optional::some (self.vec.get i)
    } else {
      Optional::none ()
    }
  }
}

impl ['r: Region, 'a] Iterable (VecIter 'r 'a) for (Vec 'r 'a) {
  fn iter(self: &Self) -> VecIter 'r 'a {
    struct { vec = *self, idx = 0 }
  }
}

pub type VecPtrIter ['r: Region, 'a] = struct {
  vec: Vec 'r 'a,
  idx: i64
}

impl ['r: Region, 'a] Iterator ('r.MutPtr 'a) for (VecPtrIter 'r 'a) {
  fn next(self: &Self) -> Optional ('r.MutPtr 'a) {
    let i = self.idx;
    if i < self.vec.size () {
      self.idx <- i + 1;
      Optional::some (self.vec.get_ptr i)
    } else {
      Optional::none ()
    }
  }
}

impl ['r: Region, 'a] IterablePtr (VecPtrIter 'r 'a) for (Vec 'r 'a) {
  fn iter_ptr(self: &Self) -> VecPtrIter 'r 'a {
    struct { vec = *self, idx = 0 }
  }
}
