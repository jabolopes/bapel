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

namespace modules::variant_unit_shorthand {
BAPEL_VARIANT(Color, (red, (std::monostate)), (green, (std::monostate)),
              (blue, (std::monostate)),
              (rgb, (std::tuple<int64_t, int64_t, int64_t>)));
}
namespace modules::variant_unit_shorthand {
int64_t to_code(::modules::variant_unit_shorthand::Color c);
}
namespace modules::variant_unit_shorthand {
int64_t unwrap_or(::modules::bapel_core::Optional<int64_t> opt, int64_t def);
}
namespace modules::variant_unit_shorthand::inherents {
struct Color {
  Color() = delete;
  static ::modules::variant_unit_shorthand::Color red();
  static ::modules::variant_unit_shorthand::Color green();
  static ::modules::variant_unit_shorthand::Color blue();
  static ::modules::variant_unit_shorthand::Color rgb(int64_t v0, int64_t v1,
                                                      int64_t v2);
};
}  // namespace modules::variant_unit_shorthand::inherents