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

namespace modules::structs::internal {
struct Point {
  int8_t x;
  int16_t y;
};
}  // namespace modules::structs::internal
namespace modules::structs::internal {
struct Single {
  int8_t x;
};
}  // namespace modules::structs::internal
namespace modules::structs::internal {
::modules::structs::internal::Point mkStruct1();
}
namespace modules::structs::internal {
::modules::structs::internal::Point mkStruct2();
}
namespace modules::structs::internal {
::modules::structs::internal::Point mkStruct3();
}
namespace modules::structs::internal {
int8_t getStruct1(::modules::structs::internal::Single r);
}
namespace modules::structs::internal {
int16_t getStruct2(::modules::structs::internal::Point r);
}
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint1();
}
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint2();
}
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint3();
}
namespace modules::structs::internal {
int8_t getPoint1(::modules::structs::internal::Point p);
}
namespace modules::structs::internal {
int16_t getPoint2(::modules::structs::internal::Point p);
}
