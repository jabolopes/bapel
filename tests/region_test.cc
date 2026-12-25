#include "bapel/core_region.h"
#include "bapel/core_string.h"

#include <atomic>
#include <cstdint>
#include <functional>
#include <iostream>
#include <string>
#include <thread>
#include <vector>

namespace {
struct TestEntry {
  std::string name;
  std::function<void(int&)> fn;
};
std::vector<TestEntry>& test_registry() {
  static std::vector<TestEntry> r;
  return r;
}
}  // namespace

#define TEST(suite, name)                                                                     \
  static void suite##_##name(int& _fails);                                                    \
  static struct suite##_##name##_Reg {                                                        \
    suite##_##name##_Reg() { test_registry().push_back({#suite "." #name, suite##_##name}); } \
  } suite##_##name##_reg;                                                                     \
  static void suite##_##name(int& _fails)

#define EXPECT_TRUE(cond)                                                               \
  do {                                                                                  \
    if (!(cond)) {                                                                      \
      std::cerr << __FILE__ << ":" << __LINE__ << ": EXPECT_TRUE failed: " #cond "\n"; \
      ++_fails;                                                                         \
    }                                                                                   \
  } while (0)
#define EXPECT_FALSE(cond) EXPECT_TRUE(!(cond))
#define EXPECT_EQ(a, b)                                                                       \
  do {                                                                                        \
    auto _a = (a); auto _b = (b);                                                             \
    if (!(_a == _b)) {                                                                        \
      std::cerr << __FILE__ << ":" << __LINE__ << ": EXPECT_EQ failed: " #a " == " #b "\n";  \
      ++_fails;                                                                               \
    }                                                                                         \
  } while (0)
#define EXPECT_NE(a, b) EXPECT_TRUE((a) != (b))
#define ASSERT_TRUE(cond) do { if (!(cond)) { EXPECT_TRUE(cond); return; } } while (0)
#define ASSERT_FALSE(cond) ASSERT_TRUE(!(cond))
#define ASSERT_EQ(a, b) do { auto _a = (a); auto _b = (b); if (!(_a == _b)) { EXPECT_EQ(_a, _b); return; } } while (0)
#define ASSERT_NE(a, b) ASSERT_TRUE((a) != (b))

namespace {

struct TestPoint {
  int64_t x;
  int64_t y;
};

struct TrackedResource {
  int id;
  std::vector<int>* log;
  ~TrackedResource() { log->push_back(id); }
};

}  // namespace

TEST(RegionTest, GlobalAllocAndAccess) {
  auto p = ::modules::bapel_region::global_alloc<TestPoint>(TestPoint{10, 20});
  EXPECT_TRUE(::modules::bapel_region::inherents::GlobalMutPtr<TestPoint>::is_set(p));
  EXPECT_FALSE(::modules::bapel_region::global_is_oom());
  EXPECT_EQ(::modules::bapel_region::inherents::GlobalMutPtr<TestPoint>::get(p).x, 10);
  EXPECT_EQ(::modules::bapel_region::inherents::GlobalMutPtr<TestPoint>::get(p).y, 20);

  ::modules::bapel_region::inherents::GlobalMutPtr<TestPoint>::set(p, TestPoint{30, 40});
  auto rp = ::modules::bapel_region::inherents::GlobalMutPtr<TestPoint>::as_ptr(p);
  EXPECT_TRUE(::modules::bapel_region::inherents::GlobalPtr<TestPoint>::is_set(rp));
  EXPECT_EQ(::modules::bapel_region::inherents::GlobalPtr<TestPoint>::get(rp).x, 30);
  EXPECT_EQ(::modules::bapel_region::inherents::GlobalPtr<TestPoint>::get(rp).y, 40);

  auto unset_p = ::modules::bapel_region::inherents::GlobalPtr<int64_t>::unset();
  EXPECT_FALSE(::modules::bapel_region::inherents::GlobalPtr<int64_t>::is_set(unset_p));
}

TEST(RegionTest, BoundedArenaStickyOom) {
  alignas(TestPoint) unsigned char buf[sizeof(TestPoint)];
  std::pmr::monotonic_buffer_resource arena(buf, sizeof(buf), std::pmr::null_memory_resource());
  bapel::Region r{&arena, false};

  EXPECT_FALSE(r.is_oom());
  auto* first = r.try_alloc<TestPoint>(1, 2);
  EXPECT_TRUE(first != nullptr);
  EXPECT_FALSE(r.is_oom());
  EXPECT_EQ(first->x, 1);
  EXPECT_EQ(first->y, 2);

  // Buffer is now full; next allocation must fail and set sticky oom.
  auto* second = r.try_alloc<TestPoint>(3, 4);
  EXPECT_TRUE(second == nullptr);
  EXPECT_TRUE(r.is_oom());

  // Even a tiny allocation must short-circuit once sticky oom is set.
  auto* third = r.try_alloc<char>('a');
  EXPECT_TRUE(third == nullptr);
  EXPECT_TRUE(r.is_oom());
}

TEST(RegionTest, NullAllocatorSetsOom) {
  bapel::Region r{nullptr, false};
  auto* p = r.try_alloc<int64_t>(7);
  EXPECT_TRUE(p == nullptr);
  EXPECT_TRUE(r.is_oom());
}

TEST(RegionTest, DeferLifoOrderAndOwn) {
  std::vector<int> log;
  {
    unsigned char buf[1024];
    std::pmr::monotonic_buffer_resource arena(buf, sizeof(buf), std::pmr::null_memory_resource());
    bapel::Region r(&arena);

    EXPECT_TRUE(r.defer([&log]() { log.push_back(1); }));
    auto* res = r.try_alloc<TrackedResource>(2, &log);
    EXPECT_TRUE(res != nullptr);
    EXPECT_TRUE(r.own(res));
    EXPECT_TRUE(r.defer([&log]() { log.push_back(3); }));
    EXPECT_EQ(static_cast<int>(log.size()), 0);
  }
  // LIFO execution on region exit: 3, 2, 1.
  EXPECT_EQ(static_cast<int>(log.size()), 3);
  EXPECT_EQ(log[0], 3);
  EXPECT_EQ(log[1], 2);
  EXPECT_EQ(log[2], 1);
}

TEST(RegionTest, DeferOnOomFailsGracefully) {
  bapel::Region r(std::pmr::null_memory_resource());
  int called = 0;
  EXPECT_FALSE(r.defer([&called]() { ++called; }));
  EXPECT_TRUE(r.is_oom());
  r.run_defers();
  EXPECT_EQ(called, 0);
}

TEST(RegionTest, SliceAndRegionString) {
  unsigned char buf[256];
  std::pmr::monotonic_buffer_resource arena(buf, sizeof(buf), std::pmr::null_memory_resource());
  bapel::Region r(&arena);

  bapel::RegionString s = r.copy_string("hello");
  EXPECT_FALSE(r.is_oom());
  EXPECT_EQ(s.size(), 5);
  EXPECT_EQ(s.view(), "hello");
  auto bytes = s.as_bytes();
  EXPECT_EQ(static_cast<int>(bytes.size()), 5);
  EXPECT_EQ(bytes[0], static_cast<uint8_t>('h'));
  EXPECT_EQ(bytes[4], static_cast<uint8_t>('o'));
}

TEST(RegionTest, VecGrowthCloneIntoAndOom) {
  unsigned char buf1[1024];
  std::pmr::monotonic_buffer_resource arena1(buf1, sizeof(buf1), std::pmr::null_memory_resource());
  bapel::Region r1(&arena1);

  bapel::Vec<int64_t> v(&r1);
  for (int64_t i = 0; i < 10; ++i) {
    EXPECT_TRUE(v.push(i * 10));
  }
  EXPECT_FALSE(r1.is_oom());
  EXPECT_EQ(v.size(), 10);
  EXPECT_EQ(v.at(0), 0);
  EXPECT_EQ(v.at(9), 90);

  // MutSlice modifies in place and downgrades to Slice.
  bapel::MutSlice<int64_t> ms = v.as_mut_slice();
  ms[3] = 999;
  bapel::Slice<int64_t> s = ms;
  EXPECT_EQ(s[3], 999);

  // Explicit clone_into another region.
  unsigned char buf2[1024];
  std::pmr::monotonic_buffer_resource arena2(buf2, sizeof(buf2), std::pmr::null_memory_resource());
  bapel::Region r2(&arena2);
  bapel::Vec<int64_t> v2 = v.clone_into(&r2);
  EXPECT_FALSE(r2.is_oom());
  EXPECT_EQ(v2.size(), 10);
  EXPECT_EQ(v2.at(3), 999);

  // OOM on zero-capacity region.
  bapel::Region r_oom(std::pmr::null_memory_resource());
  bapel::Vec<int64_t> v_oom(&r_oom);
  EXPECT_FALSE(v_oom.push(1));
  EXPECT_TRUE(r_oom.is_oom());
}

TEST(RegionTest, StringBuilderFreeze) {
  unsigned char buf[512];
  std::pmr::monotonic_buffer_resource arena(buf, sizeof(buf), std::pmr::null_memory_resource());
  bapel::Region r(&arena);

  bapel::StringBuilder sb(&r);
  EXPECT_TRUE(sb.append("hello"));
  EXPECT_TRUE(sb.append(", "));
  EXPECT_TRUE(sb.append("regions!"));
  EXPECT_FALSE(r.is_oom());

  bapel::RegionString frozen = sb.freeze();
  EXPECT_EQ(frozen.view(), "hello, regions!");
  EXPECT_EQ(frozen.size(), 15);
}

TEST(RegionTest, MapInsertLookupAndOom) {
  unsigned char buf[4096];
  std::pmr::monotonic_buffer_resource arena(buf, sizeof(buf), std::pmr::null_memory_resource());
  bapel::Region r(&arena);

  bapel::Map<int64_t, int64_t> m(&r);
  EXPECT_TRUE(m.insert(1, 100));
  EXPECT_TRUE(m.insert(2, 200));
  EXPECT_TRUE(m.insert(1, 150));
  EXPECT_FALSE(r.is_oom());
  EXPECT_EQ(m.size(), 2);
  EXPECT_TRUE(m.contains(1));
  EXPECT_FALSE(m.contains(3));
  EXPECT_EQ(m.get_copy(1).value(), 150);
  EXPECT_EQ(m.get_copy(2).value(), 200);
  EXPECT_FALSE(m.get_copy(3).has_value());

  bapel::Region r_oom(std::pmr::null_memory_resource());
  bapel::Map<int64_t, int64_t> m_oom(&r_oom);
  EXPECT_FALSE(m_oom.insert(1, 10));
  EXPECT_TRUE(r_oom.is_oom());
}

TEST(RegionTest, SetInsertContainsRemoveAndOom) {
  bapel::ArenaRegion ar;
  bapel::Set<int64_t> s(&ar.region);
  EXPECT_TRUE(s.insert(10));
  EXPECT_TRUE(s.insert(20));
  EXPECT_TRUE(s.insert(10));
  EXPECT_EQ(s.size(), 2);
  EXPECT_TRUE(s.contains(10));
  EXPECT_TRUE(s.contains(20));
  EXPECT_FALSE(s.contains(30));
  EXPECT_TRUE(s.remove(10));
  EXPECT_FALSE(s.contains(10));
  EXPECT_EQ(s.size(), 1);
  auto vals = s.values();
  EXPECT_EQ(vals.size(), 1);
  EXPECT_EQ(vals.at(0), 20);

  bapel::Region r_oom(std::pmr::null_memory_resource());
  bapel::Set<int64_t> s_oom(&r_oom);
  EXPECT_FALSE(s_oom.insert(1));
  EXPECT_TRUE(r_oom.is_oom());
}

TEST(RegionTest, StringMethodsAndHashKey) {
  bapel::ArenaRegion ar;
  auto s = ::modules::bapel_core::inherents::String::clone_into(bapel::RegionString("hello_world"), &ar.region);
  EXPECT_FALSE(::modules::bapel_core::inherents::String::empty(s));
  EXPECT_EQ(::modules::bapel_core::inherents::String::size(s), 11);
  EXPECT_EQ(::modules::bapel_core::inherents::String::at(s, 0), 'h');
  EXPECT_EQ(::modules::bapel_core::inherents::String::at(s, 5), '_');
  EXPECT_EQ(::modules::bapel_core::inherents::String::substr(s, 0, 5).view(), "hello");
  EXPECT_EQ(::modules::bapel_core::inherents::String::substr(s, 6, -1).view(), "world");
  EXPECT_EQ(::modules::bapel_core::inherents::String::find(s, "world", 0), 6);
  EXPECT_EQ(::modules::bapel_core::inherents::String::find(s, "xyz", 0), -1);
  EXPECT_TRUE(::modules::bapel_core::inherents::String::starts_with(s, "hello"));
  EXPECT_FALSE(::modules::bapel_core::inherents::String::starts_with(s, "world"));
  EXPECT_TRUE(::modules::bapel_core::inherents::String::ends_with(s, "world"));
  EXPECT_FALSE(::modules::bapel_core::inherents::String::ends_with(s, "hello"));

  // Map and Set keyed by RegionString, plus Vec<RegionString>::sort
  auto a = ::modules::bapel_core::inherents::String::clone_into(bapel::RegionString("beta"), &ar.region);
  auto b = ::modules::bapel_core::inherents::String::clone_into(bapel::RegionString("alpha"), &ar.region);
  bapel::Set<bapel::RegionString> set(&ar.region);
  EXPECT_TRUE(set.insert(a));
  EXPECT_TRUE(set.insert(b));
  EXPECT_TRUE(set.contains(a));
  EXPECT_TRUE(set.contains(bapel::RegionString("alpha")));

  auto vals = set.values();
  vals.sort();
  EXPECT_EQ(vals.at(0).view(), "alpha");
  EXPECT_EQ(vals.at(1).view(), "beta");
}

TEST(RegionTest, MultiThreadedConcurrentRegionsAndGlobal) {
  constexpr int kThreads = 8;
  constexpr int kIters = 100;
  std::atomic<int64_t> defer_runs{0};
  std::atomic<int64_t> total_sum{0};

  bapel::region_stats_enabled() = true;
  std::vector<std::thread> threads;
  threads.reserve(kThreads);
  for (int t = 0; t < kThreads; ++t) {
    threads.emplace_back([t, &defer_runs, &total_sum]() {
      int64_t local_sum = 0;
      for (int i = 0; i < kIters; ++i) {
        bapel::ArenaRegion req("rpc_req", &bapel::global_region());
        bapel::RegionScope scope(&req.region);
        bapel::Vec<int64_t> v(&req.region);
        for (int j = 0; j < 16; ++j) {
          v.push(t * 100 + j);
        }
        auto s = req.region.copy_string("hello_rpc");
        local_sum += v.at(15) + static_cast<int64_t>(s.view().size());
        req.region.defer([&defer_runs]() { defer_runs.fetch_add(1, std::memory_order_relaxed); });

        // Also exercise shared Global region allocation & defer
        int64_t* gp = bapel::global_region().try_alloc<int64_t>(t + i);
        if (gp) local_sum += *gp;
      }
      total_sum.fetch_add(local_sum, std::memory_order_relaxed);
    });
  }
  for (auto& th : threads) th.join();
  bapel::region_stats_enabled() = false;

  EXPECT_EQ(defer_runs.load(), kThreads * kIters);
  EXPECT_TRUE(total_sum.load() > 0);
}

int main() {
  int total_fails = 0;
  for (const auto& t : test_registry()) {
    int fails = 0;
    t.fn(fails);
    if (fails > 0) {
      std::cerr << "[  FAILED  ] " << t.name << "\n";
      total_fails += fails;
    }
  }
  return total_fails == 0 ? 0 : 1;
}
