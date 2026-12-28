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

namespace modules::variant_struct {
struct Expr_add {
  int64_t lhs;
  int64_t rhs;
};
}  // namespace modules::variant_struct
namespace modules::variant_struct {
BAPEL_VARIANT(Expr, (lit, (int64_t)),
              (add, (::modules::variant_struct::Expr_add)));
}
namespace modules::variant_struct {
::modules::variant_struct::Expr wrap_add(::modules::variant_struct::Expr_add a);
}
namespace modules::variant_struct {
::modules::variant_struct::Expr make_expr();
}
namespace modules::variant_struct {
int64_t eval(::modules::variant_struct::Expr e);
}
namespace modules::variant_struct::inherents {
struct Expr {
  Expr() = delete;
  static ::modules::variant_struct::Expr lit(int64_t val);
  static ::modules::variant_struct::Expr add(
      ::modules::variant_struct::Expr_add val);
};
}  // namespace modules::variant_struct::inherents