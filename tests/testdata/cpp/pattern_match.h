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

namespace modules::pattern_match {
BAPEL_VARIANT(Color, (red, (std::monostate)), (green, (std::monostate)),
              (blue, (std::monostate)));
}
namespace modules::pattern_match {
bool is_red(::modules::pattern_match::Color c);
}
namespace modules::pattern_match {
int64_t color_code(::modules::pattern_match::Color c);
}
namespace modules::pattern_match {
int64_t always_zero(::modules::pattern_match::Color c);
}
namespace modules::pattern_match::inherents {
struct Color {
  Color() = delete;
  static ::modules::pattern_match::Color red();
  static ::modules::pattern_match::Color green();
  static ::modules::pattern_match::Color blue();
};
}  // namespace modules::pattern_match::inherents