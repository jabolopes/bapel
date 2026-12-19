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

namespace modules::for_in {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::for_in
namespace modules::for_in {
struct Range {
  int64_t cur;
  int64_t end;
};
}  // namespace modules::for_in
namespace modules::for_in {
int64_t test_for_in();
}
namespace modules::bapel_core::traits {
template <>
struct Iterator<::modules::for_in::Range, int64_t> {
  static ::modules::bapel_core::Optional<int64_t> next(
      ::modules::bapel_core::Ptr<::modules::for_in::Range> self);
};
}  // namespace modules::bapel_core::traits
namespace modules::bapel_core::traits {
template <>
struct Iterable<::modules::for_in::Range, ::modules::for_in::Range> {
  static ::modules::for_in::Range iter(
      ::modules::bapel_core::Ptr<::modules::for_in::Range> self);
};
}  // namespace modules::bapel_core::traits