
#include "bapel/core.h"
#include "wildcard_private.h"

::Result<int64_t, int32_t> make_ok(int64_t x) {
  return ::inherents::Result<int64_t, int32_t>::ok(x);
}

int64_t multiple_wildcards(int64_t x) {
  (void)((x) + (static_cast<int64_t>(1)));
  (void)((x) + (static_cast<int64_t>(2)));
  (void)((x) > (static_cast<int64_t>(0)));
  if ((x) > (static_cast<int64_t>(0))) {
    x;
  } else {
    static_cast<int64_t>(0);
  };
  return x;
}

::Result<int64_t, int32_t> wildcard_with_try(int64_t x) {
  {
    auto __v_0 = make_ok(x);
    switch (__v_0.index()) {
      case 0: {
        auto& __try_v = std::get<0>(__v_0);
        (void)__try_v;
        break;
      }
      case 1: {
        auto& __try_e = std::get<1>(__v_0);
        return ::Result<int64_t, int32_t>(std::in_place_index<1>, __try_e);
        ;
        break;
      }
    }
  };
  {
    auto __v_1 = make_ok((x) + (static_cast<int64_t>(1)));
    switch (__v_1.index()) {
      case 0: {
        auto& __try_v = std::get<0>(__v_1);
        (void)__try_v;
        break;
      }
      case 1: {
        auto& __try_e = std::get<1>(__v_1);
        return ::Result<int64_t, int32_t>(std::in_place_index<1>, __try_e);
        ;
        break;
      }
    }
  };
  {
    auto __v_2 = make_ok((x) + (static_cast<int64_t>(2)));
    switch (__v_2.index()) {
      case 0: {
        auto& __try_v = std::get<0>(__v_2);
        (void)__try_v;
        break;
      }
      case 1: {
        auto& __try_e = std::get<1>(__v_2);
        return ::Result<int64_t, int32_t>(std::in_place_index<1>, __try_e);
        ;
        break;
      }
    }
  };
  return ::inherents::Result<int64_t, int32_t>::ok(x);
}
