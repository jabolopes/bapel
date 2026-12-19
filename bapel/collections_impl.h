#pragma once

#include "bapel/core.h"
#include "bapel/region_runtime.h"

namespace modules::bapel_collections {

template <typename A>
using Slice = bapel::Slice<A>;

namespace inherents {
struct Slice {
  Slice() = delete;

  template <typename A>
  static inline int64_t size(::modules::bapel_collections::Slice<A> s) { return s.size(); }
  template <typename A>
  static inline A get(::modules::bapel_collections::Slice<A> s, int64_t i) { return s[static_cast<size_t>(i)]; }
  template <typename A>
  static inline A* get_ptr(::modules::bapel_collections::Slice<A> s, int64_t i) {
    return const_cast<A*>(&s[static_cast<size_t>(i)]);
  }
};
}  // namespace inherents

template <typename A>
using MutSlice = bapel::MutSlice<A>;

namespace inherents {
struct MutSlice {
  MutSlice() = delete;

  template <typename A>
  static inline int64_t size(::modules::bapel_collections::MutSlice<A> s) { return s.size(); }
  template <typename A>
  static inline A get(::modules::bapel_collections::MutSlice<A> s, int64_t i) { return s[static_cast<size_t>(i)]; }
  template <typename A>
  static inline A* get_ptr(::modules::bapel_collections::MutSlice<A> s, int64_t i) {
    return &s[static_cast<size_t>(i)];
  }
  template <typename A>
  static inline std::monostate set(::modules::bapel_collections::MutSlice<A> s, int64_t i, A val) {
    s[static_cast<size_t>(i)] = std::move(val);
    return std::monostate();
  }
};
}  // namespace inherents

template <typename A>
using Vec = bapel::Vec<A>;

namespace inherents {
struct Vec {
  Vec() = delete;

  template <typename A>
  static inline ::modules::bapel_collections::Vec<A> empty() { return ::modules::bapel_collections::Vec<A>(); }
  template <typename A>
  static inline ::modules::bapel_collections::Vec<A> mk(bapel::Region* r) { return ::modules::bapel_collections::Vec<A>(r); }
  template <typename A>
  static inline bool push(::modules::bapel_collections::Vec<A>* v, A val) { return v->push(std::move(val)); }
  template <typename A>
  static inline std::monostate pop_back(::modules::bapel_collections::Vec<A>* v) { v->pop_back(); return std::monostate(); }
  template <typename A>
  static inline int64_t size(::modules::bapel_collections::Vec<A>* v) { return v->size(); }
  template <typename A>
  static inline A get(::modules::bapel_collections::Vec<A>* v, int64_t i) { return v->at(i); }
  template <typename A>
  static inline A* get_ptr(::modules::bapel_collections::Vec<A>* v, int64_t i) { return &v->at(i); }
  template <typename A>
  static inline std::monostate set(::modules::bapel_collections::Vec<A>* v, int64_t i, A val) {
    v->at(i) = std::move(val);
    return std::monostate();
  }
  template <typename A>
  static inline std::monostate sort(::modules::bapel_collections::Vec<A>* v) { v->sort(); return std::monostate(); }
  template <typename A>
  static inline ::modules::bapel_collections::Slice<A> as_slice(::modules::bapel_collections::Vec<A>* v) { return v->as_slice(); }
  template <typename A>
  static inline ::modules::bapel_collections::MutSlice<A> as_mut_slice(::modules::bapel_collections::Vec<A>* v) { return v->as_mut_slice(); }
};
}  // namespace inherents

template <typename K, typename V>
using MapIter = bapel::MapIter<K, V>;

namespace inherents {
struct MapIter {
  MapIter() = delete;

  template <typename K, typename V>
  static inline ::modules::bapel_core::Optional<std::tuple<K, V>> next_entry(
      ::modules::bapel_collections::MapIter<K, V>* it) {
    auto opt = it->next();
    if (opt.has_value()) {
      return ::modules::bapel_core::Optional<std::tuple<K, V>>::mk_some(std::move(*opt));
    }
    return ::modules::bapel_core::Optional<std::tuple<K, V>>::mk_none(std::monostate{});
  }
};
}  // namespace inherents

template <typename K, typename V>
using Map = bapel::Map<K, V>;

namespace inherents {
struct Map {
  Map() = delete;

  template <typename K, typename V>
  static inline ::modules::bapel_collections::Map<K, V> mk(bapel::Region* r) { return ::modules::bapel_collections::Map<K, V>(r); }
  template <typename K, typename V>
  static inline bool insert(::modules::bapel_collections::Map<K, V>* m, K k, V v) { return m->insert(std::move(k), std::move(v)); }
  template <typename K, typename V>
  static inline bool contains(::modules::bapel_collections::Map<K, V>* m, K* k) { return m->contains(*k); }
  template <typename K, typename V>
  static inline bool remove(::modules::bapel_collections::Map<K, V>* m, K* k) { return m->remove(*k); }
  template <typename K, typename V>
  static inline ::modules::bapel_core::Optional<V> get(::modules::bapel_collections::Map<K, V>* m, K* k) {
    auto opt = m->get_copy(*k);
    if (opt.has_value()) {
      return ::modules::bapel_core::Optional<V>::mk_some(std::move(*opt));
    }
    return ::modules::bapel_core::Optional<V>::mk_none(std::monostate{});
  }
  template <typename K, typename V>
  static inline int64_t size(::modules::bapel_collections::Map<K, V>* m) { return m->size(); }
  template <typename K, typename V>
  static inline ::modules::bapel_collections::Vec<K> keys(::modules::bapel_collections::Map<K, V>* m) { return m->keys(); }
  template <typename K, typename V>
  static inline ::modules::bapel_collections::MapIter<K, V> make_iter(::modules::bapel_collections::Map<K, V>* m) {
    return m->iter();
  }
};
}  // namespace inherents

template <typename K>
using SetIter = bapel::SetIter<K>;

namespace inherents {
struct SetIter {
  SetIter() = delete;

  template <typename K>
  static inline ::modules::bapel_core::Optional<K> next_elem(
      ::modules::bapel_collections::SetIter<K>* it) {
    auto opt = it->next();
    if (opt.has_value()) {
      return ::modules::bapel_core::Optional<K>::mk_some(std::move(*opt));
    }
    return ::modules::bapel_core::Optional<K>::mk_none(std::monostate{});
  }
};
}  // namespace inherents

template <typename K>
using Set = bapel::Set<K>;

namespace inherents {
struct Set {
  Set() = delete;

  template <typename K>
  static inline ::modules::bapel_collections::Set<K> mk(bapel::Region* r) { return ::modules::bapel_collections::Set<K>(r); }
  template <typename K>
  static inline bool insert(::modules::bapel_collections::Set<K>* s, K k) { return s->insert(std::move(k)); }
  template <typename K>
  static inline bool contains(::modules::bapel_collections::Set<K>* s, K* k) { return s->contains(*k); }
  template <typename K>
  static inline bool remove(::modules::bapel_collections::Set<K>* s, K* k) { return s->remove(*k); }
  template <typename K>
  static inline int64_t size(::modules::bapel_collections::Set<K>* s) { return s->size(); }
  template <typename K>
  static inline ::modules::bapel_collections::Vec<K> values(::modules::bapel_collections::Set<K>* s) { return s->values(); }
  template <typename K>
  static inline ::modules::bapel_collections::SetIter<K> make_iter(::modules::bapel_collections::Set<K>* s) {
    return s->iter();
  }
};
}  // namespace inherents

}  // namespace modules::bapel_collections

