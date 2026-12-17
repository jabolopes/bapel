#pragma once

#include "conditionals.h"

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
