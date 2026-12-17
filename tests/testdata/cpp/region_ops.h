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
#include "bapel/region.h"

namespace modules::region_ops {
struct Node {
  int64_t val;
};
}  // namespace modules::region_ops

namespace modules::region_ops::inherents {}
namespace inherents {
using namespace ::modules::region_ops::inherents;
}
