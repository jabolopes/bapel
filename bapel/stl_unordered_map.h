#pragma once
#include <unordered_map>
#include <cstdint>
#include <utility>
#include <variant>
#include "bapel/stl_optional.h"

namespace stl {
template <typename K, typename V>
using unordered_map = std::unordered_map<K, V>;
}

// @bpl: pub UnorderedMapImpl::mk: forall ['k, 'v] () -> stl::unordered_map 'k 'v
// @bpl: pub UnorderedMapImpl::insert: forall ['k, 'v] (&stl::unordered_map 'k 'v, 'k, 'v) -> ()
// @bpl: pub UnorderedMapImpl::size: forall ['k, 'v] &stl::unordered_map 'k 'v -> i64
// @bpl: pub UnorderedMapImpl::empty: forall ['k, 'v] &stl::unordered_map 'k 'v -> bool
// @bpl: pub UnorderedMapImpl::contains: forall ['k, 'v] (&stl::unordered_map 'k 'v, &'k) -> bool
// @bpl: pub UnorderedMapImpl::get: forall ['k, 'v] (&stl::unordered_map 'k 'v, &'k) -> Optional 'v
struct UnorderedMapImpl {
  UnorderedMapImpl() = delete;

  template <typename K, typename V>
  static inline stl::unordered_map<K, V> mk() {
    return stl::unordered_map<K, V>();
  }

  template <typename K, typename V>
  static inline std::monostate insert(stl::unordered_map<K, V>* m, K key, V val) {
    (*m)[std::move(key)] = std::move(val);
    return std::monostate();
  }

  template <typename K, typename V>
  static inline int64_t size(stl::unordered_map<K, V>* m) {
    return m->size();
  }

  template <typename K, typename V>
  static inline bool empty(stl::unordered_map<K, V>* m) {
    return m->empty();
  }

  template <typename K, typename V>
  static inline bool contains(stl::unordered_map<K, V>* m, const K* key) {
    return m->find(*key) != m->end();
  }

  template <typename K, typename V>
  static inline Optional<V> get(stl::unordered_map<K, V>* m, const K* key) {
    auto it = m->find(*key);
    if (it == m->end()) {
      return std::nullopt;
    }
    return std::make_optional(it->second);
  }
};

