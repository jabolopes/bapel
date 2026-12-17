#pragma once

#include "lets.h"

namespace modules::lets::internal {
BAPEL_VARIANT(V, (x, (int64_t)));
}
namespace modules::lets::internal {
template <typename a>
a id(a x);
}
namespace modules::lets::internal {
std::monostate lets();
}
namespace modules::lets::internal {
template <typename a>
a id(a x) {
  return x;
}

}  // namespace modules::lets::internal
namespace modules::lets::inherents {
struct V {
  V() = delete;
  static inline ::modules::lets::internal::V x(int64_t val) {
    return ::modules::lets::internal::V(std::in_place_index<0>, val);
  }
};
}  // namespace modules::lets::inherents