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
#include "bapel/sync.h"

namespace modules::bidir_lambda::internal {
struct Box {
  ::modules::bapel_core::String val;
};
}  // namespace modules::bidir_lambda::internal
namespace modules::bidir_lambda::internal {
int64_t apply(std::function<int64_t(int64_t)> f, int64_t x);
}
namespace modules::bidir_lambda {
int64_t test_plain();
}
namespace modules::bidir_lambda {
int64_t test_sync(bapel::Region* reg);
}
