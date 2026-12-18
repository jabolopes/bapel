#pragma once

#include "bapel/region_runtime.h"

namespace modules::bapel_region {

// @bpl: pub type GlobalPtr ['a]
template <typename A>
using GlobalPtr = const A*;

// @bpl: pub type GlobalMutPtr ['a]
template <typename A>
using GlobalMutPtr = A*;

// @bpl: pub global_alloc: forall ['a] 'a -> GlobalMutPtr 'a
template <typename A>
inline GlobalMutPtr<A> global_alloc(A val) {
  bapel::Region* r = bapel::global_ctx().region;
  A* p = r->try_alloc<A>(std::move(val));
  if constexpr (!std::is_trivially_destructible_v<A>) {
    if (p) r->own(p);
  }
  return p;
}

// @bpl: pub global_is_oom: () -> bool
inline bool global_is_oom() {
  return bapel::global_ctx().region->is_oom();
}

// @bpl: pub GlobalPtr::unset: forall ['a] () -> GlobalPtr 'a
// @bpl: pub GlobalPtr::is_set: forall ['a] GlobalPtr 'a -> bool
// @bpl: pub GlobalPtr::get: forall ['a] GlobalPtr 'a -> 'a
namespace inherents {
template <typename A>
struct GlobalPtr {
  GlobalPtr() = delete;

  static inline ::modules::bapel_region::GlobalPtr<A> unset() { return nullptr; }
  static inline bool is_set(::modules::bapel_region::GlobalPtr<A> p) { return p != nullptr; }
  static inline const A& get(::modules::bapel_region::GlobalPtr<A> p) { return *p; }
};
}  // namespace inherents

// @bpl: pub GlobalMutPtr::unset: forall ['a] () -> GlobalMutPtr 'a
// @bpl: pub GlobalMutPtr::is_set: forall ['a] GlobalMutPtr 'a -> bool
// @bpl: pub GlobalMutPtr::get: forall ['a] GlobalMutPtr 'a -> 'a
// @bpl: pub GlobalMutPtr::set: forall ['a] (GlobalMutPtr 'a, 'a) -> ()
// @bpl: pub GlobalMutPtr::as_ptr: forall ['a] GlobalMutPtr 'a -> GlobalPtr 'a
// @bpl: pub GlobalMutPtr::as_raw: forall ['a] GlobalMutPtr 'a -> Ptr 'a
namespace inherents {
template <typename A>
struct GlobalMutPtr {
  GlobalMutPtr() = delete;

  static inline ::modules::bapel_region::GlobalMutPtr<A> unset() { return nullptr; }
  static inline bool is_set(::modules::bapel_region::GlobalMutPtr<A> p) { return p != nullptr; }
  static inline A& get(::modules::bapel_region::GlobalMutPtr<A> p) { return *p; }
  static inline std::monostate set(::modules::bapel_region::GlobalMutPtr<A> p, A val) {
    *p = std::move(val);
    return std::monostate();
  }
  static inline ::modules::bapel_region::GlobalPtr<A> as_ptr(::modules::bapel_region::GlobalMutPtr<A> p) { return p; }
  static inline A* as_raw(::modules::bapel_region::GlobalMutPtr<A> p) { return p; }
};
}  // namespace inherents

// @bpl: pub RegionPtr::unset: forall ['r: Region, 'a] () -> 'r.Ptr 'a
// @bpl: pub RegionPtr::is_set: forall ['r: Region, 'a] 'r.Ptr 'a -> bool
// @bpl: pub RegionPtr::get: forall ['r: Region, 'a] 'r.Ptr 'a -> 'a
namespace RegionPtr {
template <typename A>
inline const A* unset() { return nullptr; }
template <typename A>
inline bool is_set(const A* p) { return p != nullptr; }
template <typename A>
inline const A& get(const A* p) { return *p; }
}  // namespace RegionPtr

// @bpl: pub RegionMutPtr::unset: forall ['r: Region, 'a] () -> 'r.MutPtr 'a
// @bpl: pub RegionMutPtr::is_set: forall ['r: Region, 'a] 'r.MutPtr 'a -> bool
// @bpl: pub RegionMutPtr::get: forall ['r: Region, 'a] 'r.MutPtr 'a -> 'a
// @bpl: pub RegionMutPtr::set: forall ['r: Region, 'a] ('r.MutPtr 'a, 'a) -> ()
// @bpl: pub RegionMutPtr::as_ptr: forall ['r: Region, 'a] 'r.MutPtr 'a -> 'r.Ptr 'a
// @bpl: pub RegionMutPtr::as_raw: forall ['r: Region, 'a] 'r.MutPtr 'a -> Ptr 'a
namespace RegionMutPtr {
template <typename A>
inline A* unset() { return nullptr; }
template <typename A>
inline bool is_set(A* p) { return p != nullptr; }
template <typename A>
inline A& get(A* p) { return *p; }
template <typename A>
inline std::monostate set(A* p, A val) {
  *p = std::move(val);
  return std::monostate();
}
template <typename A>
inline const A* as_ptr(A* p) { return p; }
template <typename A>
inline A* as_raw(A* p) { return p; }
}  // namespace RegionMutPtr

// @bpl: pub RegionHandle::alloc: forall ['r: Region, 'a] (RegionHandle 'r, 'a) -> 'r.MutPtr 'a
// @bpl: pub RegionHandle::is_oom: forall ['r: Region] RegionHandle 'r -> bool
// @bpl: pub RegionHandle::defer: forall ['r: Region] (RegionHandle 'r, () -> ()) -> bool
// @bpl: pub RegionHandle::copy_string: forall ['r: Region, 's: Region] (RegionHandle 'r, String 's) -> String 'r
namespace RegionHandle {
template <typename A>
inline A* alloc(bapel::Region* r, A val) {
  A* p = r->try_alloc<A>(std::move(val));
  if constexpr (!std::is_trivially_destructible_v<A>) {
    if (p) r->own(p);
  }
  return p;
}
inline bool is_oom(bapel::Region* r) {
  return r->is_oom();
}
template <typename F>
inline bool defer(bapel::Region* r, F&& fn) {
  return r->defer(std::forward<F>(fn));
}
inline bapel::RegionString copy_string(bapel::Region* r, std::string_view sv) {
  return r->copy_string(sv);
}
}  // namespace RegionHandle

}  // namespace modules::bapel_region

// Temporary 1-cycle bootstrap bridge for print_ffi_decls (removed at end of Phase 0).
using ::modules::bapel_region::GlobalPtr;
using ::modules::bapel_region::GlobalMutPtr;
using ::modules::bapel_region::global_alloc;
using ::modules::bapel_region::global_is_oom;
namespace RegionPtr = ::modules::bapel_region::RegionPtr;
namespace RegionMutPtr = ::modules::bapel_region::RegionMutPtr;
namespace RegionHandle = ::modules::bapel_region::RegionHandle;
namespace inherents {
using ::modules::bapel_region::inherents::GlobalPtr;
using ::modules::bapel_region::inherents::GlobalMutPtr;
}
