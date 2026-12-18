
#include "bapel/collections.h"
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
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec::mk<int64_t>(r);
      ::modules::bapel_collections::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(10));
      ::modules::bapel_collections::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(20));
      ::modules::bapel_collections::MutSlice<int64_t> ms =
          ::modules::bapel_collections::inherents::Vec::as_mut_slice<int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      ::modules::bapel_collections::inherents::MutSlice::set<int64_t>(
          ms, static_cast<int64_t>(0), static_cast<int64_t>(12));
      ::modules::bapel_collections::Slice<int64_t> sl =
          ::modules::bapel_collections::inherents::Vec::as_slice<int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      int64_t sum =
          (::modules::bapel_collections::inherents::Slice::get<int64_t>(
              sl, static_cast<int64_t>(0))) +
          (::modules::bapel_collections::inherents::Slice::get<int64_t>(
              sl, static_cast<int64_t>(1)));
      ::modules::bapel_core::StringBuilder sb =
          ::modules::bapel_core::inherents::StringBuilder::mk(r);
      ::modules::bapel_core::inherents::StringBuilder::append(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "hello ");
      ::modules::bapel_core::inherents::StringBuilder::append(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "world");
      ::modules::bapel_core::String rs =
          ::modules::bapel_core::inherents::StringBuilder::freeze(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb));
      ::modules::bapel_core::String rs2 = ::RegionHandle::copy_string(r, rs);
      int64_t slen = ::modules::bapel_core::inherents::String::size(rs2);
      ::modules::bapel_collections::Map<::modules::bapel_core::String, int64_t>
          m = ::modules::bapel_collections::inherents::Map::mk<
              ::modules::bapel_core::String, int64_t>(r);
      ::modules::bapel_collections::inherents::Map::insert<
          ::modules::bapel_core::String, int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Map<::modules::bapel_core::String,
                                                int64_t>>::mk(m),
          "a", static_cast<int64_t>(7));
      ::modules::bapel_core::String k = "a";
      ::modules::bapel_core::Optional<int64_t> opt =
          ::modules::bapel_collections::inherents::Map::get<
              ::modules::bapel_core::String, int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Map<
                      ::modules::bapel_core::String, int64_t>>::mk(m),
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::String>::mk(k));
      int64_t mv;
      {
        const auto& __v_0 = opt;
        if (__v_0.index() == 1) {
          [[maybe_unused]] auto v = std::get<1>(__v_0);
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
