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

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/core_variant.h"
#include "bapel/region.h"

namespace modules::dot_projection {
BAPEL_VARIANT(Color, (red, (std::monostate)),
              (rgb, (std::tuple<int32_t, int32_t, int32_t>)));
}
namespace modules::dot_projection {
template <typename __bpl_T_a>
BAPEL_VARIANT(MyOption, (none, (std::monostate)), (some, (__bpl_T_a)));
}
namespace modules::dot_projection {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::dot_projection
namespace modules::dot_projection {
std::tuple<::modules::dot_projection::Color, ::modules::dot_projection::Color,
           ::modules::dot_projection::MyOption<int64_t>,
           ::modules::dot_projection::MyOption<int64_t>>
test_variants();
}
namespace modules::dot_projection {
int64_t test_associated();
}
namespace modules::dot_projection::inherents {
struct Point {
  Point() = delete;
  static ::modules::dot_projection::Point origin();
  static int64_t sum(
      ::modules::bapel_core::Ptr<::modules::dot_projection::Point> self);
};
}  // namespace modules::dot_projection::inherents
namespace modules::dot_projection::inherents {
struct Color {
  Color() = delete;
  static ::modules::dot_projection::Color red();
  static ::modules::dot_projection::Color rgb(int32_t v0, int32_t v1,
                                              int32_t v2);
};
}  // namespace modules::dot_projection::inherents
namespace modules::dot_projection::inherents {
template <typename __bpl_T_a>
struct MyOption {
  MyOption() = delete;
  static ::modules::dot_projection::MyOption<__bpl_T_a> none();
  static ::modules::dot_projection::MyOption<__bpl_T_a> some(__bpl_T_a val);
};
}  // namespace modules::dot_projection::inherents
namespace modules::dot_projection::inherents {
template <typename __bpl_T_a>
inline ::modules::dot_projection::MyOption<__bpl_T_a>
MyOption<__bpl_T_a>::none() {
  return ::modules::dot_projection::MyOption<__bpl_T_a>(std::in_place_index<0>,
                                                        std::monostate());
}

template <typename __bpl_T_a>
inline ::modules::dot_projection::MyOption<__bpl_T_a> MyOption<__bpl_T_a>::some(
    __bpl_T_a val) {
  return ::modules::dot_projection::MyOption<__bpl_T_a>(std::in_place_index<1>,
                                                        val);
}

}  // namespace modules::dot_projection::inherents