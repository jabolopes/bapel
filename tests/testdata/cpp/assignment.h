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

namespace modules::assignment {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::assignment
namespace modules::assignment {
struct OuterPtr {
  ::modules::bapel_core::Ptr<::modules::assignment::Point> inner_ptr;
};
}  // namespace modules::assignment
namespace modules::assignment {
struct Outer {
  ::modules::assignment::Point inner;
};
}  // namespace modules::assignment

namespace modules::assignment::inherents {}
namespace inherents {
using namespace ::modules::assignment::inherents;
}
