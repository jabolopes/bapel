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
#include "tests/testdata/in/vector.h"

namespace modules::parameterized_traits::internal {
using ::Ptr;
}
namespace modules::parameterized_traits::internal {
using ::Vector;
}
namespace modules::parameterized_traits::traits {
template <typename Self, typename __bpl_T_elem>
struct Indexable;
}
namespace modules::parameterized_traits::internal {
int8_t run(::modules::parameterized_traits::internal::Ptr<
           ::modules::parameterized_traits::internal::Vector<int8_t>>
               v);
}
namespace modules::parameterized_traits::traits {
template <typename __bpl_T_a>
struct Indexable<::modules::parameterized_traits::internal::Vector<__bpl_T_a>,
                 __bpl_T_a> {
  static __bpl_T_a get(
      ::modules::parameterized_traits::internal::Ptr<
          ::modules::parameterized_traits::internal::Vector<__bpl_T_a>>
          v,
      int64_t index);
};
}  // namespace modules::parameterized_traits::traits
namespace modules::parameterized_traits::traits {
template <typename __bpl_T_a>
inline __bpl_T_a Indexable<
    ::modules::parameterized_traits::internal::Vector<__bpl_T_a>, __bpl_T_a>::
    get(::modules::parameterized_traits::internal::Ptr<
            ::modules::parameterized_traits::internal::Vector<__bpl_T_a>>
            v,
        int64_t index) {
  return ::modules::parameterized_traits::vector_get<__bpl_T_a>(v, index);
}

}  // namespace modules::parameterized_traits::traits