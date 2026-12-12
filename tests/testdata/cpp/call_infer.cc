
#include "bapel/core.h"
#include "bapel/region.h"
#include "bapel/stl.h"
#include "call_infer_private.h"

::Optional<int64_t> test_opt(bool flag) {
  if (flag) {
    return ::inherents::Optional<int64_t>::make_optional(
        static_cast<int64_t>(42));
  } else {
    return ::inherents::Optional<int64_t>::none();
  };
}

::Result<int64_t, int64_t> test_res(bool flag) {
  if (flag) {
    return ::inherents::Result<int64_t, int64_t>::ok(static_cast<int64_t>(1));
    ;
  };
  return ::inherents::Result<int64_t, int64_t>::err(static_cast<int64_t>(2));
}

std::tuple<::Optional<int64_t>, int64_t> test_tuple(bool flag) {
  if (flag) {
    return std::make_tuple(::inherents::Optional<int64_t>::none(),
                           static_cast<int64_t>(0));
    ;
  };
  return std::make_tuple(
      ::inherents::Optional<int64_t>::make_optional(static_cast<int64_t>(7)),
      static_cast<int64_t>(1));
}

int64_t test_collections() {
  {
    std::pmr::monotonic_buffer_resource __arena_r(bapel::global_region().alloc);
    bapel::Region __reg_r(&__arena_r);
    bapel::Region* r = &__reg_r;
    {
      ::Vec<int64_t> v = ::inherents::Vec::mk<int64_t>(r);
      ::inherents::Vec::push<int64_t>(::inherents::Ptr<::Vec<int64_t>>::mk(v),
                                      static_cast<int64_t>(10));
      ::Map<::String, int64_t> m = ::inherents::Map::mk<::String, int64_t>(r);
      ::String k = ::inherents::String::from_view(r, "a");
      ::inherents::Map::insert<::String, int64_t>(
          ::inherents::Ptr<::Map<::String, int64_t>>::mk(m), k,
          static_cast<int64_t>(20));
      ::Set<::String> s = ::inherents::Set::mk<::String>(r);
      ::inherents::Set::insert<::String>(
          ::inherents::Ptr<::Set<::String>>::mk(s), k);
      ::Holder h = {.items = ::inherents::Vec::empty<int64_t>(),
                    .opt = ::inherents::Optional<int64_t>::none()};
      (void)(h);
      return ((::inherents::Vec::size<int64_t>(
                  ::inherents::Ptr<::Vec<int64_t>>::mk(v))) +
              (::inherents::Map::size<::String, int64_t>(
                  ::inherents::Ptr<::Map<::String, int64_t>>::mk(m)))) +
             (::inherents::Set::size<::String>(
                 ::inherents::Ptr<::Set<::String>>::mk(s)));
    }
  };
}
