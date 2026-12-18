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

#include "bapel/core_variant.h"

namespace modules::scoping {
template <typename a>
BAPEL_VARIANT(Opt, (none, (std::monostate)), (some, (a)));
}
namespace modules::scoping {
int64_t nested_block_shadow();
}
namespace modules::scoping {
int64_t sibling_blocks();
}
namespace modules::scoping {
int64_t lambda_shadow();
}
namespace modules::scoping {
int64_t match_arm_shadow(::modules::scoping::Opt<bool> o);
}
namespace modules::scoping::inherents {
template <typename a>
struct Opt {
  Opt() = delete;
  static ::modules::scoping::Opt<a> none();
  static ::modules::scoping::Opt<a> some(a val);
};
}  // namespace modules::scoping::inherents
namespace modules::scoping::inherents {
template <typename a>
inline ::modules::scoping::Opt<a> Opt<a>::none() {
  return ::modules::scoping::Opt<a>(std::in_place_index<0>, std::monostate());
}

template <typename a>
inline ::modules::scoping::Opt<a> Opt<a>::some(a val) {
  return ::modules::scoping::Opt<a>(std::in_place_index<1>, val);
}

}  // namespace modules::scoping::inherents