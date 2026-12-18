#pragma once

#include <variant>

namespace modules::bapel_core {

template <typename A>
using Ptr = typename std::add_pointer<A>::type;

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

