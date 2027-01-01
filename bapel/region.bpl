pub module bapel.region

imports {
  bapel.core
}

impls {
  "core_region.h"
}

extern {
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

  pub region_stats_enable: () -> ()
  pub region_stats_dump: () -> ()
}
