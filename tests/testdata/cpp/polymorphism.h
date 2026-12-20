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

namespace modules::polymorphism::internal {
template <typename a>
a id(a x);
}
namespace modules::polymorphism::internal {
std::monostate callPolymorphic();
}
namespace modules::polymorphism::internal {
std::monostate functionSubtyping();
}
namespace modules::polymorphism::internal {
template <typename a>
a id(a x) {
  return x;
}

}  // namespace modules::polymorphism::internal
