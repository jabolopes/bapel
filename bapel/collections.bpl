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
    fn get_ptr(s: Slice 'r 'a, i: i64) -> 'r.Ptr 'a
  }

  pub type MutSlice ['r: Region, 'a] = struct { data: 'r.MutPtr 'a, len: i64 }
  impl ['r: Region, 'a] (MutSlice 'r 'a) {
    fn size(s: MutSlice 'r 'a) -> i64
    fn get(s: MutSlice 'r 'a, i: i64) -> 'a
    fn get_ptr(s: MutSlice 'r 'a, i: i64) -> 'r.MutPtr 'a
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

  pub type MapIter ['r: Region, 'k, 'v]
  impl ['r: Region, 'k, 'v] (MapIter 'r 'k 'v) {
    fn next_entry(it: Ptr (MapIter 'r 'k 'v)) -> Optional ('k, 'v)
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
    fn make_iter(m: Ptr (Map 'r 'k 'v)) -> MapIter 'r 'k 'v
  }

  pub type SetIter ['r: Region, 'k]
  impl ['r: Region, 'k] (SetIter 'r 'k) {
    fn next_elem(it: Ptr (SetIter 'r 'k)) -> Optional 'k
  }

  pub type Set ['r: Region, 'k]
  impl ['r: Region, 'k] (Set 'r 'k) {
    fn mk(r: RegionHandle 'r) -> Set 'r 'k
    fn insert(s: Ptr (Set 'r 'k), k: 'k) -> bool
    fn contains(s: Ptr (Set 'r 'k), k: Ptr 'k) -> bool
    fn remove(s: Ptr (Set 'r 'k), k: Ptr 'k) -> bool
    fn size(s: Ptr (Set 'r 'k)) -> i64
    fn values(s: Ptr (Set 'r 'k)) -> Vec 'r 'k
    fn make_iter(s: Ptr (Set 'r 'k)) -> SetIter 'r 'k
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

pub type SliceIter ['r: Region, 'a] = struct {
  slice: Slice 'r 'a,
  idx: i64
}

impl ['r: Region, 'a] Iterator 'a for (SliceIter 'r 'a) {
  fn next(self: &Self) -> Optional 'a {
    let i = self.idx;
    if i < self.slice.size () {
      self.idx <- i + 1;
      Optional::some (self.slice.get i)
    } else {
      Optional::none ()
    }
  }
}

impl ['r: Region, 'a] Iterable (SliceIter 'r 'a) for (Slice 'r 'a) {
  fn iter(self: &Self) -> SliceIter 'r 'a {
    struct { slice = *self, idx = 0 }
  }
}

pub type SlicePtrIter ['r: Region, 'a] = struct {
  slice: Slice 'r 'a,
  idx: i64
}

impl ['r: Region, 'a] Iterator ('r.Ptr 'a) for (SlicePtrIter 'r 'a) {
  fn next(self: &Self) -> Optional ('r.Ptr 'a) {
    let i = self.idx;
    if i < self.slice.size () {
      self.idx <- i + 1;
      Optional::some (self.slice.get_ptr i)
    } else {
      Optional::none ()
    }
  }
}

impl ['r: Region, 'a] IterablePtr (SlicePtrIter 'r 'a) for (Slice 'r 'a) {
  fn iter_ptr(self: &Self) -> SlicePtrIter 'r 'a {
    struct { slice = *self, idx = 0 }
  }
}

pub type MutSliceIter ['r: Region, 'a] = struct {
  slice: MutSlice 'r 'a,
  idx: i64
}

impl ['r: Region, 'a] Iterator 'a for (MutSliceIter 'r 'a) {
  fn next(self: &Self) -> Optional 'a {
    let i = self.idx;
    if i < self.slice.size () {
      self.idx <- i + 1;
      Optional::some (self.slice.get i)
    } else {
      Optional::none ()
    }
  }
}

impl ['r: Region, 'a] Iterable (MutSliceIter 'r 'a) for (MutSlice 'r 'a) {
  fn iter(self: &Self) -> MutSliceIter 'r 'a {
    struct { slice = *self, idx = 0 }
  }
}

pub type MutSlicePtrIter ['r: Region, 'a] = struct {
  slice: MutSlice 'r 'a,
  idx: i64
}

impl ['r: Region, 'a] Iterator ('r.MutPtr 'a) for (MutSlicePtrIter 'r 'a) {
  fn next(self: &Self) -> Optional ('r.MutPtr 'a) {
    let i = self.idx;
    if i < self.slice.size () {
      self.idx <- i + 1;
      Optional::some (self.slice.get_ptr i)
    } else {
      Optional::none ()
    }
  }
}

impl ['r: Region, 'a] IterablePtr (MutSlicePtrIter 'r 'a) for (MutSlice 'r 'a) {
  fn iter_ptr(self: &Self) -> MutSlicePtrIter 'r 'a {
    struct { slice = *self, idx = 0 }
  }
}

impl ['r: Region, 'k, 'v] Iterator ('k, 'v) for (MapIter 'r 'k 'v) {
  fn next(self: &Self) -> Optional ('k, 'v) {
    self.next_entry ()
  }
}

impl ['r: Region, 'k, 'v] Iterable (MapIter 'r 'k 'v) for (Map 'r 'k 'v) {
  fn iter(self: &Self) -> MapIter 'r 'k 'v {
    self.make_iter ()
  }
}

impl ['r: Region, 'k] Iterator 'k for (SetIter 'r 'k) {
  fn next(self: &Self) -> Optional 'k {
    self.next_elem ()
  }
}

impl ['r: Region, 'k] Iterable (SetIter 'r 'k) for (Set 'r 'k) {
  fn iter(self: &Self) -> SetIter 'r 'k {
    self.make_iter ()
  }
}

pub type Range = struct {
  cur: i64,
  end: i64
}

impl Range {
  fn mk(start: i64, end: i64) -> Range {
    struct { cur = start, end = end }
  }
}

impl Iterator i64 for Range {
  fn next(self: &Self) -> Optional i64 {
    let i = self.cur;
    if i < self.end {
      self.cur <- i + 1;
      Optional::some i
    } else {
      Optional::none ()
    }
  }
}

impl Iterable Range for Range {
  fn iter(self: &Self) -> Range {
    *self
  }
}
