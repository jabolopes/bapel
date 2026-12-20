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
template <typename a>
a id(a x);
}
namespace modules::conditionals::internal {
template <typename a, typename b>
a fconst(a x, b y);
}
namespace modules::conditionals::internal {
bool conditionalsPolymorphic();
}
namespace modules::conditionals::internal {
template <typename a>
a id(a x) {
  return x;
}

}  // namespace modules::conditionals::internal
namespace modules::conditionals::internal {
template <typename a, typename b>
a fconst(a x, b y) {
  return x;
}

}  // namespace modules::conditionals::internal
