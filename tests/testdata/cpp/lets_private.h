#pragma once

#include "lets.h"

BAPEL_VARIANT(V, (x, (int64_t)));
template <typename a>
a id(a x);
std::monostate lets();
template <typename a>
a id(a x) {
  return x;
}

namespace inherents {
struct V {
  V() = delete;
  static inline ::V x(int64_t val) { return ::V(std::in_place_index<0>, val); }
};
}  // namespace inherents