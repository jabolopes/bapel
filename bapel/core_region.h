#pragma once

#include <memory_resource>
#include <new>
#include <utility>
#include <variant>

namespace bapel {

struct Region {
  std::pmr::memory_resource* alloc = nullptr;
  bool oom = false;

  bool is_oom() const { return oom; }

  template <typename T, typename... Args>
  T* try_alloc(Args&&... args) {
    if (oom || !alloc) {
      oom = true;
      return nullptr;
    }
    try {
      void* mem = alloc->allocate(sizeof(T), alignof(T));
      return new (mem) T(std::forward<Args>(args)...);
    } catch (const std::bad_alloc&) {
      oom = true;
      return nullptr;
    }
  }
};

struct Context {
  Region* region = nullptr;
};

inline std::pmr::unsynchronized_pool_resource& global_pool() {
  static std::pmr::unsynchronized_pool_resource pool;
  return pool;
}

inline Region& global_region() {
  static Region r{&global_pool(), false};
  return r;
}

inline Context& global_ctx() {
  static Context c{&global_region()};
  return c;
}

}  // namespace bapel

// @bpl: pub type GlobalPtr ['a]
template <typename A>
using GlobalPtr = const A*;

// @bpl: pub type GlobalMutPtr ['a]
template <typename A>
using GlobalMutPtr = A*;

// @bpl: pub Global::alloc: forall ['a] 'a -> GlobalMutPtr 'a
// @bpl: pub Global::is_oom: () -> bool
namespace Global {

template <typename A>
inline ::GlobalMutPtr<A> alloc(A val) {
  return bapel::global_ctx().region->try_alloc<A>(std::move(val));
}

inline bool is_oom() {
  return bapel::global_ctx().region->is_oom();
}

}  // namespace Global

// @bpl: pub GlobalPtr::unset: forall ['a] () -> GlobalPtr 'a
// @bpl: pub GlobalPtr::is_set: forall ['a] GlobalPtr 'a -> bool
// @bpl: pub GlobalPtr::get: forall ['a] GlobalPtr 'a -> 'a
namespace inherents {
template <typename A>
struct GlobalPtr {
  GlobalPtr() = delete;

  static inline ::GlobalPtr<A> unset() { return nullptr; }
  static inline bool is_set(::GlobalPtr<A> p) { return p != nullptr; }
  static inline const A& get(::GlobalPtr<A> p) { return *p; }
};
}  // namespace inherents

// @bpl: pub GlobalMutPtr::unset: forall ['a] () -> GlobalMutPtr 'a
// @bpl: pub GlobalMutPtr::is_set: forall ['a] GlobalMutPtr 'a -> bool
// @bpl: pub GlobalMutPtr::get: forall ['a] GlobalMutPtr 'a -> 'a
// @bpl: pub GlobalMutPtr::set: forall ['a] (GlobalMutPtr 'a, 'a) -> ()
// @bpl: pub GlobalMutPtr::as_ptr: forall ['a] GlobalMutPtr 'a -> GlobalPtr 'a
namespace inherents {
template <typename A>
struct GlobalMutPtr {
  GlobalMutPtr() = delete;

  static inline ::GlobalMutPtr<A> unset() { return nullptr; }
  static inline bool is_set(::GlobalMutPtr<A> p) { return p != nullptr; }
  static inline A& get(::GlobalMutPtr<A> p) { return *p; }
  static inline std::monostate set(::GlobalMutPtr<A> p, A val) {
    *p = std::move(val);
    return std::monostate();
  }
  static inline ::GlobalPtr<A> as_ptr(::GlobalMutPtr<A> p) { return p; }
};
}  // namespace inherents
