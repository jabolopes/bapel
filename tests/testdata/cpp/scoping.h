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

template <typename a>
BAPEL_VARIANT(Opt, (none, (std::monostate)), (some, (a)));
int64_t nested_block_shadow();
int64_t sibling_blocks();
int64_t lambda_shadow();
int64_t match_arm_shadow(::Opt<bool> o);
namespace inherents {
template <typename a>
struct Opt {
  Opt() = delete;
  static inline ::Opt<a> none() {
    return ::Opt<a>(std::in_place_index<0>, std::monostate());
  }

  static inline ::Opt<a> some(a val) {
    return ::Opt<a>(std::in_place_index<1>, val);
  }
};
}  // namespace inherents