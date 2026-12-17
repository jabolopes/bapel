
#include "bapel/core.h"
#include "bapel/region.h"
#include "recursive_types_private.h"

::Node mkNode(int64_t v) {
  return {.val = v, .next = ::RegionPtr::unset<::Node>()};
}

int64_t sumList(const ::IntList* l) {
  {
    auto __v_0 = ::RegionPtr::get<::IntList>(l);
    if (__v_0.index() == 0) {
      auto& u = std::get<0>(__v_0);
      return static_cast<int64_t>(0);
    } else if (__v_0.index() == 1) {
      auto& pair = std::get<1>(__v_0);
      return (std::get<0>(pair)) + (sumList(std::get<1>(pair)));
    } else {
      __builtin_unreachable();
    }
  };
}

::Expr mkApp(const ::Expr* f, const ::Expr* a) {
  return ::Expr(std::in_place_index<1>,
                ::anonymous::__anonym_3018189094238766321{.fun = f, .arg = a});
}
