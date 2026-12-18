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
  pub Slice::size: forall ['r: Region, 'a] Slice 'r 'a -> i64
  pub Slice::get: forall ['r: Region, 'a] (Slice 'r 'a, i64) -> 'a

  pub type MutSlice ['r: Region, 'a] = struct { data: 'r.MutPtr 'a, len: i64 }
  pub MutSlice::size: forall ['r: Region, 'a] MutSlice 'r 'a -> i64
  pub MutSlice::get: forall ['r: Region, 'a] (MutSlice 'r 'a, i64) -> 'a
  pub MutSlice::set: forall ['r: Region, 'a] (MutSlice 'r 'a, i64, 'a) -> ()

  pub type Vec ['r: Region, 'a]
  pub Vec::empty: forall ['r: Region, 'a] () -> Vec 'r 'a
  pub Vec::mk: forall ['r: Region, 'a] RegionHandle 'r -> Vec 'r 'a
  pub Vec::push: forall ['r: Region, 'a] (Ptr (Vec 'r 'a), 'a) -> bool
  pub Vec::pop_back: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> ()
  pub Vec::size: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> i64
  pub Vec::get: forall ['r: Region, 'a] (Ptr (Vec 'r 'a), i64) -> 'a
  pub Vec::get_ptr: forall ['r: Region, 'a] (Ptr (Vec 'r 'a), i64) -> Ptr 'a
  pub Vec::set: forall ['r: Region, 'a] (Ptr (Vec 'r 'a), i64, 'a) -> ()
  pub Vec::sort: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> ()
  pub Vec::as_slice: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> Slice 'r 'a
  pub Vec::as_mut_slice: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> MutSlice 'r 'a

  pub type Map ['r: Region, 'k, 'v]
  pub Map::mk: forall ['r: Region, 'k, 'v] RegionHandle 'r -> Map 'r 'k 'v
  pub Map::insert: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), 'k, 'v) -> bool
  pub Map::contains: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), Ptr 'k) -> bool
  pub Map::remove: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), Ptr 'k) -> bool
  pub Map::get: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), Ptr 'k) -> Optional 'v
  pub Map::size: forall ['r: Region, 'k, 'v] Ptr (Map 'r 'k 'v) -> i64
  pub Map::keys: forall ['r: Region, 'k, 'v] Ptr (Map 'r 'k 'v) -> Vec 'r 'k

  pub type Set ['r: Region, 'k]
  pub Set::mk: forall ['r: Region, 'k] RegionHandle 'r -> Set 'r 'k
  pub Set::insert: forall ['r: Region, 'k] (Ptr (Set 'r 'k), 'k) -> bool
  pub Set::contains: forall ['r: Region, 'k] (Ptr (Set 'r 'k), Ptr 'k) -> bool
  pub Set::remove: forall ['r: Region, 'k] (Ptr (Set 'r 'k), Ptr 'k) -> bool
  pub Set::size: forall ['r: Region, 'k] Ptr (Set 'r 'k) -> i64
  pub Set::values: forall ['r: Region, 'k] Ptr (Set 'r 'k) -> Vec 'r 'k
}
