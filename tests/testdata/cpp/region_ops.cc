
#include "bapel/core.h"
#include "bapel/region.h"
#include "region_ops_private.h"

int64_t testRegionAllocAndDefer() {
  int64_t result = static_cast<int64_t>(0);
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    {
      ::Node* p =
          __reg_rpc.try_alloc<::Node>({.val = static_cast<int64_t>(10)});
      if (::RegionMutPtr::is_set<::Node>(p)) {
        ::RegionMutPtr::get<::Node>(p).val = static_cast<int64_t>(42);
        result = readNode(p);
      };
      __reg_rpc.defer([&]() { return std::monostate(); });
      if (__reg_rpc.is_oom()) {
        result = (static_cast<int64_t>(0)) - (static_cast<int64_t>(1));
      };
      {
        std::pmr::monotonic_buffer_resource __arena_child(__reg_rpc.alloc);
        bapel::Region __reg_child(&__arena_child);
        {
          ::Node* c =
              __reg_child.try_alloc<::Node>({.val = static_cast<int64_t>(7)});
          if (::RegionMutPtr::is_set<::Node>(c)) {
            result = (result) + (readNode(c));
          };
        }
      };
    }
  };
  return result;
}
