
#include "bapel/core.h"
#include "bapel/region.h"
#include "region_collections_private.h"

namespace modules::region_collections::internal {
int64_t testRegionCollections() {
  {
    std::pmr::monotonic_buffer_resource __arena_r(bapel::global_region().alloc);
    bapel::Region __reg_r(&__arena_r);
    bapel::Region* r = &__reg_r;
    {
      ::modules::bapel_region::Vec<int64_t> v =
          ::inherents::Vec::mk<int64_t>(r);
      ::inherents::Vec::push<int64_t>(
          ::inherents::Ptr<::modules::bapel_region::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(10));
      ::inherents::Vec::push<int64_t>(
          ::inherents::Ptr<::modules::bapel_region::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(20));
      ::modules::bapel_region::MutSlice<int64_t> ms =
          ::inherents::Vec::as_mut_slice<int64_t>(
              ::inherents::Ptr<::modules::bapel_region::Vec<int64_t>>::mk(v));
      ::inherents::MutSlice::set<int64_t>(ms, static_cast<int64_t>(0),
                                          static_cast<int64_t>(12));
      ::modules::bapel_region::Slice<int64_t> sl =
          ::inherents::Vec::as_slice<int64_t>(
              ::inherents::Ptr<::modules::bapel_region::Vec<int64_t>>::mk(v));
      int64_t sum =
          (::inherents::Slice::get<int64_t>(sl, static_cast<int64_t>(0))) +
          (::inherents::Slice::get<int64_t>(sl, static_cast<int64_t>(1)));
      ::modules::bapel_region::StringBuilder sb =
          ::inherents::StringBuilder::mk(r);
      ::inherents::StringBuilder::append(
          ::inherents::Ptr<::modules::bapel_region::StringBuilder>::mk(sb),
          "hello ");
      ::inherents::StringBuilder::append(
          ::inherents::Ptr<::modules::bapel_region::StringBuilder>::mk(sb),
          "world");
      ::String rs = ::inherents::StringBuilder::freeze(
          ::inherents::Ptr<::modules::bapel_region::StringBuilder>::mk(sb));
      ::String rs2 = ::RegionHandle::copy_string(r, rs);
      int64_t slen = ::inherents::String::size(rs2);
      ::modules::bapel_region::Map<::String, int64_t> m =
          ::inherents::Map::mk<::String, int64_t>(r);
      ::inherents::Map::insert<::String, int64_t>(
          ::inherents::Ptr<::modules::bapel_region::Map<::String, int64_t>>::mk(
              m),
          "a", static_cast<int64_t>(7));
      ::String k = "a";
      ::modules::bapel_core::Optional<int64_t> opt =
          ::inherents::Map::get<::String, int64_t>(
              ::inherents::Ptr<
                  ::modules::bapel_region::Map<::String, int64_t>>::mk(m),
              ::inherents::Ptr<::String>::mk(k));
      int64_t mv;
      {
        const auto& __v_0 = opt;
        if (__v_0.index() == 1) {
          auto v = std::get<1>(__v_0);
          mv = v;
        } else if (__v_0.index() == 0) {
          mv = static_cast<int64_t>(0);
        }
      };
      return ((sum) + (slen)) + (mv);
    }
  };
}

}  // namespace modules::region_collections::internal
