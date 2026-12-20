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
namespace modules::autoderef::internal {
int64_t readField(::modules::bapel_core::Ptr<::modules::autoderef::Point> p);
}
namespace modules::autoderef::internal {
int64_t readNestedPtr(::modules::bapel_core::Ptr<
                      ::modules::bapel_core::Ptr<::modules::autoderef::Point>>
                          pp);
}
namespace modules::autoderef::internal {
int64_t readTupleElem(::modules::bapel_core::Ptr<std::tuple<int64_t, bool>> t);
}
namespace modules::autoderef::internal {
int64_t readChained(::modules::bapel_core::Ptr<::modules::autoderef::Outer> o);
}
namespace modules::autoderef::inherents {
struct Point {
  Point() = delete;
  static int64_t sum(
      ::modules::bapel_core::Ptr<::modules::autoderef::Point> self);
};
}  // namespace modules::autoderef::inherents