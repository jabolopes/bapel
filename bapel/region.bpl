module bapel.region

imports {
  bapel.core
}

impls {
  "core_region.h"
}

extern {
  pub type GlobalPtr ['a]
  pub type GlobalMutPtr ['a]

  pub global_alloc: forall ['a] 'a -> GlobalMutPtr 'a
  pub global_is_oom: () -> bool

  pub GlobalPtr::unset: forall ['a] () -> GlobalPtr 'a
  pub GlobalPtr::is_set: forall ['a] GlobalPtr 'a -> bool
  pub GlobalPtr::get: forall ['a] GlobalPtr 'a -> 'a

  pub GlobalMutPtr::unset: forall ['a] () -> GlobalMutPtr 'a
  pub GlobalMutPtr::is_set: forall ['a] GlobalMutPtr 'a -> bool
  pub GlobalMutPtr::get: forall ['a] GlobalMutPtr 'a -> 'a
  pub GlobalMutPtr::set: forall ['a] (GlobalMutPtr 'a, 'a) -> ()
  pub GlobalMutPtr::as_ptr: forall ['a] GlobalMutPtr 'a -> GlobalPtr 'a
  pub GlobalMutPtr::as_raw: forall ['a] GlobalMutPtr 'a -> Ptr 'a

  pub RegionPtr::unset: forall ['r: Region, 'a] () -> 'r.Ptr 'a
  pub RegionPtr::is_set: forall ['r: Region, 'a] 'r.Ptr 'a -> bool
  pub RegionPtr::get: forall ['r: Region, 'a] 'r.Ptr 'a -> 'a

  pub RegionMutPtr::unset: forall ['r: Region, 'a] () -> 'r.MutPtr 'a
  pub RegionMutPtr::is_set: forall ['r: Region, 'a] 'r.MutPtr 'a -> bool
  pub RegionMutPtr::get: forall ['r: Region, 'a] 'r.MutPtr 'a -> 'a
  pub RegionMutPtr::set: forall ['r: Region, 'a] ('r.MutPtr 'a, 'a) -> ()
  pub RegionMutPtr::as_ptr: forall ['r: Region, 'a] 'r.MutPtr 'a -> 'r.Ptr 'a
  pub RegionMutPtr::as_raw: forall ['r: Region, 'a] 'r.MutPtr 'a -> Ptr 'a

  pub RegionHandle::alloc: forall ['r: Region, 'a] (RegionHandle 'r, 'a) -> 'r.MutPtr 'a
  pub RegionHandle::is_oom: forall ['r: Region] RegionHandle 'r -> bool
  pub RegionHandle::defer: forall ['r: Region] (RegionHandle 'r, () -> ()) -> bool
  pub RegionHandle::copy_string: forall ['r: Region, 's: Region] (RegionHandle 'r, String 's) -> String 'r
}
