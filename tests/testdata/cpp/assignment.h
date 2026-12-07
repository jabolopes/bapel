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

struct Point {
  int64_t x;
  int64_t y;
};
struct OuterPtr {
  ::Ptr<::Point> inner_ptr;
};
struct Outer {
  ::Point inner;
};
