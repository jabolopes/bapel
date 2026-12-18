
#include "pattern_match_private.h"

namespace modules::pattern_match {
bool is_red(::modules::pattern_match::Color c) {
  {
    const auto& __v_0 = c;
    if (__v_0.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__v_0);
      return true;
    } else {
      return false;
    }
  };
}

}  // namespace modules::pattern_match
namespace modules::pattern_match {
int64_t color_code(::modules::pattern_match::Color c) {
  {
    const auto& __v_1 = c;
    if (__v_1.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__v_1);
      return static_cast<int64_t>(1);
    } else if (__v_1.index() == 1) {
      [[maybe_unused]] auto u = std::get<1>(__v_1);
      return static_cast<int64_t>(2);
    } else if (__v_1.index() == 2) {
      [[maybe_unused]] auto u = std::get<2>(__v_1);
      return static_cast<int64_t>(3);
    } else {
      return static_cast<int64_t>(0);
    }
  };
}

}  // namespace modules::pattern_match
namespace modules::pattern_match {
int64_t always_zero(::modules::pattern_match::Color c) {
  {
    const auto& __v_2 = c;
    {
      return static_cast<int64_t>(0);
    }
  };
}

}  // namespace modules::pattern_match
namespace modules::pattern_match::inherents {
::modules::pattern_match::Color Color::red() {
  return ::modules::pattern_match::Color(std::in_place_index<0>,
                                         std::monostate());
}

::modules::pattern_match::Color Color::green() {
  return ::modules::pattern_match::Color(std::in_place_index<1>,
                                         std::monostate());
}

::modules::pattern_match::Color Color::blue() {
  return ::modules::pattern_match::Color(std::in_place_index<2>,
                                         std::monostate());
}

}  // namespace modules::pattern_match::inherents