
#include "bapel/core.h"
#include "bapel/region.h"
#include "bapel/stl.h"
#include "region_scope_private.h"

int64_t readNode(const ::Node* p) {
  if (!(::RegionPtr::is_set<::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return ::RegionPtr::get<::Node>(p).val;
}

int64_t sumTwo(const ::Node* a, const ::Node* b) {
  return (readNode(a)) + (readNode(b));
}

::Node* makeNode(bapel::Region* reg, int64_t v) {
  return ::RegionHandle::alloc<::Node>(reg, {.val = v});
}

int64_t readWithOffset(int64_t offset, const ::Node* p) {
  if (!(::RegionPtr::is_set<::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return (::RegionPtr::get<::Node>(p).val) + (offset);
}

int64_t testRegionScope() {
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
    {
      ::Node* a = makeNode(rpc, static_cast<int64_t>(10));
      ::Node* b =
          ::RegionHandle::alloc<::Node>(rpc, {.val = static_cast<int64_t>(20)});
      int64_t s = sumTwo(a, b);
      int64_t w = readWithOffset(static_cast<int64_t>(5), a);
      return (s) + (w);
    }
  };
}
