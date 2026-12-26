#pragma once

#include "bapel/core_impl.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <map>
#include <memory_resource>
#include <mutex>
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
using MutSlice = std::span<T>;

inline Slice<uint8_t> RegionString::as_bytes() const {
  return Slice<uint8_t>(reinterpret_cast<const uint8_t*>(sv.data()), sv.size());
}

inline std::atomic<bool>& region_stats_enabled() {
  static std::atomic<bool> enabled{false};
  return enabled;
}

inline std::atomic<uint64_t>& mem_chunk_alloc_ns() {
  static std::atomic<uint64_t> ns{0};
  return ns;
}

inline std::atomic<uint64_t>& mem_chunk_free_ns() {
  static std::atomic<uint64_t> ns{0};
  return ns;
}

inline std::atomic<uint64_t>& mem_defer_ns() {
  static std::atomic<uint64_t> ns{0};
  return ns;
}

class CountingResource : public std::pmr::memory_resource {
 public:
  explicit CountingResource(std::pmr::memory_resource* upstream = std::pmr::new_delete_resource())
      : upstream_(upstream ? upstream : std::pmr::new_delete_resource()) {}

  uint64_t chunk_allocs() const { return chunk_allocs_; }
  uint64_t chunk_frees() const { return chunk_frees_; }
  uint64_t chunk_bytes() const { return chunk_bytes_; }

 protected:
  void* do_allocate(size_t bytes, size_t alignment) override {
    if (region_stats_enabled()) {
      auto t0 = std::chrono::steady_clock::now();
      void* p = upstream_->allocate(bytes, alignment);
      auto t1 = std::chrono::steady_clock::now();
      mem_chunk_alloc_ns() += static_cast<uint64_t>(
          std::chrono::duration_cast<std::chrono::nanoseconds>(t1 - t0).count());
      ++chunk_allocs_;
      chunk_bytes_ += bytes;
      return p;
    }
    void* p = upstream_->allocate(bytes, alignment);
    ++chunk_allocs_;
    chunk_bytes_ += bytes;
    return p;
  }

  void do_deallocate(void* p, size_t bytes, size_t alignment) override {
    if (region_stats_enabled()) {
      auto t0 = std::chrono::steady_clock::now();
      upstream_->deallocate(p, bytes, alignment);
      auto t1 = std::chrono::steady_clock::now();
      mem_chunk_free_ns() += static_cast<uint64_t>(
          std::chrono::duration_cast<std::chrono::nanoseconds>(t1 - t0).count());
      ++chunk_frees_;
      return;
    }
    upstream_->deallocate(p, bytes, alignment);
    ++chunk_frees_;
  }

  bool do_is_equal(const std::pmr::memory_resource& other) const noexcept override {
    return this == &other;
  }

 private:
  std::pmr::memory_resource* upstream_;
  uint64_t chunk_allocs_ = 0;
  uint64_t chunk_frees_ = 0;
  uint64_t chunk_bytes_ = 0;
};

struct RegionStatsEntry {
  uint64_t instances = 0;
  uint64_t total_bytes = 0;
  uint64_t peak_bytes = 0;
  uint64_t alloc_count = 0;
  uint64_t chunk_allocs = 0;
  uint64_t chunk_frees = 0;
  uint64_t chunk_bytes = 0;
};

inline std::mutex& region_stats_mutex() {
  static auto* mu = new std::mutex();
  return *mu;
}

inline std::map<std::string, RegionStatsEntry>& region_stats_table() {
  static auto* table = new std::map<std::string, RegionStatsEntry>();
  return *table;
}

inline void record_region_stats(const std::string& path, uint64_t bytes, uint64_t allocs,
                                uint64_t c_allocs, uint64_t c_frees, uint64_t c_bytes) {
  std::lock_guard<std::mutex> lock(region_stats_mutex());
  auto& entry = region_stats_table()[path];
  ++entry.instances;
  entry.total_bytes += bytes;
  if (bytes > entry.peak_bytes) entry.peak_bytes = bytes;
  entry.alloc_count += allocs;
  entry.chunk_allocs += c_allocs;
  entry.chunk_frees += c_frees;
  entry.chunk_bytes += c_bytes;
}

#if defined(__SANITIZE_ADDRESS__)
#define BAPEL_REGION_SAN 1
#elif defined(__has_feature)
#if __has_feature(address_sanitizer)
#define BAPEL_REGION_SAN 1
#endif
#endif

struct ArenaRegion;

struct Region {
  std::pmr::memory_resource* alloc = nullptr;
  bool oom = false;
  DeferNode* defer_head = nullptr;
  uint64_t bytes_allocated_ = 0;
  uint64_t alloc_count_ = 0;
  const char* name_ = nullptr;
  Region* parent_ = nullptr;
  CountingResource* upstream_ = nullptr;
  bool stats_flushed_ = false;
  std::vector<std::unique_ptr<ArenaRegion>> owned_children_;
#ifdef BAPEL_REGION_SAN
  std::atomic<bool> destroyed_{false};
  std::atomic<int> active_ops_{0};

  struct SanOpGuard {
    Region* r;
    explicit SanOpGuard(Region* reg) : r(reg) {
      if (r->destroyed_.load(std::memory_order_acquire)) {
        std::fprintf(stderr, "BAPEL SAN ERROR: access after destroy on region '%s'\n",
                     r->name_ ? r->name_ : "<unnamed>");
        std::abort();
      }
      if (r->active_ops_.fetch_add(1, std::memory_order_acq_rel) != 0) {
        std::fprintf(stderr, "BAPEL SAN ERROR: concurrent access to region '%s'\n",
                     r->name_ ? r->name_ : "<unnamed>");
        std::abort();
      }
    }
    ~SanOpGuard() { r->active_ops_.fetch_sub(1, std::memory_order_acq_rel); }
  };
#endif

  Region() = default;
  explicit Region(std::pmr::memory_resource* a, bool is_oom = false,
                  const char* name = nullptr, Region* parent = nullptr,
                  CountingResource* upstream = nullptr)
      : alloc(a), oom(is_oom), defer_head(nullptr),
        name_(name), parent_(parent), upstream_(upstream) {}

  Region(const Region&) = delete;
  Region& operator=(const Region&) = delete;

  inline ~Region();
  inline void merge(std::unique_ptr<ArenaRegion> child);

  std::string stats_path() const {
    if (!name_) return "Global";
    if (!parent_) return std::string(name_);
    return parent_->stats_path() + "/" + name_;
  }

  void flush_stats() {
    if (stats_flushed_) return;
    stats_flushed_ = true;
    if (!region_stats_enabled() || !name_) return;
    uint64_t ca = upstream_ ? upstream_->chunk_allocs() : 0;
    uint64_t cf = upstream_ ? upstream_->chunk_frees() : 0;
    uint64_t cb = upstream_ ? upstream_->chunk_bytes() : 0;
    record_region_stats(stats_path(), bytes_allocated_, alloc_count_, ca, cf, cb);
  }

  uint64_t bytes_allocated() const { return bytes_allocated_; }
  uint64_t alloc_count() const { return alloc_count_; }
  uint64_t chunk_allocs() const { return upstream_ ? upstream_->chunk_allocs() : 0; }
  uint64_t chunk_frees() const { return upstream_ ? upstream_->chunk_frees() : 0; }
  uint64_t chunk_bytes() const { return upstream_ ? upstream_->chunk_bytes() : 0; }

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
#ifdef BAPEL_REGION_SAN
    SanOpGuard san_guard(this);
#endif
    if (oom || !alloc) {
      oom = true;
      return nullptr;
    }
    try {
      void* p = alloc->allocate(bytes, alignment);
      bytes_allocated_ += bytes;
      ++alloc_count_;
      return p;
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
    if (needed > buf_.capacity()) {
      int64_t new_cap = buf_.capacity() == 0 ? 64 : buf_.capacity() * 2;
      while (new_cap < needed) new_cap *= 2;
      if (!buf_.reserve(new_cap)) return false;
    }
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
struct MapIter {
  using Iter = typename std::pmr::unordered_map<K, V>::const_iterator;
  Iter cur{};
  Iter end{};
  bool valid = false;

  std::optional<std::tuple<K, V>> next() {
    if (!valid || cur == end) return std::nullopt;
    auto res = std::make_tuple(cur->first, cur->second);
    ++cur;
    return res;
  }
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

  MapIter<K, V> iter() const {
    if (!impl_) return MapIter<K, V>{};
    return MapIter<K, V>{impl_->map.cbegin(), impl_->map.cend(), true};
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
struct SetIter {
  using Iter = typename std::pmr::unordered_set<K>::const_iterator;
  Iter cur{};
  Iter end{};
  bool valid = false;

  std::optional<K> next() {
    if (!valid || cur == end) return std::nullopt;
    K res = *cur;
    ++cur;
    return res;
  }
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

  SetIter<K> iter() const {
    if (!impl_) return SetIter<K>{};
    return SetIter<K>{impl_->set.cbegin(), impl_->set.cend(), true};
  }

 private:
  SetImpl<K>* impl_ = nullptr;
};

inline std::pmr::unsynchronized_pool_resource& global_pool() {
  static std::pmr::unsynchronized_pool_resource pool;
  return pool;
}

inline Region& global_region() {
  static Region r{&global_pool(), false, "Global", nullptr, nullptr};
  return r;
}

inline void dump_region_stats() {
  const auto& g = global_region();
  std::fprintf(stderr,
               "REGION Global instances=1 peak=%llu total=%llu allocs=%llu chunk_allocs=%llu chunk_frees=%llu chunk_bytes=%llu\n",
               static_cast<unsigned long long>(g.bytes_allocated()),
               static_cast<unsigned long long>(g.bytes_allocated()),
               static_cast<unsigned long long>(g.alloc_count()),
               static_cast<unsigned long long>(g.chunk_allocs()),
               static_cast<unsigned long long>(g.chunk_frees()),
               static_cast<unsigned long long>(g.chunk_bytes()));
  {
    std::lock_guard<std::mutex> lock(region_stats_mutex());
    for (const auto& [path, e] : region_stats_table()) {
      std::fprintf(stderr,
                   "REGION %s instances=%llu peak=%llu total=%llu allocs=%llu chunk_allocs=%llu chunk_frees=%llu chunk_bytes=%llu\n",
                   path.c_str(),
                   static_cast<unsigned long long>(e.instances),
                   static_cast<unsigned long long>(e.peak_bytes),
                   static_cast<unsigned long long>(e.total_bytes),
                   static_cast<unsigned long long>(e.alloc_count),
                   static_cast<unsigned long long>(e.chunk_allocs),
                   static_cast<unsigned long long>(e.chunk_frees),
                   static_cast<unsigned long long>(e.chunk_bytes));
    }
  }
  uint64_t ca_ms = mem_chunk_alloc_ns().load(std::memory_order_relaxed) / 1000000;
  uint64_t cf_ms = mem_chunk_free_ns().load(std::memory_order_relaxed) / 1000000;
  uint64_t df_ms = mem_defer_ns().load(std::memory_order_relaxed) / 1000000;
  uint64_t tot_ms = (mem_chunk_alloc_ns().load(std::memory_order_relaxed) +
                     mem_chunk_free_ns().load(std::memory_order_relaxed) +
                     mem_defer_ns().load(std::memory_order_relaxed)) / 1000000;
  std::fprintf(stderr,
               "MEM chunk_alloc_ms=%llu chunk_free_ms=%llu defer_ms=%llu total_ms=%llu\n",
               static_cast<unsigned long long>(ca_ms),
               static_cast<unsigned long long>(cf_ms),
               static_cast<unsigned long long>(df_ms),
               static_cast<unsigned long long>(tot_ms));
}

inline Context& global_ctx() {
  thread_local Context c{&global_region()};
  return c;
}

struct ArenaRegion {
  CountingResource counting;
  std::pmr::monotonic_buffer_resource arena;
  Region region;

  explicit ArenaRegion(std::pmr::memory_resource* upstream = std::pmr::new_delete_resource())
      : counting(upstream), arena(&counting), region(&arena, false, nullptr, nullptr, &counting) {}

  ArenaRegion(const char* name, Region* parent,
              std::pmr::memory_resource* upstream = std::pmr::new_delete_resource())
      : counting(upstream), arena(&counting), region(&arena, false, name, parent, &counting) {}

  ~ArenaRegion() {
    if (region_stats_enabled()) {
      auto t0 = std::chrono::steady_clock::now();
      region.run_defers();
      auto t1 = std::chrono::steady_clock::now();
      mem_defer_ns() += static_cast<uint64_t>(
          std::chrono::duration_cast<std::chrono::nanoseconds>(t1 - t0).count());
    } else {
      region.run_defers();
    }
    arena.release();
#ifdef BAPEL_REGION_SAN
    if (counting.chunk_allocs() != counting.chunk_frees()) {
      std::fprintf(stderr, "BAPEL SAN ERROR: chunk leak in region '%s' (%llu allocs != %llu frees)\n",
                   region.name_ ? region.name_ : "<unnamed>",
                   static_cast<unsigned long long>(counting.chunk_allocs()),
                   static_cast<unsigned long long>(counting.chunk_frees()));
      std::abort();
    }
#endif
    region.flush_stats();
  }

  ArenaRegion(const ArenaRegion&) = delete;
  ArenaRegion& operator=(const ArenaRegion&) = delete;
};

inline Region::~Region() {
#ifdef BAPEL_REGION_SAN
  if (destroyed_.exchange(true, std::memory_order_acq_rel)) {
    std::fprintf(stderr, "BAPEL SAN ERROR: double-destroy of region '%s'\n",
                 name_ ? name_ : "<unnamed>");
    std::abort();
  }
#endif
  run_defers();
  owned_children_.clear();
  flush_stats();
}

inline void Region::merge(std::unique_ptr<ArenaRegion> child) {
#ifdef BAPEL_REGION_SAN
  SanOpGuard san_guard(this);
#endif
  if (child) {
    owned_children_.push_back(std::move(child));
  }
}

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
