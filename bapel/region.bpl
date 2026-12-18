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

  impl ['a] (GlobalPtr 'a) {
    fn unset() -> GlobalPtr 'a
    fn is_set(p: GlobalPtr 'a) -> bool
    fn get(p: GlobalPtr 'a) -> 'a
  }

  impl ['a] (GlobalMutPtr 'a) {
    fn unset() -> GlobalMutPtr 'a
    fn is_set(p: GlobalMutPtr 'a) -> bool
    fn get(p: GlobalMutPtr 'a) -> 'a
    fn set(p: GlobalMutPtr 'a, v: 'a) -> ()
    fn as_ptr(p: GlobalMutPtr 'a) -> GlobalPtr 'a
    fn as_raw(p: GlobalMutPtr 'a) -> Ptr 'a
  }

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

  pub region_stats_enable: () -> ()
  pub region_stats_dump: () -> ()
}
