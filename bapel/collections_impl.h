#pragma once

#include "bapel/core.h"
#include "bapel/region_runtime.h"

namespace modules::bapel_collections {

// @bpl: pub type Slice ['r: Region, 'a] = struct { data: 'r.Ptr 'a, len: i64 }
template <typename A>
using Slice = bapel::Slice<A>;

// @bpl: pub Slice::size: forall ['r: Region, 'a] Slice 'r 'a -> i64
// @bpl: pub Slice::get: forall ['r: Region, 'a] (Slice 'r 'a, i64) -> 'a
namespace inherents {
struct Slice {
  Slice() = delete;

  template <typename A>
  static inline int64_t size(::modules::bapel_collections::Slice<A> s) { return s.size(); }
  template <typename A>
  static inline A get(::modules::bapel_collections::Slice<A> s, int64_t i) { return s[static_cast<size_t>(i)]; }
};
}  // namespace inherents

// @bpl: pub type MutSlice ['r: Region, 'a] = struct { data: 'r.MutPtr 'a, len: i64 }
template <typename A>
using MutSlice = bapel::MutSlice<A>;

// @bpl: pub MutSlice::size: forall ['r: Region, 'a] MutSlice 'r 'a -> i64
// @bpl: pub MutSlice::get: forall ['r: Region, 'a] (MutSlice 'r 'a, i64) -> 'a
// @bpl: pub MutSlice::set: forall ['r: Region, 'a] (MutSlice 'r 'a, i64, 'a) -> ()
namespace inherents {
struct MutSlice {
  MutSlice() = delete;

  template <typename A>
  static inline int64_t size(::modules::bapel_collections::MutSlice<A> s) { return s.size(); }
  template <typename A>
  static inline A get(::modules::bapel_collections::MutSlice<A> s, int64_t i) { return s[static_cast<size_t>(i)]; }
  template <typename A>
  static inline std::monostate set(::modules::bapel_collections::MutSlice<A> s, int64_t i, A val) {
    s[static_cast<size_t>(i)] = std::move(val);
    return std::monostate();
  }
};
}  // namespace inherents

// @bpl: pub type Vec ['r: Region, 'a]
template <typename A>
using Vec = bapel::Vec<A>;

// @bpl: pub Vec::empty: forall ['r: Region, 'a] () -> Vec 'r 'a
// @bpl: pub Vec::mk: forall ['r: Region, 'a] RegionHandle 'r -> Vec 'r 'a
// @bpl: pub Vec::push: forall ['r: Region, 'a] (Ptr (Vec 'r 'a), 'a) -> bool
// @bpl: pub Vec::pop_back: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> ()
// @bpl: pub Vec::size: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> i64
// @bpl: pub Vec::get: forall ['r: Region, 'a] (Ptr (Vec 'r 'a), i64) -> 'a
// @bpl: pub Vec::get_ptr: forall ['r: Region, 'a] (Ptr (Vec 'r 'a), i64) -> Ptr 'a
// @bpl: pub Vec::set: forall ['r: Region, 'a] (Ptr (Vec 'r 'a), i64, 'a) -> ()
// @bpl: pub Vec::sort: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> ()
// @bpl: pub Vec::as_slice: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> Slice 'r 'a
// @bpl: pub Vec::as_mut_slice: forall ['r: Region, 'a] Ptr (Vec 'r 'a) -> MutSlice 'r 'a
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

// @bpl: pub type Map ['r: Region, 'k, 'v]
template <typename K, typename V>
using Map = bapel::Map<K, V>;

// @bpl: pub Map::mk: forall ['r: Region, 'k, 'v] RegionHandle 'r -> Map 'r 'k 'v
// @bpl: pub Map::insert: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), 'k, 'v) -> bool
// @bpl: pub Map::contains: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), Ptr 'k) -> bool
// @bpl: pub Map::remove: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), Ptr 'k) -> bool
// @bpl: pub Map::get: forall ['r: Region, 'k, 'v] (Ptr (Map 'r 'k 'v), Ptr 'k) -> Optional 'v
// @bpl: pub Map::size: forall ['r: Region, 'k, 'v] Ptr (Map 'r 'k 'v) -> i64
// @bpl: pub Map::keys: forall ['r: Region, 'k, 'v] Ptr (Map 'r 'k 'v) -> Vec 'r 'k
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
};
}  // namespace inherents

// @bpl: pub type Set ['r: Region, 'k]
template <typename K>
using Set = bapel::Set<K>;

// @bpl: pub Set::mk: forall ['r: Region, 'k] RegionHandle 'r -> Set 'r 'k
// @bpl: pub Set::insert: forall ['r: Region, 'k] (Ptr (Set 'r 'k), 'k) -> bool
// @bpl: pub Set::contains: forall ['r: Region, 'k] (Ptr (Set 'r 'k), Ptr 'k) -> bool
// @bpl: pub Set::remove: forall ['r: Region, 'k] (Ptr (Set 'r 'k), Ptr 'k) -> bool
// @bpl: pub Set::size: forall ['r: Region, 'k] Ptr (Set 'r 'k) -> i64
// @bpl: pub Set::values: forall ['r: Region, 'k] Ptr (Set 'r 'k) -> Vec 'r 'k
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
};
}  // namespace inherents

}  // namespace modules::bapel_collections

// Temporary 1-cycle bootstrap bridge for print_ffi_decls (removed at end of Phase 0).
using ::modules::bapel_collections::Slice;
using ::modules::bapel_collections::MutSlice;
using ::modules::bapel_collections::Vec;
using ::modules::bapel_collections::Map;
using ::modules::bapel_collections::Set;
namespace inherents {
using ::modules::bapel_collections::inherents::Slice;
using ::modules::bapel_collections::inherents::MutSlice;
using ::modules::bapel_collections::inherents::Vec;
using ::modules::bapel_collections::inherents::Map;
using ::modules::bapel_collections::inherents::Set;
}
