
#include "bapel/core.h"
#include "bapel/region.h"
#include "recursive_types_private.h"

::Node mkNode(int64_t v) {
  return {.val = v, .next = ::RegionPtr::unset<::Node>()};
}

int64_t sumList(const ::IntList* l) {
  {
    auto __v_0 = ::RegionPtr::get<::IntList>(l);
    switch (__v_0.index()) {
      case 0: {
        auto& u = std::get<0>(__v_0);
        return static_cast<int64_t>(0);
      }
      case 1: {
        auto& pair = std::get<1>(__v_0);
        return (std::get<0>(pair)) + (sumList(std::get<1>(pair)));
      }
      default:
        __builtin_unreachable();
    }
  };
}

::Expr mkApp(const ::Expr* f, const ::Expr* a) {
  return ::Expr(std::in_place_index<1>,
                __anonym_13646094790499329021{.fun = f, .arg = a});
}
