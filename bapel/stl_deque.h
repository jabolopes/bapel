#pragma once

#include <deque>
#include <utility>
#include <variant>

#include "bapel/core.h"

namespace stl {
template <typename A>
using deque = std::deque<A>;
}

// @bpl: pub DequeImpl::mk: forall ['a] () -> stl::deque 'a
// @bpl: pub DequeImpl::push_back: forall ['a] (&stl::deque 'a, 'a) -> ()
// @bpl: pub DequeImpl::pop_front: forall ['a] &stl::deque 'a -> ()
// @bpl: pub DequeImpl::front: forall ['a] &stl::deque 'a -> 'a
// @bpl: pub DequeImpl::empty: forall ['a] &stl::deque 'a -> bool
struct DequeImpl {
  DequeImpl() = delete;

  template <typename A>
  static inline stl::deque<A> mk() { return stl::deque<A>(); }

  template <typename A>
  static inline std::monostate push_back(stl::deque<A>* deque, A a) {
    deque->push_back(std::move(a));
    return std::monostate();
  }

  template <typename A>
  static inline std::monostate pop_front(stl::deque<A>* deque) {
    deque->pop_front();
    return std::monostate();
  }

  template <typename A>
  static inline A front(stl::deque<A>* deque) {
    return deque->front();
  }

  template <typename A>
  static inline bool empty(stl::deque<A>* deque) {
    return deque->empty();
  }
};
