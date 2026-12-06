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

template <typename a>
BAPEL_VARIANT(MyOption, (none, (std::monostate)), (some, (a)));
BAPEL_VARIANT(Color, (red, (std::monostate)), (green, (std::monostate)),
              (rgb, (std::tuple<int32_t, int32_t, int32_t>)));
::Color make_red();
::Color make_rgb(int32_t r, int32_t g, int32_t b);
::MyOption<int64_t> make_none();
::MyOption<int64_t> make_some(int64_t x);
::ErrorCode make_error_code();
namespace inherents {
struct Color {
  Color() = delete;
  static inline ::Color red() {
    return ::Color(std::in_place_index<0>, std::monostate());
  }

  static inline ::Color green() {
    return ::Color(std::in_place_index<1>, std::monostate());
  }

  static inline ::Color rgb(int32_t v0, int32_t v1, int32_t v2) {
    return ::Color(std::in_place_index<2>, std::make_tuple(v0, v1, v2));
  }
};
}  // namespace inherents
namespace inherents {
template <typename a>
struct MyOption {
  MyOption() = delete;
  static inline ::MyOption<a> none() {
    return ::MyOption<a>(std::in_place_index<0>, std::monostate());
  }

  static inline ::MyOption<a> some(a val) {
    return ::MyOption<a>(std::in_place_index<1>, val);
  }
};
}  // namespace inherents