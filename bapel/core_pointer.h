#pragma once

#include <variant>

namespace modules::bapel_core {

// @bpl: pub type Ptr ['a]
template <typename A>
using Ptr = typename std::add_pointer<A>::type;

// @bpl: pub Ptr::mk: forall ['a] 'a -> Ptr 'a
// @bpl: pub Ptr::get: forall ['a] Ptr 'a -> 'a
// @bpl: pub Ptr::set: forall ['a] (Ptr 'a, 'a) -> ()
namespace inherents {
template <typename A>
struct Ptr {
  Ptr() = delete;

  static inline ::modules::bapel_core::Ptr<A> mk(A& a) { return &a; }
  static inline ::modules::bapel_core::Ptr<A> mk(const A& a) { return const_cast<A*>(&a); }
  static inline ::modules::bapel_core::Ptr<A> mk(A&& a) { return &a; }

  static inline A& get(::modules::bapel_core::Ptr<A> ptr) { return *ptr; }

  static inline std::monostate set(::modules::bapel_core::Ptr<A> p, A a) {
    *p = std::move(a);
    return std::monostate();
  }
};
}  // namespace inherents

}  // namespace modules::bapel_core

// Temporary 1-cycle bootstrap bridge for print_ffi_decls (removed at end of Phase 0).
using ::modules::bapel_core::Ptr;
namespace inherents {
using ::modules::bapel_core::inherents::Ptr;
}
