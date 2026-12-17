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
  static inline ::modules::pattern_match::Color red() {
    return ::modules::pattern_match::Color(std::in_place_index<0>,
                                           std::monostate());
  }

  static inline ::modules::pattern_match::Color green() {
    return ::modules::pattern_match::Color(std::in_place_index<1>,
                                           std::monostate());
  }

  static inline ::modules::pattern_match::Color blue() {
    return ::modules::pattern_match::Color(std::in_place_index<2>,
                                           std::monostate());
  }
};
}  // namespace modules::pattern_match::inherents
namespace modules::pattern_match::inherents {}
namespace inherents {
using namespace ::modules::pattern_match::inherents;
}
