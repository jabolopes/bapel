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

namespace modules::conditionals::internal {
std::monostate conditionals();
}
namespace modules::conditionals::internal {
bool ifLastTerm();
}
namespace modules::conditionals::internal {
bool ftrue();
}
namespace modules::conditionals::internal {
template <typename __bpl_T_a>
__bpl_T_a id(__bpl_T_a x);
}
namespace modules::conditionals::internal {
template <typename __bpl_T_a, typename __bpl_T_b>
__bpl_T_a fconst(__bpl_T_a x, __bpl_T_b y);
}
namespace modules::conditionals::internal {
bool conditionalsPolymorphic();
}
namespace modules::conditionals::internal {
template <typename __bpl_T_a>
__bpl_T_a id(__bpl_T_a x) {
  return x;
}

}  // namespace modules::conditionals::internal
namespace modules::conditionals::internal {
template <typename __bpl_T_a, typename __bpl_T_b>
__bpl_T_a fconst(__bpl_T_a x, __bpl_T_b y) {
  return x;
}

}  // namespace modules::conditionals::internal
