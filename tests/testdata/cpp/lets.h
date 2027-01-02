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

namespace modules::lets::internal {
BAPEL_VARIANT(V, (x, (int64_t)));
}
namespace modules::lets::internal {
template <typename __bpl_T_a>
__bpl_T_a id(__bpl_T_a x);
}
namespace modules::lets::internal {
std::monostate lets();
}
namespace modules::lets::inherents {
struct V {
  V() = delete;
  static ::modules::lets::internal::V x(int64_t val);
};
}  // namespace modules::lets::inherents
namespace modules::lets::internal {
template <typename __bpl_T_a>
__bpl_T_a id(__bpl_T_a x) {
  return x;
}

}  // namespace modules::lets::internal
