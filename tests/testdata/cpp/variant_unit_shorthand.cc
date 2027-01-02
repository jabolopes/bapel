
#include "variant_unit_shorthand.h"

#include "bapel/core.h"

namespace modules::variant_unit_shorthand {
int64_t to_code(::modules::variant_unit_shorthand::Color c) {
  {
    auto& __bpl_v0 = c;
    if (__bpl_v0.index() == 0) {
      return static_cast<int64_t>(1);
    } else if (__bpl_v0.index() == 1) {
      return static_cast<int64_t>(2);
    } else if (__bpl_v0.index() == 2) {
      return static_cast<int64_t>(3);
    } else if (__bpl_v0.index() == 3) {
      [[maybe_unused]] auto __bpl_pat0 = &std::get<3>(__bpl_v0);
      {
        int64_t r = std::get<0>(
            ::modules::bapel_core::inherents::Ptr<
                std::tuple<int64_t, int64_t, int64_t>>::get(__bpl_pat0));
        int64_t g = std::get<1>(
            ::modules::bapel_core::inherents::Ptr<
                std::tuple<int64_t, int64_t, int64_t>>::get(__bpl_pat0));
        int64_t b = std::get<2>(
            ::modules::bapel_core::inherents::Ptr<
                std::tuple<int64_t, int64_t, int64_t>>::get(__bpl_pat0));
        return ::modules::bapel_core::traits::Numeric<int64_t>::add(
            ::modules::bapel_core::traits::Numeric<int64_t>::add(r, g), b);
      };
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::variant_unit_shorthand
namespace modules::variant_unit_shorthand {
int64_t unwrap_or(::modules::bapel_core::Optional<int64_t> opt, int64_t def) {
  {
    auto& __bpl_v1 = opt;
    if (__bpl_v1.index() == 1) {
      [[maybe_unused]] auto x = std::get<1>(__bpl_v1);
      return x;
    } else if (__bpl_v1.index() == 0) {
      return def;
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::variant_unit_shorthand
namespace modules::variant_unit_shorthand::inherents {
::modules::variant_unit_shorthand::Color Color::red() {
  return ::modules::variant_unit_shorthand::Color(std::in_place_index<0>,
                                                  std::monostate());
}

::modules::variant_unit_shorthand::Color Color::green() {
  return ::modules::variant_unit_shorthand::Color(std::in_place_index<1>,
                                                  std::monostate());
}

::modules::variant_unit_shorthand::Color Color::blue() {
  return ::modules::variant_unit_shorthand::Color(std::in_place_index<2>,
                                                  std::monostate());
}

::modules::variant_unit_shorthand::Color Color::rgb(int64_t v0, int64_t v1,
                                                    int64_t v2) {
  return ::modules::variant_unit_shorthand::Color(std::in_place_index<3>,
                                                  std::make_tuple(v0, v1, v2));
}

}  // namespace modules::variant_unit_shorthand::inherents