
#include "variants_private.h"

::One mkOne() {
  ::One v = ::One(std::in_place_index<0>, static_cast<int64_t>(1));
  int64_t v1 = std::get<0>(v);
  int64_t v2 = std::get<0>(v);
  int64_t v3;
  {
    const auto& __v_0 = v;
    if (__v_0.index() == 0) {
      auto l = std::get<0>(__v_0);
      v3 = l;
    }
  };
  {
    const auto& __v_1 = v;
    if (__v_1.index() == 0) {
      auto l = std::get<0>(__v_1);
      (void)l;
    }
  };
  v = ::One(std::in_place_index<0>, static_cast<int64_t>(2));
  ::One r = v;
  return r;
}
