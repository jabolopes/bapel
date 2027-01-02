#pragma once

#include <array>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <optional>
#include <string>
#include <tuple>
#include <variant>
#include <vector>

#include "bapel/core.h"
#include "bapel/core_variant.h"
#include "tests/testdata/in/ptr.h"

namespace modules::traits_temporaries::internal {
using ::Ptr;
}
namespace modules::traits_temporaries::internal {
struct S {
  int64_t x;
};
}  // namespace modules::traits_temporaries::internal
namespace modules::traits_temporaries::traits {
template <typename Self>
struct Size;
}
namespace modules::traits_temporaries::internal {
::modules::traits_temporaries::internal::S make_s(int64_t val);
}
namespace modules::traits_temporaries::internal {
template <
    typename __bpl_T_t,
    typename = std::enable_if_t<
        (sizeof(::modules::traits_temporaries::traits::Size<__bpl_T_t>) > 0)>>
int64_t printSize(::modules::traits_temporaries::internal::Ptr<__bpl_T_t> x);
}
namespace modules::traits_temporaries::internal {
int64_t run();
}
namespace modules::traits_temporaries::traits {
template <>
struct Size<::modules::traits_temporaries::internal::S> {
  static int64_t size(::modules::traits_temporaries::internal::Ptr<
                      ::modules::traits_temporaries::internal::S>
                          s);
};
}  // namespace modules::traits_temporaries::traits
namespace modules::traits_temporaries::internal {
template <typename __bpl_T_t, typename>
int64_t printSize(::modules::traits_temporaries::internal::Ptr<__bpl_T_t> x) {
  return ::modules::traits_temporaries::traits::Size<__bpl_T_t>::size(x);
}

}  // namespace modules::traits_temporaries::internal
