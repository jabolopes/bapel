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

namespace modules::region_scope {
struct Node {
  int64_t val;
};
}  // namespace modules::region_scope
namespace modules::region_scope::internal {
int64_t readNode(const ::modules::region_scope::Node* p);
}
namespace modules::region_scope::internal {
int64_t sumTwo(const ::modules::region_scope::Node* a,
               const ::modules::region_scope::Node* b);
}
namespace modules::region_scope::internal {
::modules::region_scope::Node* makeNode(bapel::Region* reg, int64_t v);
}
namespace modules::region_scope::internal {
int64_t readWithOffset(int64_t offset, const ::modules::region_scope::Node* p);
}
namespace modules::region_scope::internal {
int64_t testRegionScope();
}
