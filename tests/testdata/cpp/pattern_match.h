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

BAPEL_VARIANT(Color, (red, (std::monostate)), (green, (std::monostate)),
              (blue, (std::monostate)));
bool is_red(::Color c);
int64_t color_code(::Color c);
int64_t always_zero(::Color c);
namespace inherents {
struct Color {
  Color() = delete;
  static inline ::Color red() {
    return ::Color(std::in_place_index<0>, std::monostate());
  }

  static inline ::Color green() {
    return ::Color(std::in_place_index<1>, std::monostate());
  }

  static inline ::Color blue() {
    return ::Color(std::in_place_index<2>, std::monostate());
  }
};
}  // namespace inherents