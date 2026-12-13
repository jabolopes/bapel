#pragma once

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <memory_resource>
#include <new>
#include <optional>
#include <ostream>
#include <span>
#include <string>
#include <string_view>
#include <type_traits>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <variant>

namespace bapel {

struct DeferNode {
  DeferNode* next = nullptr;
  void (*fn)(void*) = nullptr;
  void* state = nullptr;
};

template <typename T>
using Slice = std::span<const T>;

template <typename T>
using MutSlice = std::span<T>;

struct RegionString {
  std::string_view sv;

  RegionString() = default;
  constexpr RegionString(std::string_view s) : sv(s) {}
  constexpr RegionString(const char* s) : sv(s) {}
  constexpr operator std::string_view() const { return sv; }

  constexpr int64_t size() const { return static_cast<int64_t>(sv.size()); }
  constexpr bool empty() const { return sv.empty(); }
  constexpr std::string_view view() const { return sv; }

  Slice<uint8_t> as_bytes() const {
    return Slice<uint8_t>(reinterpret_cast<const uint8_t*>(sv.data()), sv.size());
  }

  constexpr bool operator==(const RegionString& other) const { return sv == other.sv; }
  constexpr bool operator!=(const RegionString& other) const { return sv != other.sv; }
  constexpr bool operator<(const RegionString& other) const { return sv < other.sv; }
  constexpr bool operator>(const RegionString& other) const { return sv > other.sv; }
  constexpr bool operator<=(const RegionString& other) const { return sv <= other.sv; }
  constexpr bool operator>=(const RegionString& other) const { return sv >= other.sv; }
};

inline std::ostream& operator<<(std::ostream& os, const RegionString& s) {
  return os << s.sv;
}

struct Region {
  std::pmr::memory_resource* alloc = nullptr;
  bool oom = false;
  DeferNode* defer_head = nullptr;

  Region() = default;
  explicit Region(std::pmr::memory_resource* a, bool is_oom = false)
      : alloc(a), oom(is_oom), defer_head(nullptr) {}

  Region(const Region&) = delete;
  Region& operator=(const Region&) = delete;

  ~Region() { run_defers(); }

  void run_defers() {
    while (defer_head != nullptr) {
      DeferNode* node = defer_head;
      defer_head = node->next;
      if (node->fn) {
        node->fn(node->state);
      }
    }
  }

  bool is_oom() const { return oom; }

  void* try_alloc_raw(size_t bytes, size_t alignment) {
    if (oom || !alloc) {
      oom = true;
      return nullptr;
    }
    try {
      return alloc->allocate(bytes, alignment);
    } catch (const std::bad_alloc&) {
      oom = true;
      return nullptr;
    }
  }

  template <typename T>
  T* try_alloc(T val) {
    void* mem = try_alloc_raw(sizeof(T), alignof(T));
    if (!mem) return nullptr;
    return new (mem) T(std::move(val));
  }

  template <typename T, typename... Args>
  T* try_alloc(Args&&... args) {
    void* mem = try_alloc_raw(sizeof(T), alignof(T));
    if (!mem) return nullptr;
    return new (mem) T(std::forward<Args>(args)...);
  }

  template <typename F>
  bool defer(F&& fn) {
    using DecayF = std::decay_t<F>;
    DecayF* state = try_alloc<DecayF>(std::forward<F>(fn));
    if (!state) return false;
    DeferNode* node = try_alloc<DeferNode>();
    if (!node) return false;
    node->fn = [](void* p) {
      auto* f = static_cast<DecayF*>(p);
      (*f)();
      f->~DecayF();
    };
    node->state = state;
    node->next = defer_head;
    defer_head = node;
    return true;
  }

  template <typename T>
  bool own(T* ptr) {
    if (!ptr) return true;
    return defer([ptr]() { ptr->~T(); });
  }

  RegionString copy_string(std::string_view sv) {
    if (sv.empty()) return RegionString{};
    char* buf = static_cast<char*>(try_alloc_raw(sv.size(), alignof(char)));
    if (!buf) return RegionString{};
    std::memcpy(buf, sv.data(), sv.size());
    return RegionString{std::string_view(buf, sv.size())};
  }
};

struct Context {
  Region* region = nullptr;
};

template <typename T>
struct VecImpl {
  Region* region = nullptr;
  T* data = nullptr;
  int64_t len = 0;
  int64_t cap = 0;

  explicit VecImpl(Region* r) : region(r) {}

  ~VecImpl() {
    if constexpr (!std::is_trivially_destructible_v<T>) {
      for (int64_t i = 0; i < len; ++i) {
        data[i].~T();
      }
    }
    len = 0;
  }

  bool reserve(int64_t new_cap) {
    if (new_cap <= cap) return true;
    if (!region) return false;
    void* mem = region->try_alloc_raw(static_cast<size_t>(new_cap) * sizeof(T), alignof(T));
    if (!mem) return false;
    T* new_data = static_cast<T*>(mem);
    for (int64_t i = 0; i < len; ++i) {
      new (&new_data[i]) T(std::move(data[i]));
      if constexpr (!std::is_trivially_destructible_v<T>) {
        data[i].~T();
      }
    }
    data = new_data;
    cap = new_cap;
    return true;
  }

  bool push(T val) {
    if (len == cap) {
      int64_t new_cap = cap == 0 ? 4 : cap * 2;
      if (!reserve(new_cap)) return false;
    }
    new (&data[len]) T(std::move(val));
    ++len;
    return true;
  }
};

template <typename T>
class Vec {
 public:
  Vec() = default;
  explicit Vec(Region* r) {
    if (r) {
      impl_ = r->try_alloc<VecImpl<T>>(r);
      if constexpr (!std::is_trivially_destructible_v<T>) {
        if (impl_) r->own(impl_);
      }
    }
  }

  Vec(const Vec&) = default;
  Vec& operator=(const Vec&) = default;
  Vec(Vec&&) = default;
  Vec& operator=(Vec&&) = default;

  int64_t size() const { return impl_ ? impl_->len : 0; }
  int64_t capacity() const { return impl_ ? impl_->cap : 0; }
  bool empty() const { return !impl_ || impl_->len == 0; }

  bool push(T val) { return impl_ ? impl_->push(std::move(val)) : false; }
  void pop_back() {
    if (impl_ && impl_->len > 0) {
      --impl_->len;
      if constexpr (!std::is_trivially_destructible_v<T>) {
        impl_->data[impl_->len].~T();
      }
    }
  }
  void sort() {
    if (impl_ && impl_->len > 1) {
      std::sort(impl_->data, impl_->data + impl_->len);
    }
  }
  bool reserve(int64_t new_cap) { return impl_ ? impl_->reserve(new_cap) : false; }

  const T& at(int64_t i) const { return impl_->data[i]; }
  T& at(int64_t i) { return impl_->data[i]; }

  Slice<T> as_slice() const {
    if (!impl_) return Slice<T>();
    return Slice<T>(impl_->data, static_cast<size_t>(impl_->len));
  }
  MutSlice<T> as_mut_slice() {
    if (!impl_) return MutSlice<T>();
    return MutSlice<T>(impl_->data, static_cast<size_t>(impl_->len));
  }

  Vec<T> clone_into(Region* target) const {
    Vec<T> out(target);
    if (!impl_) return out;
    if (!out.reserve(impl_->len)) return out;
    for (int64_t i = 0; i < impl_->len; ++i) {
      out.push(impl_->data[i]);
    }
    return out;
  }

 private:
  VecImpl<T>* impl_ = nullptr;
};

class StringBuilder {
 public:
  StringBuilder() = default;
  explicit StringBuilder(Region* r) : buf_(r) {}

  StringBuilder(const StringBuilder&) = default;
  StringBuilder& operator=(const StringBuilder&) = default;
  StringBuilder(StringBuilder&&) = default;
  StringBuilder& operator=(StringBuilder&&) = default;

  bool append(std::string_view sv) {
    if (sv.empty()) return true;
    int64_t needed = buf_.size() + static_cast<int64_t>(sv.size());
    if (!buf_.reserve(needed)) return false;
    for (char ch : sv) {
      if (!buf_.push(ch)) return false;
    }
    return true;
  }

  int64_t size() const { return buf_.size(); }

  // O(1) freeze into a RegionString backed by the same region.
  RegionString freeze() const {
    auto s = buf_.as_slice();
    return RegionString{std::string_view(s.data(), s.size())};
  }

 private:
  Vec<char> buf_;
};

template <typename K, typename V>
struct MapImpl {
  Region* region = nullptr;
  std::pmr::unordered_map<K, V> map;

  explicit MapImpl(Region* r)
      : region(r),
        map(r && r->alloc ? r->alloc : std::pmr::null_memory_resource()) {}
};

template <typename K, typename V>
class Map {
 public:
  Map() = default;
  explicit Map(Region* r) {
    if (r) {
      impl_ = r->try_alloc<MapImpl<K, V>>(r);
      if (impl_) r->own(impl_);
    }
  }

  Map(const Map&) = default;
  Map& operator=(const Map&) = default;
  Map(Map&&) = default;
  Map& operator=(Map&&) = default;

  bool insert(K key, V val) {
    if (!impl_ || !impl_->region || impl_->region->is_oom()) {
      if (impl_ && impl_->region) impl_->region->oom = true;
      return false;
    }
    try {
      impl_->map.insert_or_assign(std::move(key), std::move(val));
      return true;
    } catch (const std::bad_alloc&) {
      impl_->region->oom = true;
      return false;
    }
  }

  bool contains(const K& key) const { return impl_ && impl_->map.find(key) != impl_->map.end(); }
  bool remove(const K& key) { return impl_ && impl_->map.erase(key) > 0; }

  // Follows Section 6 (container invalidation invariant): returns a copy rather
  // than a raw pointer into an evictable/rehashable bucket.
  std::optional<V> get_copy(const K& key) const {
    if (!impl_) return std::nullopt;
    auto it = impl_->map.find(key);
    if (it == impl_->map.end()) return std::nullopt;
    return it->second;
  }

  int64_t size() const { return impl_ ? static_cast<int64_t>(impl_->map.size()) : 0; }

  Vec<K> keys() const {
    if (!impl_) return Vec<K>();
    Vec<K> out(impl_->region);
    out.reserve(static_cast<int64_t>(impl_->map.size()));
    for (const auto& kv : impl_->map) {
      out.push(kv.first);
    }
    return out;
  }

 private:
  MapImpl<K, V>* impl_ = nullptr;
};

template <typename K>
struct SetImpl {
  Region* region = nullptr;
  std::pmr::unordered_set<K> set;

  explicit SetImpl(Region* r)
      : region(r),
        set(r && r->alloc ? r->alloc : std::pmr::null_memory_resource()) {}
};

template <typename K>
class Set {
 public:
  Set() = default;
  explicit Set(Region* r) {
    if (r) {
      impl_ = r->try_alloc<SetImpl<K>>(r);
      if (impl_) r->own(impl_);
    }
  }

  Set(const Set&) = default;
  Set& operator=(const Set&) = default;
  Set(Set&&) = default;
  Set& operator=(Set&&) = default;

  bool insert(K key) {
    if (!impl_ || !impl_->region || impl_->region->is_oom()) {
      if (impl_ && impl_->region) impl_->region->oom = true;
      return false;
    }
    try {
      impl_->set.insert(std::move(key));
      return true;
    } catch (const std::bad_alloc&) {
      impl_->region->oom = true;
      return false;
    }
  }

  bool contains(const K& key) const { return impl_ && impl_->set.find(key) != impl_->set.end(); }
  bool remove(const K& key) { return impl_ && impl_->set.erase(key) > 0; }
  int64_t size() const { return impl_ ? static_cast<int64_t>(impl_->set.size()) : 0; }

  Vec<K> values() const {
    if (!impl_) return Vec<K>();
    Vec<K> out(impl_->region);
    out.reserve(static_cast<int64_t>(impl_->set.size()));
    for (const auto& k : impl_->set) {
      out.push(k);
    }
    return out;
  }

 private:
  SetImpl<K>* impl_ = nullptr;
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

struct ArenaRegion {
  std::pmr::monotonic_buffer_resource arena;
  Region region;

  explicit ArenaRegion(std::pmr::memory_resource* upstream = global_region().alloc)
      : arena(upstream), region(&arena) {}
  ArenaRegion(const ArenaRegion&) = delete;
  ArenaRegion& operator=(const ArenaRegion&) = delete;
};

struct RegionScope {
  Region* prev;

  explicit RegionScope(Region* r) : prev(global_ctx().region) {
    global_ctx().region = r;
  }
  ~RegionScope() { global_ctx().region = prev; }
  RegionScope(const RegionScope&) = delete;
  RegionScope& operator=(const RegionScope&) = delete;
};

}  // namespace bapel

namespace std {
template <>
struct hash<bapel::RegionString> {
  size_t operator()(const bapel::RegionString& s) const noexcept {
    return std::hash<std::string_view>{}(s.sv);
  }
};
}  // namespace std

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
  bapel::Region* r = bapel::global_ctx().region;
  A* p = r->try_alloc<A>(std::move(val));
  if constexpr (!std::is_trivially_destructible_v<A>) {
    if (p) r->own(p);
  }
  return p;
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
// @bpl: pub GlobalMutPtr::as_raw: forall ['a] GlobalMutPtr 'a -> Ptr 'a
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
  static inline A* as_raw(::GlobalMutPtr<A> p) { return p; }
};
}  // namespace inherents

// @bpl: pub RegionPtr::unset: forall ['r: Region, 'a] () -> 'r.Ptr 'a
// @bpl: pub RegionPtr::is_set: forall ['r: Region, 'a] 'r.Ptr 'a -> bool
// @bpl: pub RegionPtr::get: forall ['r: Region, 'a] 'r.Ptr 'a -> 'a
namespace RegionPtr {
template <typename A>
inline const A* unset() { return nullptr; }
template <typename A>
inline bool is_set(const A* p) { return p != nullptr; }
template <typename A>
inline const A& get(const A* p) { return *p; }
}  // namespace RegionPtr

// @bpl: pub RegionMutPtr::unset: forall ['r: Region, 'a] () -> 'r.MutPtr 'a
// @bpl: pub RegionMutPtr::is_set: forall ['r: Region, 'a] 'r.MutPtr 'a -> bool
// @bpl: pub RegionMutPtr::get: forall ['r: Region, 'a] 'r.MutPtr 'a -> 'a
// @bpl: pub RegionMutPtr::set: forall ['r: Region, 'a] ('r.MutPtr 'a, 'a) -> ()
// @bpl: pub RegionMutPtr::as_ptr: forall ['r: Region, 'a] 'r.MutPtr 'a -> 'r.Ptr 'a
// @bpl: pub RegionMutPtr::as_raw: forall ['r: Region, 'a] 'r.MutPtr 'a -> Ptr 'a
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

// @bpl: pub RegionHandle::alloc: forall ['r: Region, 'a] (RegionHandle 'r, 'a) -> 'r.MutPtr 'a
// @bpl: pub RegionHandle::is_oom: forall ['r: Region] RegionHandle 'r -> bool
// @bpl: pub RegionHandle::defer: forall ['r: Region] (RegionHandle 'r, () -> ()) -> bool
// @bpl: pub RegionHandle::copy_string: forall ['r: Region] (RegionHandle 'r, StringView) -> String 'r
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

// @bpl: pub type String ['r: Region]
using String = bapel::RegionString;

// @bpl: pub String::from_view: forall ['r: Region] (RegionHandle 'r, StringView) -> String 'r
// @bpl: pub String::size: forall ['r: Region] String 'r -> i64
// @bpl: pub String::empty: forall ['r: Region] String 'r -> bool
// @bpl: pub String::view: forall ['r: Region] String 'r -> StringView
// @bpl: pub String::at: forall ['r: Region] (String 'r, i64) -> i8
// @bpl: pub String::substr: forall ['r: Region] (String 'r, i64, i64) -> String 'r
// @bpl: pub String::find: forall ['r: Region] (String 'r, StringView, i64) -> i64
// @bpl: pub String::starts_with: forall ['r: Region] (String 'r, StringView) -> bool
// @bpl: pub String::ends_with: forall ['r: Region] (String 'r, StringView) -> bool
// @bpl: pub String::to_string: forall ['r: Region] String 'r -> stl::string
namespace inherents {
struct String {
  String() = delete;

  static inline ::String from_view(bapel::Region* r, std::string_view sv) {
    return r->copy_string(sv);
  }
  static inline int64_t size(::String s) { return s.size(); }
  static inline bool empty(::String s) { return s.empty(); }
  static inline std::string_view view(::String s) { return s.view(); }
  static inline std::string to_string(::String s) { return std::string(s.sv); }
  static inline char at(::String s, int64_t idx) {
    return s.sv[static_cast<size_t>(idx)];
  }
  static inline ::String substr(::String s, int64_t pos, int64_t len) {
    if (pos < 0 || static_cast<size_t>(pos) > s.sv.size()) {
      return ::String{};
    }
    if (len < 0) {
      return ::String{s.sv.substr(static_cast<size_t>(pos))};
    }
    return ::String{s.sv.substr(static_cast<size_t>(pos), static_cast<size_t>(len))};
  }
  static inline int64_t find(::String s, std::string_view needle, int64_t pos) {
    if (pos < 0 || static_cast<size_t>(pos) > s.sv.size()) {
      return -1;
    }
    size_t idx = s.sv.find(needle, static_cast<size_t>(pos));
    return idx == std::string_view::npos ? -1 : static_cast<int64_t>(idx);
  }
  static inline bool starts_with(::String s, std::string_view prefix) {
    return s.sv.size() >= prefix.size() && s.sv.substr(0, prefix.size()) == prefix;
  }
  static inline bool ends_with(::String s, std::string_view suffix) {
    return s.sv.size() >= suffix.size() &&
           s.sv.substr(s.sv.size() - suffix.size()) == suffix;
  }
};
}  // namespace inherents

// @bpl: pub type Slice ['r: Region, 'a]
template <typename A>
using Slice = bapel::Slice<A>;

// @bpl: pub Slice::size: forall ['r: Region, 'a] Slice 'r 'a -> i64
// @bpl: pub Slice::get: forall ['r: Region, 'a] (Slice 'r 'a, i64) -> 'a
namespace inherents {
struct Slice {
  Slice() = delete;

  template <typename A>
  static inline int64_t size(::Slice<A> s) { return s.size(); }
  template <typename A>
  static inline A get(::Slice<A> s, int64_t i) { return s[static_cast<size_t>(i)]; }
};
}  // namespace inherents

// @bpl: pub type MutSlice ['r: Region, 'a]
template <typename A>
using MutSlice = bapel::MutSlice<A>;

// @bpl: pub MutSlice::size: forall ['r: Region, 'a] MutSlice 'r 'a -> i64
// @bpl: pub MutSlice::get: forall ['r: Region, 'a] (MutSlice 'r 'a, i64) -> 'a
// @bpl: pub MutSlice::set: forall ['r: Region, 'a] (MutSlice 'r 'a, i64, 'a) -> ()
namespace inherents {
struct MutSlice {
  MutSlice() = delete;

  template <typename A>
  static inline int64_t size(::MutSlice<A> s) { return s.size(); }
  template <typename A>
  static inline A get(::MutSlice<A> s, int64_t i) { return s[static_cast<size_t>(i)]; }
  template <typename A>
  static inline std::monostate set(::MutSlice<A> s, int64_t i, A val) {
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
  static inline ::Vec<A> empty() { return ::Vec<A>(); }
  template <typename A>
  static inline ::Vec<A> mk(bapel::Region* r) { return ::Vec<A>(r); }
  template <typename A>
  static inline bool push(::Vec<A>* v, A val) { return v->push(std::move(val)); }
  template <typename A>
  static inline std::monostate pop_back(::Vec<A>* v) { v->pop_back(); return std::monostate(); }
  template <typename A>
  static inline int64_t size(::Vec<A>* v) { return v->size(); }
  template <typename A>
  static inline A get(::Vec<A>* v, int64_t i) { return v->at(i); }
  template <typename A>
  static inline A* get_ptr(::Vec<A>* v, int64_t i) { return &v->at(i); }
  template <typename A>
  static inline std::monostate set(::Vec<A>* v, int64_t i, A val) {
    v->at(i) = std::move(val);
    return std::monostate();
  }
  template <typename A>
  static inline std::monostate sort(::Vec<A>* v) { v->sort(); return std::monostate(); }
  template <typename A>
  static inline ::Slice<A> as_slice(::Vec<A>* v) { return v->as_slice(); }
  template <typename A>
  static inline ::MutSlice<A> as_mut_slice(::Vec<A>* v) { return v->as_mut_slice(); }
};
}  // namespace inherents

// @bpl: pub type StringBuilder ['r: Region]
using StringBuilder = bapel::StringBuilder;

// @bpl: pub StringBuilder::mk: forall ['r: Region] RegionHandle 'r -> StringBuilder 'r
// @bpl: pub StringBuilder::append: forall ['r: Region] (Ptr (StringBuilder 'r), StringView) -> bool
// @bpl: pub StringBuilder::size: forall ['r: Region] Ptr (StringBuilder 'r) -> i64
// @bpl: pub StringBuilder::freeze: forall ['r: Region] Ptr (StringBuilder 'r) -> String 'r
// @bpl: pub StringBuilder::to_string: forall ['r: Region] Ptr (StringBuilder 'r) -> stl::string
namespace inherents {
struct StringBuilder {
  StringBuilder() = delete;

  static inline ::StringBuilder mk(bapel::Region* r) { return ::StringBuilder(r); }
  static inline bool append(::StringBuilder* sb, std::string_view sv) { return sb->append(sv); }
  static inline int64_t size(::StringBuilder* sb) { return sb->size(); }
  static inline ::String freeze(::StringBuilder* sb) { return sb->freeze(); }
  static inline std::string to_string(::StringBuilder* sb) {
    auto rs = sb->freeze();
    return std::string(rs.view());
  }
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
  static inline ::Map<K, V> mk(bapel::Region* r) { return ::Map<K, V>(r); }
  template <typename K, typename V>
  static inline bool insert(::Map<K, V>* m, K k, V v) { return m->insert(std::move(k), std::move(v)); }
  template <typename K, typename V>
  static inline bool contains(::Map<K, V>* m, K* k) { return m->contains(*k); }
  template <typename K, typename V>
  static inline bool remove(::Map<K, V>* m, K* k) { return m->remove(*k); }
  template <typename K, typename V>
  static inline std::optional<V> get(::Map<K, V>* m, K* k) { return m->get_copy(*k); }
  template <typename K, typename V>
  static inline int64_t size(::Map<K, V>* m) { return m->size(); }
  template <typename K, typename V>
  static inline ::Vec<K> keys(::Map<K, V>* m) { return m->keys(); }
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
  static inline ::Set<K> mk(bapel::Region* r) { return ::Set<K>(r); }
  template <typename K>
  static inline bool insert(::Set<K>* s, K k) { return s->insert(std::move(k)); }
  template <typename K>
  static inline bool contains(::Set<K>* s, K* k) { return s->contains(*k); }
  template <typename K>
  static inline bool remove(::Set<K>* s, K* k) { return s->remove(*k); }
  template <typename K>
  static inline int64_t size(::Set<K>* s) { return s->size(); }
  template <typename K>
  static inline ::Vec<K> values(::Set<K>* s) { return s->values(); }
};
}  // namespace inherents
