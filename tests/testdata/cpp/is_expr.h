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

#ifndef BAPEL_ANONYMOUS_11548725740611542807
#define BAPEL_ANONYMOUS_11548725740611542807
namespace anonymous {
struct __anonym_11548725740611542807 {
  int64_t x;
  int64_t y;
};
}  // namespace anonymous
#endif
namespace modules::is_expr {
BAPEL_VARIANT(Val, (none, (std::monostate)), (num, (int64_t)),
              (pair, (std::tuple<int64_t, int64_t>)),
              (node, (::anonymous::__anonym_11548725740611542807)));
}
namespace modules::is_expr {
bool check_bool(::modules::is_expr::Val v);
}
namespace modules::is_expr {
int64_t if_is_basic(::modules::bapel_core::Optional<int64_t> a,
                    ::modules::bapel_core::Optional<int64_t> b);
}
namespace modules::is_expr {
int64_t if_is_by_ref(::modules::bapel_core::Ptr<::modules::is_expr::Val> v);
}
namespace modules::is_expr::internal {
::modules::bapel_core::Optional<int64_t> next_val(
    ::modules::bapel_core::Ptr<int64_t> cur);
}
namespace modules::is_expr {
int64_t for_is_loop(int64_t n);
}
namespace modules::is_expr::inherents {
struct Val {
  Val() = delete;
  static ::modules::is_expr::Val none();
  static ::modules::is_expr::Val num(int64_t val);
  static ::modules::is_expr::Val pair(int64_t v0, int64_t v1);
};
}  // namespace modules::is_expr::inherents