
#include "wildcard.h"

#include "bapel/core.h"

namespace modules::wildcard {
::modules::bapel_core::Result<int64_t, int32_t> make_ok(int64_t x) {
  return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::ok(x);
}

}  // namespace modules::wildcard
namespace modules::wildcard {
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

}  // namespace modules::wildcard
namespace modules::wildcard {
::modules::bapel_core::Result<int64_t, int32_t> wildcard_with_try(int64_t x) {
  {
    ::modules::bapel_core::Result<int64_t, int32_t> __pat_0 =
        ::modules::wildcard::make_ok(x);
    {
      auto& __v_0 = __pat_0;
      if (__v_0.index() == 0) {
        [[maybe_unused]] auto __try_v = std::get<0>(__v_0);
        (void)__try_v;
      } else if (__v_0.index() == 1) {
        [[maybe_unused]] auto __try_e = std::get<1>(__v_0);
        return ::modules::bapel_core::Result<int64_t, int32_t>(
            std::in_place_index<1>, __try_e);
        ;
      }
    };
  };
  {
    ::modules::bapel_core::Result<int64_t, int32_t> __pat_1 =
        ::modules::wildcard::make_ok((x) + (static_cast<int64_t>(1)));
    {
      auto& __v_1 = __pat_1;
      if (__v_1.index() == 0) {
        [[maybe_unused]] auto __try_v = std::get<0>(__v_1);
        (void)__try_v;
      } else if (__v_1.index() == 1) {
        [[maybe_unused]] auto __try_e = std::get<1>(__v_1);
        return ::modules::bapel_core::Result<int64_t, int32_t>(
            std::in_place_index<1>, __try_e);
        ;
      }
    };
  };
  {
    ::modules::bapel_core::Result<int64_t, int32_t> __pat_2 =
        ::modules::wildcard::make_ok((x) + (static_cast<int64_t>(2)));
    {
      auto& __v_2 = __pat_2;
      if (__v_2.index() == 0) {
        [[maybe_unused]] auto __try_v = std::get<0>(__v_2);
        (void)__try_v;
      } else if (__v_2.index() == 1) {
        [[maybe_unused]] auto __try_e = std::get<1>(__v_2);
        return ::modules::bapel_core::Result<int64_t, int32_t>(
            std::in_place_index<1>, __try_e);
        ;
      }
    };
  };
  return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::ok(x);
}

}  // namespace modules::wildcard
