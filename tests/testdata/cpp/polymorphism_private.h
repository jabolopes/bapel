#pragma once

#include "polymorphism.h"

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
