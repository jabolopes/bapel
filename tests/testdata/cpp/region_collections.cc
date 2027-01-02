
#include "region_collections.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/format.h"
#include "bapel/region.h"

namespace modules::region_collections::internal {
int64_t testRegionCollections() {
  {
    bapel::ArenaRegion __arena_r("r", &bapel::global_region());
    bapel::Region* r = &__arena_r.region;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec<int64_t>::mk(r);
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(10));
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(20));
      ::modules::bapel_collections::MutSlice<int64_t> ms =
          ::modules::bapel_collections::inherents::Vec<int64_t>::as_mut_slice(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      ::modules::bapel_collections::inherents::MutSlice<int64_t>::set(
          ms, static_cast<int64_t>(0), static_cast<int64_t>(12));
      ::modules::bapel_collections::Slice<int64_t> sl =
          ::modules::bapel_collections::inherents::Vec<int64_t>::as_slice(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      int64_t sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_collections::inherents::Slice<int64_t>::get(
              sl, static_cast<int64_t>(0)),
          ::modules::bapel_collections::inherents::Slice<int64_t>::get(
              sl, static_cast<int64_t>(1)));
      ::modules::bapel_format::StringBuilder sb =
          ::modules::bapel_format::inherents::StringBuilder::mk(r);
      ::modules::bapel_format::inherents::StringBuilder::append(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_format::StringBuilder>::mk(sb),
          "hello ");
      ::modules::bapel_format::inherents::StringBuilder::append(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_format::StringBuilder>::mk(sb),
          "world");
      ::modules::bapel_core::String rs =
          ::modules::bapel_format::inherents::StringBuilder::freeze(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb));
      ::modules::bapel_core::String rs2 =
          ::modules::bapel_core::inherents::String::clone_into(rs, r);
      int64_t slen = ::modules::bapel_core::inherents::String::size(rs2);
      ::modules::bapel_collections::Map<::modules::bapel_core::String, int64_t>
          m = ::modules::bapel_collections::inherents::Map<
              ::modules::bapel_core::String, int64_t>::mk(r);
      ::modules::bapel_collections::inherents::
          Map<::modules::bapel_core::String, int64_t>::insert(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Map<
                      ::modules::bapel_core::String, int64_t>>::mk(m),
              "a", static_cast<int64_t>(7));
      ::modules::bapel_core::String k = "a";
      ::modules::bapel_core::Optional<int64_t> opt =
          ::modules::bapel_collections::inherents::
              Map<::modules::bapel_core::String, int64_t>::get(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::bapel_collections::Map<
                          ::modules::bapel_core::String, int64_t>>::mk(m),
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::bapel_core::String>::mk(k));
      int64_t mv;
      {
        auto& __bpl_v0 = opt;
        if (__bpl_v0.index() == 1) {
          [[maybe_unused]] auto v = std::get<1>(__bpl_v0);
          mv = v;
        } else if (__bpl_v0.index() == 0) {
          mv = static_cast<int64_t>(0);
        }
      };
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(sum, slen), mv);
    }
  };
}

}  // namespace modules::region_collections::internal
