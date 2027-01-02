
#include "recursive_types.h"

#include "bapel/core.h"
#include "bapel/region.h"

namespace modules::recursive_types {
::modules::recursive_types::Node mkNode(int64_t v) {
  return {.val = v,
          .next = ::modules::bapel_region::RegionPtr::unset<
              ::modules::recursive_types::Node>()};
}

}  // namespace modules::recursive_types
namespace modules::recursive_types {
int64_t sumList(const ::modules::recursive_types::IntList* l) {
  {
    ::modules::recursive_types::IntList __bpl_pat0 =
        ::RegionPtr::get<::modules::recursive_types::IntList>(l);
    {
      auto& __bpl_v0 = __bpl_pat0;
      if (__bpl_v0.index() == 0) {
        [[maybe_unused]] auto u = std::get<0>(__bpl_v0);
        return static_cast<int64_t>(0);
      } else if (__bpl_v0.index() == 1) {
        [[maybe_unused]] auto pair = std::get<1>(__bpl_v0);
        return ::modules::bapel_core::traits::Numeric<int64_t>::add(
            std::get<0>(pair),
            ::modules::recursive_types::sumList(std::get<1>(pair)));
      } else {
        __builtin_unreachable();
      }
    };
  };
}

}  // namespace modules::recursive_types
namespace modules::recursive_types {
::modules::recursive_types::Expr mkApp(
    const ::modules::recursive_types::Expr* f,
    const ::modules::recursive_types::Expr* a) {
  return ::modules::recursive_types::Expr(
      std::in_place_index<1>,
      ::modules::recursive_types::Expr_app<::modules::recursive_types::Expr>{
          .fun = f, .arg = a});
}

}  // namespace modules::recursive_types
namespace modules::recursive_types::inherents {
::modules::recursive_types::IntList IntList::nil() {
  return ::modules::recursive_types::IntList(std::in_place_index<0>,
                                             std::monostate());
}

::modules::recursive_types::IntList IntList::cons(
    int64_t v0, const ::modules::recursive_types::IntList* v1) {
  return ::modules::recursive_types::IntList(std::in_place_index<1>,
                                             std::make_tuple(v0, v1));
}

}  // namespace modules::recursive_types::inherents
namespace modules::recursive_types::inherents {
::modules::recursive_types::Expr Expr::lit(int64_t val) {
  return ::modules::recursive_types::Expr(std::in_place_index<0>, val);
}

::modules::recursive_types::Expr Expr::app(
    ::modules::recursive_types::Expr_app<::modules::recursive_types::Expr>
        val) {
  return ::modules::recursive_types::Expr(std::in_place_index<1>, val);
}

}  // namespace modules::recursive_types::inherents