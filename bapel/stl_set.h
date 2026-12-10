#pragma once
#include <cstdint>
#include <set>
#include <utility>
#include <variant>
#include <vector>
#include "bapel/stl_vector.h"

namespace stl {
template <typename T>
using set = std::set<T>;
}

// @bpl: pub SetImpl::mk: forall ['a] () -> stl::set 'a
// @bpl: pub SetImpl::insert: forall ['a] (&stl::set 'a, 'a) -> bool
// @bpl: pub SetImpl::remove: forall ['a] (&stl::set 'a, &'a) -> bool
// @bpl: pub SetImpl::clear: forall ['a] &stl::set 'a -> ()
// @bpl: pub SetImpl::size: forall ['a] &stl::set 'a -> i64
// @bpl: pub SetImpl::empty: forall ['a] &stl::set 'a -> bool
// @bpl: pub SetImpl::contains: forall ['a] (&stl::set 'a, &'a) -> bool
// @bpl: pub SetImpl::values: forall ['a] &stl::set 'a -> stl::vector 'a
struct SetImpl {
  SetImpl() = delete;

  template <typename T>
  static inline stl::set<T> mk() {
    return stl::set<T>();
  }

  template <typename T>
  static inline bool insert(stl::set<T>* s, T val) {
    return s->insert(std::move(val)).second;
  }

  template <typename T>
  static inline bool remove(stl::set<T>* s, const T* val) {
    return s->erase(*val) > 0;
  }

  template <typename T>
  static inline std::monostate clear(stl::set<T>* s) {
    s->clear();
    return std::monostate();
  }

  template <typename T>
  static inline int64_t size(const stl::set<T>* s) {
    return static_cast<int64_t>(s->size());
  }

  template <typename T>
  static inline bool empty(const stl::set<T>* s) {
    return s->empty();
  }

  template <typename T>
  static inline bool contains(const stl::set<T>* s, const T* val) {
    return s->find(*val) != s->end();
  }

  template <typename T>
  static inline stl::vector<T> values(const stl::set<T>* s) {
    stl::vector<T> res;
    res.reserve(s->size());
    for (const auto& v : *s) {
      res.push_back(v);
    }
    return res;
  }
};
