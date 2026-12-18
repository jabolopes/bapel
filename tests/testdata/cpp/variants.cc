
#include "variants_private.h"

namespace modules::variants {
::modules::variants::One mkOne() {
  ::modules::variants::One v =
      ::modules::variants::One(std::in_place_index<0>, static_cast<int64_t>(1));
  int64_t v1 = std::get<0>(v);
  int64_t v2 = std::get<0>(v);
  int64_t v3;
  {
    const auto& __v_0 = v;
    if (__v_0.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__v_0);
      v3 = l;
    }
  };
  {
    const auto& __v_1 = v;
    if (__v_1.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__v_1);
      (void)l;
    }
  };
  v = ::modules::variants::One(std::in_place_index<0>, static_cast<int64_t>(2));
  ::modules::variants::One r = v;
  return r;
}

}  // namespace modules::variants
namespace modules::variants::inherents {
::modules::variants::One One::one(int64_t val) {
  return ::modules::variants::One(std::in_place_index<0>, val);
}

}  // namespace modules::variants::inherents