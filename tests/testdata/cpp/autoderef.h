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

struct Point {
  int64_t x;
  int64_t y;
};
struct Outer {
  ::Ptr<::Point> inner;
};
namespace inherents {
struct Point {
  Point() = delete;
  static inline int64_t sum(::Ptr<::Point> self) {
    return (::inherents::Ptr<::Point>::get(self).x) +
           (::inherents::Ptr<::Point>::get(self).y);
  }
};
}  // namespace inherents