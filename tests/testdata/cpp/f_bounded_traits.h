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

namespace modules::f_bounded_traits::traits {
template <typename Self, typename __bpl_T_rhs>
struct Same;
}
namespace modules::f_bounded_traits::internal {
template <typename __bpl_T_a, typename = std::enable_if_t<
                                  (sizeof(::modules::f_bounded_traits::traits::
                                              Same<__bpl_T_a, __bpl_T_a>) > 0)>>
bool check_same(__bpl_T_a x, __bpl_T_a y);
}
namespace modules::f_bounded_traits::internal {
bool run(int64_t a, int64_t b);
}
namespace modules::f_bounded_traits::traits {
template <>
struct Same<int64_t, int64_t> {
  static bool same(int64_t self, int64_t other);
};
}  // namespace modules::f_bounded_traits::traits
namespace modules::f_bounded_traits::internal {
template <typename __bpl_T_a, typename>
bool check_same(__bpl_T_a x, __bpl_T_a y) {
  return ::modules::f_bounded_traits::traits::Same<__bpl_T_a, __bpl_T_a>::same(
      x, y);
}

}  // namespace modules::f_bounded_traits::internal
