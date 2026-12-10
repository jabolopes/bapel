
#include "bapel/core.h"
#include "bapel/region.h"
#include "bapel/stl.h"
#include "region_collections_private.h"

int64_t testRegionCollections() {
  {
    std::pmr::monotonic_buffer_resource __arena_r(bapel::global_region().alloc);
    bapel::Region __reg_r(&__arena_r);
    bapel::Region* r = &__reg_r;
    {
      ::Vec<int64_t> v = ::inherents::Vec::mk<int64_t>(r);
      ::inherents::Vec::push<int64_t>(::inherents::Ptr<::Vec<int64_t>>::mk(v),
                                      static_cast<int64_t>(10));
      ::inherents::Vec::push<int64_t>(::inherents::Ptr<::Vec<int64_t>>::mk(v),
                                      static_cast<int64_t>(20));
      ::MutSlice<int64_t> ms = ::inherents::Vec::as_mut_slice<int64_t>(
          ::inherents::Ptr<::Vec<int64_t>>::mk(v));
      ::inherents::MutSlice::set<int64_t>(ms, static_cast<int64_t>(0),
                                          static_cast<int64_t>(12));
      ::Slice<int64_t> sl = ::inherents::Vec::as_slice<int64_t>(
          ::inherents::Ptr<::Vec<int64_t>>::mk(v));
      int64_t sum =
          (::inherents::Slice::get<int64_t>(sl, static_cast<int64_t>(0))) +
          (::inherents::Slice::get<int64_t>(sl, static_cast<int64_t>(1)));
      ::StringBuilder sb = ::inherents::StringBuilder::mk(r);
      ::inherents::StringBuilder::append(
          ::inherents::Ptr<::StringBuilder>::mk(sb), "hello ");
      ::inherents::StringBuilder::append(
          ::inherents::Ptr<::StringBuilder>::mk(sb), "world");
      ::String rs = ::inherents::StringBuilder::freeze(
          ::inherents::Ptr<::StringBuilder>::mk(sb));
      ::String rs2 =
          ::RegionHandle::copy_string(r, ::inherents::String::view(rs));
      int64_t slen = ::inherents::String::size(rs2);
      ::Map<::stl::string, int64_t> m =
          ::inherents::Map::mk<::stl::string, int64_t>(r);
      ::inherents::Map::insert<::stl::string, int64_t>(
          ::inherents::Ptr<::Map<::stl::string, int64_t>>::mk(m),
          ::stl::inherents::string::from_view("a"), static_cast<int64_t>(7));
      ::stl::string k = ::stl::inherents::string::from_view("a");
      ::Optional<int64_t> opt = ::inherents::Map::get<::stl::string, int64_t>(
          ::inherents::Ptr<::Map<::stl::string, int64_t>>::mk(m),
          ::inherents::Ptr<::stl::string>::mk(k));
      int64_t mv;
      if (::inherents::Optional<int64_t>::has_value(
              ::inherents::Ptr<::Optional<int64_t>>::mk(opt))) {
        mv = ::inherents::Optional<int64_t>::get_value(
            ::inherents::Ptr<::Optional<int64_t>>::mk(opt));
      } else {
        mv = static_cast<int64_t>(0);
      };
      return ((sum) + (slen)) + (mv);
    }
  };
}
