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

namespace modules::autoderef {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::autoderef
namespace modules::autoderef {
struct Outer {
  ::modules::bapel_core::Ptr<::modules::autoderef::Point> inner;
};
}  // namespace modules::autoderef
namespace modules::autoderef::inherents {
struct Point {
  Point() = delete;
  static inline int64_t sum(
      ::modules::bapel_core::Ptr<::modules::autoderef::Point> self) {
    return (::modules::bapel_core::inherents::Ptr<
                ::modules::autoderef::Point>::get(self)
                .x) +
           (::modules::bapel_core::inherents::Ptr<
                ::modules::autoderef::Point>::get(self)
                .y);
  }
};
}  // namespace modules::autoderef::inherents
namespace modules::autoderef::inherents {}
namespace inherents {
using namespace ::modules::autoderef::inherents;
}
