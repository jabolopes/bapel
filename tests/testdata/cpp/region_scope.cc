
#include "bapel/core.h"
#include "bapel/region.h"
#include "region_scope_private.h"

namespace modules::region_scope::internal {
int64_t readNode(const ::modules::region_scope::Node* p) {
  if (!(::RegionPtr::is_set<::modules::region_scope::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return ::RegionPtr::get<::modules::region_scope::Node>(p).val;
}

}  // namespace modules::region_scope::internal
namespace modules::region_scope::internal {
int64_t sumTwo(const ::modules::region_scope::Node* a,
               const ::modules::region_scope::Node* b) {
  return (::modules::region_scope::internal::readNode(a)) +
         (::modules::region_scope::internal::readNode(b));
}

}  // namespace modules::region_scope::internal
namespace modules::region_scope::internal {
::modules::region_scope::Node* makeNode(bapel::Region* reg, int64_t v) {
  return ::RegionHandle::alloc<::modules::region_scope::Node>(reg, {.val = v});
}

}  // namespace modules::region_scope::internal
namespace modules::region_scope::internal {
int64_t readWithOffset(int64_t offset, const ::modules::region_scope::Node* p) {
  if (!(::RegionPtr::is_set<::modules::region_scope::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return (::RegionPtr::get<::modules::region_scope::Node>(p).val) + (offset);
}

}  // namespace modules::region_scope::internal
namespace modules::region_scope::internal {
int64_t testRegionScope() {
  {
    std::pmr::monotonic_buffer_resource __arena_rpc(
        bapel::global_region().alloc);
    bapel::Region __reg_rpc(&__arena_rpc);
    bapel::Region* rpc = &__reg_rpc;
    {
      ::modules::region_scope::Node* a =
          ::modules::region_scope::internal::makeNode(rpc,
                                                      static_cast<int64_t>(10));
      ::modules::region_scope::Node* b =
          ::RegionHandle::alloc<::modules::region_scope::Node>(
              rpc, {.val = static_cast<int64_t>(20)});
      int64_t s = ::modules::region_scope::internal::sumTwo(a, b);
      int64_t w = ::modules::region_scope::internal::readWithOffset(
          static_cast<int64_t>(5), a);
      return (s) + (w);
    }
  };
}

}  // namespace modules::region_scope::internal
