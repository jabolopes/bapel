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

namespace modules::variant_struct {
struct Tree;
}
namespace modules::variant_struct {
template <typename __bpl_T_$self>
struct Tree_branch {
  const __bpl_T_$self* left;
  const __bpl_T_$self* right;
};
}  // namespace modules::variant_struct
namespace modules::variant_struct {
BAPEL_VARIANT(Tree, (leaf, (int64_t)),
              (branch, (::modules::variant_struct::Tree_branch<
                           ::modules::variant_struct::Tree>)));
}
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
namespace modules::variant_struct {
::modules::variant_struct::Tree make_branch(bapel::Region* reg,
                                            ::modules::variant_struct::Tree l,
                                            ::modules::variant_struct::Tree r);
}
namespace modules::variant_struct::inherents {
struct Expr {
  Expr() = delete;
  static ::modules::variant_struct::Expr lit(int64_t val);
  static ::modules::variant_struct::Expr add(
      ::modules::variant_struct::Expr_add val);
};
}  // namespace modules::variant_struct::inherents
namespace modules::variant_struct::inherents {
struct Tree {
  Tree() = delete;
  static ::modules::variant_struct::Tree leaf(int64_t val);
  static ::modules::variant_struct::Tree branch(
      ::modules::variant_struct::Tree_branch<::modules::variant_struct::Tree>
          val);
};
}  // namespace modules::variant_struct::inherents