
#include "anonymous_structs.h"

namespace modules::anonymous_structs {
int64_t eval(::modules::anonymous_structs::Expr e) {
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

}  // namespace modules::anonymous_structs
namespace modules::anonymous_structs {
int64_t sum_point(::anonymous::__anonym_11548725740611542807 p) {
  return (p.x) + (p.y);
}

}  // namespace modules::anonymous_structs
namespace modules::anonymous_structs {
::modules::anonymous_structs::Expr make_expr() {
  return ::modules::anonymous_structs::Expr(
      std::in_place_index<1>,
      ::anonymous::__anonym_4591088945429812398{
          .lhs = static_cast<int64_t>(1), .rhs = static_cast<int64_t>(2)});
}

}  // namespace modules::anonymous_structs
namespace modules::anonymous_structs::inherents {
::modules::anonymous_structs::Expr Expr::lit(int64_t val) {
  return ::modules::anonymous_structs::Expr(std::in_place_index<0>, val);
}

}  // namespace modules::anonymous_structs::inherents