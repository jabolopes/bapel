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

namespace modules::tuple_destructure {
BAPEL_VARIANT(Pair, (none, (std::monostate)),
              (pair, (std::tuple<int64_t, int64_t>)));
}
namespace modules::tuple_destructure {
int64_t let_destructure();
}
namespace modules::tuple_destructure {
int64_t match_destructure(::modules::tuple_destructure::Pair p);
}
namespace modules::tuple_destructure {
int64_t for_destructure(::modules::bapel_core::Ptr<
                        ::modules::bapel_collections::Map<int64_t, int64_t>>
                            m);
}
namespace modules::tuple_destructure::inherents {
struct Pair {
  Pair() = delete;
  static ::modules::tuple_destructure::Pair none();
  static ::modules::tuple_destructure::Pair pair(int64_t v0, int64_t v1);
};
}  // namespace modules::tuple_destructure::inherents