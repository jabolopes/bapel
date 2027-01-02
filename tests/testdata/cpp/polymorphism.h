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
#include "bapel/format.h"
#include "bapel/region.h"

namespace modules::polymorphism::internal {
template <typename __bpl_T_a>
__bpl_T_a id(__bpl_T_a x);
}
namespace modules::polymorphism::internal {
std::monostate callPolymorphic();
}
namespace modules::polymorphism::internal {
std::monostate functionSubtyping();
}
namespace modules::polymorphism::internal {
template <typename __bpl_T_a>
__bpl_T_a id(__bpl_T_a x) {
  return x;
}

}  // namespace modules::polymorphism::internal
