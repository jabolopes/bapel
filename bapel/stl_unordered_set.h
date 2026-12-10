#pragma once
#include <cstdint>
#include <unordered_set>
#include <utility>
#include <variant>
#include <vector>
#include "bapel/stl_vector.h"

namespace stl {
template <typename T>
using unordered_set = std::unordered_set<T>;
}

// @bpl: pub UnorderedSetImpl::mk: forall ['a] () -> stl::unordered_set 'a
// @bpl: pub UnorderedSetImpl::insert: forall ['a] (&stl::unordered_set 'a, 'a) -> bool
// @bpl: pub UnorderedSetImpl::remove: forall ['a] (&stl::unordered_set 'a, &'a) -> bool
// @bpl: pub UnorderedSetImpl::clear: forall ['a] &stl::unordered_set 'a -> ()
// @bpl: pub UnorderedSetImpl::size: forall ['a] &stl::unordered_set 'a -> i64
// @bpl: pub UnorderedSetImpl::empty: forall ['a] &stl::unordered_set 'a -> bool
// @bpl: pub UnorderedSetImpl::contains: forall ['a] (&stl::unordered_set 'a, &'a) -> bool
// @bpl: pub UnorderedSetImpl::values: forall ['a] &stl::unordered_set 'a -> stl::vector 'a
struct UnorderedSetImpl {
  UnorderedSetImpl() = delete;

  template <typename T>
  static inline stl::unordered_set<T> mk() {
    return stl::unordered_set<T>();
  }

  template <typename T>
  static inline bool insert(stl::unordered_set<T>* s, T val) {
    return s->insert(std::move(val)).second;
  }

  template <typename T>
  static inline bool remove(stl::unordered_set<T>* s, const T* val) {
    return s->erase(*val) > 0;
  }

  template <typename T>
  static inline std::monostate clear(stl::unordered_set<T>* s) {
    s->clear();
    return std::monostate();
  }

  template <typename T>
  static inline int64_t size(const stl::unordered_set<T>* s) {
    return static_cast<int64_t>(s->size());
  }

  template <typename T>
  static inline bool empty(const stl::unordered_set<T>* s) {
    return s->empty();
  }

  template <typename T>
  static inline bool contains(const stl::unordered_set<T>* s, const T* val) {
    return s->find(*val) != s->end();
  }

  template <typename T>
  static inline stl::vector<T> values(const stl::unordered_set<T>* s) {
    stl::vector<T> res;
    res.reserve(s->size());
    for (const auto& v : *s) {
      res.push_back(v);
    }
    return res;
  }
};
