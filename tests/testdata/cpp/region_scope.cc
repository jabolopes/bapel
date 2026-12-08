
#include "bapel/core.h"
#include "bapel/region.h"
#include "region_scope_private.h"

int64_t testRegionScope() {
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    {
      ::Node* a =
          __reg_rpc.try_alloc<::Node>({.val = static_cast<int64_t>(10)});
      ::Node* b =
          __reg_rpc.try_alloc<::Node>({.val = static_cast<int64_t>(20)});
      int64_t s = sumTwo(a, b);
      int64_t w = readWithOffset(static_cast<int64_t>(5), a);
      return (s) + (w);
    }
  };
}
