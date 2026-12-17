
#include "bapel/core.h"
#include "bapel/region.h"
#include "call_infer_private.h"

namespace modules::call_infer {
::modules::bapel_core::Optional<int64_t> test_opt(bool flag) {
  if (flag) {
    return ::inherents::Optional<int64_t>::some(static_cast<int64_t>(42));
  } else {
    return ::inherents::Optional<int64_t>::none();
  };
}

}  // namespace modules::call_infer
namespace modules::call_infer {
::modules::bapel_core::Result<int64_t, int64_t> test_res(bool flag) {
  if (flag) {
    return ::inherents::Result<int64_t, int64_t>::ok(static_cast<int64_t>(1));
    ;
  };
  return ::inherents::Result<int64_t, int64_t>::err(static_cast<int64_t>(2));
}

}  // namespace modules::call_infer
namespace modules::call_infer {
std::tuple<::modules::bapel_core::Optional<int64_t>, int64_t> test_tuple(
    bool flag) {
  if (flag) {
    return std::make_tuple(::inherents::Optional<int64_t>::none(),
                           static_cast<int64_t>(0));
    ;
  };
  return std::make_tuple(
      ::inherents::Optional<int64_t>::some(static_cast<int64_t>(7)),
      static_cast<int64_t>(1));
}

}  // namespace modules::call_infer
namespace modules::call_infer {
int64_t test_collections() {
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
      ::modules::bapel_region::Map<::String, int64_t> m =
          ::inherents::Map::mk<::String, int64_t>(r);
      ::String k = ::inherents::String::from_view(r, "a");
      ::inherents::Map::insert<::String, int64_t>(
          ::inherents::Ptr<::modules::bapel_region::Map<::String, int64_t>>::mk(
              m),
          k, static_cast<int64_t>(20));
      ::modules::bapel_region::Set<::String> s =
          ::inherents::Set::mk<::String>(r);
      ::inherents::Set::insert<::String>(
          ::inherents::Ptr<::modules::bapel_region::Set<::String>>::mk(s), k);
      ::modules::call_infer::internal::Holder h = {
          .items = ::inherents::Vec::empty<int64_t>(),
          .opt = ::inherents::Optional<int64_t>::none()};
      (void)(h);
      return ((::inherents::Vec::size<int64_t>(
                  ::inherents::Ptr<::modules::bapel_region::Vec<int64_t>>::mk(
                      v))) +
              (::inherents::Map::size<::String, int64_t>(
                  ::inherents::Ptr<::modules::bapel_region::Map<
                      ::String, int64_t>>::mk(m)))) +
             (::inherents::Set::size<::String>(
                 ::inherents::Ptr<::modules::bapel_region::Set<::String>>::mk(
                     s)));
    }
  };
}

}  // namespace modules::call_infer
