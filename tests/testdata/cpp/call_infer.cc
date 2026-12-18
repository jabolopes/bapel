
#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"
#include "call_infer_private.h"

namespace modules::call_infer {
::modules::bapel_core::Optional<int64_t> test_opt(bool flag) {
  if (flag) {
    return ::modules::bapel_core::inherents::Optional<int64_t>::some(
        static_cast<int64_t>(42));
  } else {
    return ::modules::bapel_core::inherents::Optional<int64_t>::none();
  };
}

}  // namespace modules::call_infer
namespace modules::call_infer {
::modules::bapel_core::Result<int64_t, int64_t> test_res(bool flag) {
  if (flag) {
    return ::modules::bapel_core::inherents::Result<int64_t, int64_t>::ok(
        static_cast<int64_t>(1));
    ;
  };
  return ::modules::bapel_core::inherents::Result<int64_t, int64_t>::err(
      static_cast<int64_t>(2));
}

}  // namespace modules::call_infer
namespace modules::call_infer {
std::tuple<::modules::bapel_core::Optional<int64_t>, int64_t> test_tuple(
    bool flag) {
  if (flag) {
    return std::make_tuple(
        ::modules::bapel_core::inherents::Optional<int64_t>::none(),
        static_cast<int64_t>(0));
    ;
  };
  return std::make_tuple(
      ::modules::bapel_core::inherents::Optional<int64_t>::some(
          static_cast<int64_t>(7)),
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
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec::mk<int64_t>(r);
      ::modules::bapel_collections::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(10));
      ::modules::bapel_collections::Map<::modules::bapel_core::String, int64_t>
          m = ::modules::bapel_collections::inherents::Map::mk<
              ::modules::bapel_core::String, int64_t>(r);
      ::modules::bapel_core::String k =
          ::modules::bapel_core::inherents::String::from_view(r, "a");
      ::modules::bapel_collections::inherents::Map::insert<
          ::modules::bapel_core::String, int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Map<::modules::bapel_core::String,
                                                int64_t>>::mk(m),
          k, static_cast<int64_t>(20));
      ::modules::bapel_collections::Set<::modules::bapel_core::String> s =
          ::modules::bapel_collections::inherents::Set::mk<
              ::modules::bapel_core::String>(r);
      ::modules::bapel_collections::inherents::Set::insert<
          ::modules::bapel_core::String>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Set<
                  ::modules::bapel_core::String>>::mk(s),
          k);
      ::modules::call_infer::internal::Holder h = {
          .items =
              ::modules::bapel_collections::inherents::Vec::empty<int64_t>(),
          .opt = ::modules::bapel_core::inherents::Optional<int64_t>::none()};
      (void)(h);
      return ((::modules::bapel_collections::inherents::Vec::size<int64_t>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::bapel_collections::Vec<int64_t>>::mk(v))) +
              (::modules::bapel_collections::inherents::Map::size<
                  ::modules::bapel_core::String, int64_t>(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::bapel_collections::Map<
                          ::modules::bapel_core::String, int64_t>>::mk(m)))) +
             (::modules::bapel_collections::inherents::Set::size<
                 ::modules::bapel_core::String>(
                 ::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Set<
                         ::modules::bapel_core::String>>::mk(s)));
    }
  };
}

}  // namespace modules::call_infer
