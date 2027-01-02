
#include "call_infer.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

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
    bapel::ArenaRegion __arena_r("r", &bapel::global_region());
    bapel::Region* r = &__arena_r.region;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec<int64_t>::mk(r);
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(10));
      ::modules::bapel_collections::Map<::modules::bapel_core::String, int64_t>
          m = ::modules::bapel_collections::inherents::Map<
              ::modules::bapel_core::String, int64_t>::mk(r);
      ::modules::bapel_core::String k =
          ::modules::bapel_core::inherents::String::clone_into("a", r);
      ::modules::bapel_collections::inherents::
          Map<::modules::bapel_core::String, int64_t>::insert(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Map<
                      ::modules::bapel_core::String, int64_t>>::mk(m),
              k, static_cast<int64_t>(20));
      ::modules::bapel_collections::Set<::modules::bapel_core::String> s =
          ::modules::bapel_collections::inherents::Set<
              ::modules::bapel_core::String>::mk(r);
      ::modules::bapel_collections::inherents::
          Set<::modules::bapel_core::String>::insert(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Set<
                      ::modules::bapel_core::String>>::mk(s),
              k);
      ::modules::call_infer::internal::Holder h = {
          .items =
              ::modules::bapel_collections::inherents::Vec<int64_t>::empty(),
          .opt = ::modules::bapel_core::inherents::Optional<int64_t>::none()};
      (void)(h);
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_collections::inherents::Vec<int64_t>::size(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::bapel_collections::Vec<int64_t>>::mk(v)),
              ::modules::bapel_collections::inherents::
                  Map<::modules::bapel_core::String, int64_t>::size(
                      ::modules::bapel_core::inherents::Ptr<
                          ::modules::bapel_collections::Map<
                              ::modules::bapel_core::String, int64_t>>::mk(m))),
          ::modules::bapel_collections::inherents::
              Set<::modules::bapel_core::String>::size(
                  ::modules::bapel_core::inherents::Ptr<
                      ::modules::bapel_collections::Set<
                          ::modules::bapel_core::String>>::mk(s)));
    }
  };
}

}  // namespace modules::call_infer
