#pragma once

#include "bapel/region_runtime.h"

namespace modules::bapel_region {

template <typename A>
using GlobalPtr = const A*;

template <typename A>
using GlobalMutPtr = A*;

template <typename A>
inline GlobalMutPtr<A> global_alloc(A val) {
  bapel::Region* r = bapel::global_ctx().region;
  A* p = r->try_alloc<A>(std::move(val));
  if constexpr (!std::is_trivially_destructible_v<A>) {
    if (p) r->own(p);
  }
  return p;
}

inline bool global_is_oom() {
  return bapel::global_ctx().region->is_oom();
}

namespace inherents {
template <typename A>
struct GlobalPtr {
  GlobalPtr() = delete;

  static inline ::modules::bapel_region::GlobalPtr<A> unset() { return nullptr; }
  static inline bool is_set(::modules::bapel_region::GlobalPtr<A> p) { return p != nullptr; }
  static inline const A& get(::modules::bapel_region::GlobalPtr<A> p) { return *p; }
};
}  // namespace inherents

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

namespace RegionPtr {
template <typename A>
inline const A* unset() { return nullptr; }
template <typename A>
inline bool is_set(const A* p) { return p != nullptr; }
template <typename A>
inline const A& get(const A* p) { return *p; }
}  // namespace RegionPtr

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

inline std::monostate region_stats_enable() {
  bapel::region_stats_enabled() = true;
  return std::monostate();
}

inline std::monostate region_stats_dump() {
  bapel::dump_region_stats();
  return std::monostate();
}

}  // namespace modules::bapel_region

// Until Phase 4 converts RegionPtr/RegionMutPtr/RegionHandle to extern impls,
// inferencer-synthesized method calls emit ::RegionHandle::* / ::RegionPtr::*.
namespace RegionPtr = ::modules::bapel_region::RegionPtr;
namespace RegionMutPtr = ::modules::bapel_region::RegionMutPtr;
namespace RegionHandle = ::modules::bapel_region::RegionHandle;

