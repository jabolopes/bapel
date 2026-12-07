#include "bapel/core_region.h"
#include "tests/test_util.h"

#include <cstdint>

namespace {

struct TestPoint {
  int64_t x;
  int64_t y;
};

}  // namespace

TEST(RegionTest, GlobalAllocAndAccess) {
  auto p = Global::alloc<TestPoint>(TestPoint{10, 20});
  EXPECT_TRUE(inherents::GlobalMutPtr<TestPoint>::is_set(p));
  EXPECT_FALSE(Global::is_oom());
  EXPECT_EQ(inherents::GlobalMutPtr<TestPoint>::get(p).x, 10);
  EXPECT_EQ(inherents::GlobalMutPtr<TestPoint>::get(p).y, 20);

  inherents::GlobalMutPtr<TestPoint>::set(p, TestPoint{30, 40});
  auto rp = inherents::GlobalMutPtr<TestPoint>::as_ptr(p);
  EXPECT_TRUE(inherents::GlobalPtr<TestPoint>::is_set(rp));
  EXPECT_EQ(inherents::GlobalPtr<TestPoint>::get(rp).x, 30);
  EXPECT_EQ(inherents::GlobalPtr<TestPoint>::get(rp).y, 40);

  auto unset_p = inherents::GlobalPtr<int64_t>::unset();
  EXPECT_FALSE(inherents::GlobalPtr<int64_t>::is_set(unset_p));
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
