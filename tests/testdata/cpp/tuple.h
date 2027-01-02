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

namespace modules::tuple::internal {
struct Point : std::tuple<int8_t, int16_t> {
  Point(const std::tuple<int8_t, int16_t>& arg)
      : std::tuple<int8_t, int16_t>(arg) {}
};
}  // namespace modules::tuple::internal
namespace modules::tuple::internal {
std::tuple<int8_t, int16_t> mkTuple1();
}
namespace modules::tuple::internal {
std::tuple<int8_t, int16_t> mkTuple2();
}
namespace modules::tuple::internal {
std::tuple<int8_t, int16_t> mkTuple3();
}
namespace modules::tuple::internal {
::modules::tuple::internal::Point mkPoint1();
}
namespace modules::tuple::internal {
::modules::tuple::internal::Point mkPoint2();
}
namespace modules::tuple::internal {
::modules::tuple::internal::Point mkPoint3();
}
