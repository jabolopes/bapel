
#include "bapel/core.h"
#include "bapel/region.h"
#include "bapel/stl.h"
#include "region_ops_private.h"

int64_t readNode(const ::Node* p) {
  if (!(::RegionPtr::is_set<::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return ::RegionPtr::get<::Node>(p).val;
}

int64_t testRegionAllocAndDefer() {
  int64_t result = static_cast<int64_t>(0);
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
    {
      ::Node* p =
          ::RegionHandle::alloc<::Node>(rpc, {.val = static_cast<int64_t>(10)});
      if (::RegionMutPtr::is_set<::Node>(p)) {
        ::RegionMutPtr::get<::Node>(p).val = static_cast<int64_t>(42);
        result = readNode(p);
      };
      ::RegionHandle::defer(rpc, [&]() { return std::monostate(); });
      if (::RegionHandle::is_oom(rpc)) {
        result = (static_cast<int64_t>(0)) - (static_cast<int64_t>(1));
      };
      {
        std::pmr::monotonic_buffer_resource __arena_child(__reg_rpc.alloc);
        bapel::Region __reg_child(&__arena_child);
        bapel::Region* child = &__reg_child;
        {
          ::Node* c = ::RegionHandle::alloc<::Node>(
              child, {.val = static_cast<int64_t>(7)});
          if (::RegionMutPtr::is_set<::Node>(c)) {
            result = (result) + (readNode(c));
          };
        }
      };
    }
  };
  return result;
}
