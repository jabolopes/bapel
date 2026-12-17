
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
          ::modules::bapel_region::inherents::Vec::mk<int64_t>(r);
      ::modules::bapel_region::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_region::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(10));
      ::modules::bapel_region::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_region::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(20));
      ::modules::bapel_region::MutSlice<int64_t> ms =
          ::modules::bapel_region::inherents::Vec::as_mut_slice<int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_region::Vec<int64_t>>::mk(v));
      ::modules::bapel_region::inherents::MutSlice::set<int64_t>(
          ms, static_cast<int64_t>(0), static_cast<int64_t>(12));
      ::modules::bapel_region::Slice<int64_t> sl =
          ::modules::bapel_region::inherents::Vec::as_slice<int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_region::Vec<int64_t>>::mk(v));
      int64_t sum = (::modules::bapel_region::inherents::Slice::get<int64_t>(
                        sl, static_cast<int64_t>(0))) +
                    (::modules::bapel_region::inherents::Slice::get<int64_t>(
                        sl, static_cast<int64_t>(1)));
      ::modules::bapel_region::StringBuilder sb =
          ::modules::bapel_region::inherents::StringBuilder::mk(r);
      ::modules::bapel_region::inherents::StringBuilder::append(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_region::StringBuilder>::mk(sb),
          "hello ");
      ::modules::bapel_region::inherents::StringBuilder::append(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_region::StringBuilder>::mk(sb),
          "world");
      ::String rs = ::modules::bapel_region::inherents::StringBuilder::freeze(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_region::StringBuilder>::mk(sb));
      ::String rs2 = ::RegionHandle::copy_string(r, rs);
      int64_t slen = ::modules::bapel_core::inherents::String::size(rs2);
      ::modules::bapel_region::Map<::String, int64_t> m =
          ::modules::bapel_region::inherents::Map::mk<::String, int64_t>(r);
      ::modules::bapel_region::inherents::Map::insert<::String, int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_region::Map<::String, int64_t>>::mk(m),
          "a", static_cast<int64_t>(7));
      ::String k = "a";
      ::modules::bapel_core::Optional<int64_t> opt =
          ::modules::bapel_region::inherents::Map::get<::String, int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_region::Map<::String, int64_t>>::mk(m),
              ::modules::bapel_core::inherents::Ptr<::String>::mk(k));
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
