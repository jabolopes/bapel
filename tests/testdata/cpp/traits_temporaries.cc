
#include "traits_temporaries.h"

#include "bapel/core.h"

namespace modules::traits_temporaries::internal {
::modules::traits_temporaries::internal::S make_s(int64_t val) {
  return {.x = val};
}

}  // namespace modules::traits_temporaries::internal
namespace modules::traits_temporaries::internal {
int64_t run() {
  int64_t a = ::modules::traits_temporaries::internal::printSize<
      ::modules::traits_temporaries::internal::S>(
      ::modules::traits_temporaries::inherents::
          Ptr<::modules::traits_temporaries::internal::S>::mk(
              ::modules::traits_temporaries::internal::make_s(
                  static_cast<int64_t>(10))));
  int64_t b = ::modules::traits_temporaries::traits::
      Size<::modules::traits_temporaries::internal::S>::size(
          ::modules::traits_temporaries::inherents::
              Ptr<::modules::traits_temporaries::internal::S>::mk(
                  ::modules::traits_temporaries::internal::make_s(
                      static_cast<int64_t>(20))));
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b);
}

}  // namespace modules::traits_temporaries::internal
namespace modules::traits_temporaries::traits {
int64_t Size<::modules::traits_temporaries::internal::S>::size(
    ::modules::traits_temporaries::internal::Ptr<
        ::modules::traits_temporaries::internal::S>
        s) {
  return ::modules::traits_temporaries::inherents::Ptr<
             ::modules::traits_temporaries::internal::S>::get(s)
      .x;
}

}  // namespace modules::traits_temporaries::traits