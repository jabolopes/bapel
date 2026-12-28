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

namespace modules::is_expr {
struct Val_node {
  int64_t x;
  int64_t y;
};
}  // namespace modules::is_expr
namespace modules::is_expr {
BAPEL_VARIANT(Val, (none, (std::monostate)), (num, (int64_t)),
              (pair, (std::tuple<int64_t, int64_t>)),
              (node, (::modules::is_expr::Val_node)));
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
  static ::modules::is_expr::Val node(::modules::is_expr::Val_node val);
};
}  // namespace modules::is_expr::inherents