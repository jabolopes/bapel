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
int64_t test_for_in();
}
