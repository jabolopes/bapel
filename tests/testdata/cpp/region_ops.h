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
namespace modules::region_ops::internal {
int64_t readNode(const ::modules::region_ops::Node* p);
}
namespace modules::region_ops::internal {
int64_t testRegionAllocAndDefer();
}
