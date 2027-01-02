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
#include "bapel/error.h"

namespace modules::variant_constructors {
template <typename __bpl_T_a>
BAPEL_VARIANT(MyOption, (none, (std::monostate)), (some, (__bpl_T_a)));
}
namespace modules::variant_constructors {
BAPEL_VARIANT(Color, (red, (std::monostate)), (green, (std::monostate)),
              (rgb, (std::tuple<int32_t, int32_t, int32_t>)));
}
namespace modules::variant_constructors {
::modules::variant_constructors::Color make_red();
}
namespace modules::variant_constructors {
::modules::variant_constructors::Color make_rgb(int32_t r, int32_t g,
                                                int32_t b);
}
namespace modules::variant_constructors {
::modules::variant_constructors::MyOption<int64_t> make_none();
}
namespace modules::variant_constructors {
::modules::variant_constructors::MyOption<int64_t> make_some(int64_t x);
}
namespace modules::variant_constructors {
::modules::bapel_error::ErrorCode make_error_code();
}
namespace modules::variant_constructors::inherents {
struct Color {
  Color() = delete;
  static ::modules::variant_constructors::Color red();
  static ::modules::variant_constructors::Color green();
  static ::modules::variant_constructors::Color rgb(int32_t v0, int32_t v1,
                                                    int32_t v2);
};
}  // namespace modules::variant_constructors::inherents
namespace modules::variant_constructors::inherents {
template <typename __bpl_T_a>
struct MyOption {
  MyOption() = delete;
  static ::modules::variant_constructors::MyOption<__bpl_T_a> none();
  static ::modules::variant_constructors::MyOption<__bpl_T_a> some(
      __bpl_T_a val);
};
}  // namespace modules::variant_constructors::inherents
namespace modules::variant_constructors::inherents {
template <typename __bpl_T_a>
inline ::modules::variant_constructors::MyOption<__bpl_T_a>
MyOption<__bpl_T_a>::none() {
  return ::modules::variant_constructors::MyOption<__bpl_T_a>(
      std::in_place_index<0>, std::monostate());
}

template <typename __bpl_T_a>
inline ::modules::variant_constructors::MyOption<__bpl_T_a>
MyOption<__bpl_T_a>::some(__bpl_T_a val) {
  return ::modules::variant_constructors::MyOption<__bpl_T_a>(
      std::in_place_index<1>, val);
}

}  // namespace modules::variant_constructors::inherents