
#include "region_ops.h"

#include "bapel/core.h"
#include "bapel/region.h"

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
    bapel::ArenaRegion __arena_rpc("rpc", &bapel::global_region());
    bapel::Region* rpc = &__arena_rpc.region;
    {
      ::modules::region_ops::Node* p =
          ::RegionHandle::alloc<::modules::region_ops::Node>(
              rpc, {.val = static_cast<int64_t>(10)});
      if (::RegionMutPtr::is_set<::modules::region_ops::Node>(p)) {
        ::RegionMutPtr::get<::modules::region_ops::Node>(p).val =
            static_cast<int64_t>(42);
        result = ::modules::region_ops::internal::readNode(p);
        std::monostate();
      };
      ::RegionHandle::defer(rpc, []() { return std::monostate(); });
      if (::RegionHandle::is_oom(rpc)) {
        result = ::modules::bapel_core::traits::Numeric<int64_t>::sub(
            static_cast<int64_t>(0), static_cast<int64_t>(1));
        std::monostate();
      };
      {
        bapel::ArenaRegion __arena_child("child", rpc);
        bapel::Region* child = &__arena_child.region;
        {
          ::modules::region_ops::Node* c =
              ::RegionHandle::alloc<::modules::region_ops::Node>(
                  child, {.val = static_cast<int64_t>(7)});
          if (::RegionMutPtr::is_set<::modules::region_ops::Node>(c)) {
            result = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                result, ::modules::region_ops::internal::readNode(c));
            std::monostate();
          };
        }
      };
      std::monostate();
    }
  };
  return result;
}

}  // namespace modules::region_ops::internal
