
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
      ::RVec<int64_t> v = ::inherents::RVec::mk<int64_t>(r);
      ::inherents::RVec::push<int64_t>(::inherents::Ptr<::RVec<int64_t>>::mk(v),
                                       static_cast<int64_t>(10));
      ::inherents::RVec::push<int64_t>(::inherents::Ptr<::RVec<int64_t>>::mk(v),
                                       static_cast<int64_t>(20));
      ::MutSlice<int64_t> ms = ::inherents::RVec::as_mut_slice<int64_t>(
          ::inherents::Ptr<::RVec<int64_t>>::mk(v));
      ::inherents::MutSlice::set<int64_t>(ms, static_cast<int64_t>(0),
                                          static_cast<int64_t>(12));
      ::Slice<int64_t> sl = ::inherents::RVec::as_slice<int64_t>(
          ::inherents::Ptr<::RVec<int64_t>>::mk(v));
      int64_t sum =
          (::inherents::Slice::get<int64_t>(sl, static_cast<int64_t>(0))) +
          (::inherents::Slice::get<int64_t>(sl, static_cast<int64_t>(1)));
      ::StringBuilder sb = ::inherents::StringBuilder::mk(r);
      ::inherents::StringBuilder::append(
          ::inherents::Ptr<::StringBuilder>::mk(sb), "hello ");
      ::inherents::StringBuilder::append(
          ::inherents::Ptr<::StringBuilder>::mk(sb), "world");
      ::RegionString rs = ::inherents::StringBuilder::freeze(
          ::inherents::Ptr<::StringBuilder>::mk(sb));
      ::RegionString rs2 =
          ::RegionHandle::copy_string(r, ::inherents::RegionString::view(rs));
      int64_t slen = ::inherents::RegionString::size(rs2);
      ::RMap<::String, int64_t> m = ::inherents::RMap::mk<::String, int64_t>(r);
      ::inherents::RMap::insert<::String, int64_t>(
          ::inherents::Ptr<::RMap<::String, int64_t>>::mk(m),
          ::inherents::String::from_view("a"), static_cast<int64_t>(7));
      ::String k = ::inherents::String::from_view("a");
      ::Optional<int64_t> opt = ::inherents::RMap::get<::String, int64_t>(
          ::inherents::Ptr<::RMap<::String, int64_t>>::mk(m),
          ::inherents::Ptr<::String>::mk(k));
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
