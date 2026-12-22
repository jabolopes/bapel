
#include "errors.h"

#include "bapel/core.h"

namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> make_ok(
    int64_t x) {
  return ::modules::bapel_core::inherents::Result<
      int64_t, ::modules::errors::MyError>::ok(x);
}

}  // namespace modules::errors
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> make_err() {
  return ::modules::bapel_core::inherents::
      Result<int64_t, ::modules::errors::MyError>::err(
          ::modules::errors::MyError(std::in_place_index<0>, std::monostate()));
}

}  // namespace modules::errors
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
propagate_basic(int64_t x) {
  int64_t v;
  {
    ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> __pat_0 =
        ::modules::errors::make_ok(x);
    {
      auto& __v_0 = __pat_0;
      if (__v_0.index() == 0) {
        [[maybe_unused]] auto __try_v = std::get<0>(__v_0);
        v = __try_v;
      } else if (__v_0.index() == 1) {
        [[maybe_unused]] auto __try_e = std::get<1>(__v_0);
        return ::modules::bapel_core::Result<int64_t,
                                             ::modules::errors::MyError>(
            std::in_place_index<1>, __try_e);
        ;
      }
    };
  };
  return ::modules::bapel_core::inherents::Result<
      int64_t, ::modules::errors::MyError>::ok((v) + (static_cast<int64_t>(1)));
}

}  // namespace modules::errors
namespace modules::errors {
::modules::bapel_core::Result<::modules::errors::Pair,
                              ::modules::errors::MyError>
propagate_nested(int64_t x) {
  int64_t __hoist_0;
  {
    ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> __pat_1 =
        ::modules::errors::make_ok(x);
    {
      auto& __v_1 = __pat_1;
      if (__v_1.index() == 0) {
        [[maybe_unused]] auto __try_v = std::get<0>(__v_1);
        __hoist_0 = __try_v;
      } else if (__v_1.index() == 1) {
        [[maybe_unused]] auto __try_e = std::get<1>(__v_1);
        return ::modules::bapel_core::Result<::modules::errors::Pair,
                                             ::modules::errors::MyError>(
            std::in_place_index<1>, __try_e);
        ;
      }
    };
  };
  int64_t __hoist_1;
  {
    ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> __pat_2 =
        ::modules::errors::make_ok((x) + (static_cast<int64_t>(1)));
    {
      auto& __v_2 = __pat_2;
      if (__v_2.index() == 0) {
        [[maybe_unused]] auto __try_v = std::get<0>(__v_2);
        __hoist_1 = __try_v;
      } else if (__v_2.index() == 1) {
        [[maybe_unused]] auto __try_e = std::get<1>(__v_2);
        return ::modules::bapel_core::Result<::modules::errors::Pair,
                                             ::modules::errors::MyError>(
            std::in_place_index<1>, __try_e);
        ;
      }
    };
  };
  ::modules::errors::Pair p = {.a = __hoist_0, .b = __hoist_1};
  return ::modules::bapel_core::inherents::Result<
      ::modules::errors::Pair, ::modules::errors::MyError>::ok(p);
}

}  // namespace modules::errors
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
propagate_in_loop(int64_t n) {
  int64_t sum = static_cast<int64_t>(0);
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    if ((i) < (n)) {
      int64_t v;
      {
        ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
            __pat_3 = ::modules::errors::make_ok(i);
        {
          auto& __v_3 = __pat_3;
          if (__v_3.index() == 0) {
            [[maybe_unused]] auto __try_v = std::get<0>(__v_3);
            v = __try_v;
          } else if (__v_3.index() == 1) {
            [[maybe_unused]] auto __try_e = std::get<1>(__v_3);
            return ::modules::bapel_core::Result<int64_t,
                                                 ::modules::errors::MyError>(
                std::in_place_index<1>, __try_e);
            ;
          }
        };
      };
      sum = (sum) + (v);
      i = (i) + (static_cast<int64_t>(1));
      std::monostate();
    } else {
      break;
      ;
    };
  };
  return ::modules::bapel_core::inherents::Result<
      int64_t, ::modules::errors::MyError>::ok(sum);
}

}  // namespace modules::errors
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
propagate_assign(int64_t x) {
  int64_t acc = static_cast<int64_t>(0);
  int64_t __hoist_0;
  {
    ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> __pat_4 =
        ::modules::errors::make_ok(x);
    {
      auto& __v_4 = __pat_4;
      if (__v_4.index() == 0) {
        [[maybe_unused]] auto __try_v = std::get<0>(__v_4);
        __hoist_0 = __try_v;
      } else if (__v_4.index() == 1) {
        [[maybe_unused]] auto __try_e = std::get<1>(__v_4);
        return ::modules::bapel_core::Result<int64_t,
                                             ::modules::errors::MyError>(
            std::in_place_index<1>, __try_e);
        ;
      }
    };
  };
  acc = __hoist_0;
  return ::modules::bapel_core::inherents::Result<
      int64_t, ::modules::errors::MyError>::ok(acc);
}

}  // namespace modules::errors
namespace modules::errors {
int32_t check_helpers(int64_t x) {
  ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> r =
      ::modules::errors::make_ok(x);
  bool _ok = ::modules::bapel_core::inherents::
      Result<int64_t, ::modules::errors::MyError>::is_ok(
          ::modules::bapel_core::inherents::Ptr<::modules::bapel_core::Result<
              int64_t, ::modules::errors::MyError>>::mk(r));
  bool _err = ::modules::bapel_core::inherents::
      Result<int64_t, ::modules::errors::MyError>::is_err(
          ::modules::bapel_core::inherents::Ptr<::modules::bapel_core::Result<
              int64_t, ::modules::errors::MyError>>::mk(r));
  int64_t _u = ::modules::bapel_core::inherents::
      Result<int64_t, ::modules::errors::MyError>::unwrap_or(
          ::modules::bapel_core::inherents::Ptr<::modules::bapel_core::Result<
              int64_t, ::modules::errors::MyError>>::mk(r),
          static_cast<int64_t>(0));
  ::modules::bapel_core::ErrorCode code = ::modules::bapel_core::traits::Error<
      ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>>::
      error_code(
          ::modules::bapel_core::inherents::Ptr<::modules::bapel_core::Result<
              int64_t, ::modules::errors::MyError>>::mk(r));
  return ::modules::bapel_core::inherents::ErrorCode::to_i32(
      ::modules::bapel_core::inherents::Ptr<
          ::modules::bapel_core::ErrorCode>::mk(code));
}

}  // namespace modules::errors
namespace modules::bapel_core::traits {
::modules::bapel_core::ErrorCode Error<::modules::errors::MyError>::error_code(
    ::modules::bapel_core::Ptr<::modules::errors::MyError> self) {
  {
    auto& __v_5 =
        ::modules::bapel_core::inherents::Ptr<::modules::errors::MyError>::get(
            self);
    if (__v_5.index() == 0) {
      return ::modules::bapel_core::ErrorCode(std::in_place_index<3>,
                                              std::monostate());
    } else if (__v_5.index() == 1) {
      return ::modules::bapel_core::ErrorCode(std::in_place_index<5>,
                                              std::monostate());
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::bapel_core::traits
namespace modules::errors::inherents {
::modules::errors::MyError MyError::bad_input() {
  return ::modules::errors::MyError(std::in_place_index<0>, std::monostate());
}

::modules::errors::MyError MyError::missing() {
  return ::modules::errors::MyError(std::in_place_index<1>, std::monostate());
}

}  // namespace modules::errors::inherents