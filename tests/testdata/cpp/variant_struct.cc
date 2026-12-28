
#include "variant_struct.h"

namespace modules::variant_struct {
::modules::variant_struct::Expr wrap_add(
    ::modules::variant_struct::Expr_add a) {
  return ::modules::variant_struct::inherents::Expr::add(a);
}

}  // namespace modules::variant_struct
namespace modules::variant_struct {
::modules::variant_struct::Expr make_expr() {
  return ::modules::variant_struct::wrap_add(
      ::modules::variant_struct::Expr_add{.lhs = static_cast<int64_t>(1),
                                          .rhs = static_cast<int64_t>(2)});
}

}  // namespace modules::variant_struct
namespace modules::variant_struct {
int64_t eval(::modules::variant_struct::Expr e) {
  {
    auto& __bpl_v0 = e;
    if (__bpl_v0.index() == 0) {
      [[maybe_unused]] auto x = std::get<0>(__bpl_v0);
      return x;
    } else if (__bpl_v0.index() == 1) {
      [[maybe_unused]] auto p = std::get<1>(__bpl_v0);
      return (p.lhs) + (p.rhs);
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::variant_struct
namespace modules::variant_struct::inherents {
::modules::variant_struct::Expr Expr::lit(int64_t val) {
  return ::modules::variant_struct::Expr(std::in_place_index<0>, val);
}

::modules::variant_struct::Expr Expr::add(
    ::modules::variant_struct::Expr_add val) {
  return ::modules::variant_struct::Expr(std::in_place_index<1>, val);
}

}  // namespace modules::variant_struct::inherents