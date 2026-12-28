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
#include "bapel/sync.h"

namespace modules::named_struct {
struct Box {
  ::modules::bapel_core::String val;
};
}  // namespace modules::named_struct
namespace modules::named_struct {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::named_struct
namespace modules::named_struct {
::modules::named_struct::Point make_point();
}
namespace modules::named_struct {
int64_t test_vec_and_sync(bapel::Region* reg);
}
