
#include "bapel/core.h"
#include "bapel/region.h"
#include "region_ops_private.h"

namespace modules::region_ops::internal {
int64_t readNode(const ::modules::region_ops::Node* p) {
  if (!(::RegionPtr::is_set<::modules::region_ops::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return ::RegionPtr::get<::modules::region_ops::Node>(p).val;
}

}  // namespace modules::region_ops::internal
namespace modules::region_ops::internal {
int64_t testRegionAllocAndDefer() {
  int64_t result = static_cast<int64_t>(0);
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
    {
      ::modules::region_ops::Node* p =
          ::RegionHandle::alloc<::modules::region_ops::Node>(
              rpc, {.val = static_cast<int64_t>(10)});
      if (::RegionMutPtr::is_set<::modules::region_ops::Node>(p)) {
        ::RegionMutPtr::get<::modules::region_ops::Node>(p).val =
            static_cast<int64_t>(42);
        result = ::modules::region_ops::internal::readNode(p);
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
          ::modules::region_ops::Node* c =
              ::RegionHandle::alloc<::modules::region_ops::Node>(
                  child, {.val = static_cast<int64_t>(7)});
          if (::RegionMutPtr::is_set<::modules::region_ops::Node>(c)) {
            result = (result) + (::modules::region_ops::internal::readNode(c));
          };
        }
      };
    }
  };
  return result;
}

}  // namespace modules::region_ops::internal
