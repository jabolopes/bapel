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

namespace modules::region_global {
struct Node {
  int64_t val;
};
}  // namespace modules::region_global
namespace modules::region_global::internal {
int64_t testGlobalAlloc();
}
namespace modules::region_global::internal {
bool testUnsetAndOom();
}
