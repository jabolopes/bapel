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

namespace modules::call_infer::internal {
struct Holder {
  ::modules::bapel_collections::Vec<int64_t> items;
  ::modules::bapel_core::Optional<int64_t> opt;
};
}  // namespace modules::call_infer::internal
namespace modules::call_infer {
::modules::bapel_core::Optional<int64_t> test_opt(bool flag);
}
namespace modules::call_infer {
::modules::bapel_core::Result<int64_t, int64_t> test_res(bool flag);
}
namespace modules::call_infer {
std::tuple<::modules::bapel_core::Optional<int64_t>, int64_t> test_tuple(
    bool flag);
}
namespace modules::call_infer {
int64_t test_collections();
}
