
#include "errors.h"

#include "bapel/core.h"
#include "bapel/error.h"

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
    ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
        __bpl_pat2 = ::modules::errors::make_ok(x);
    {
      auto& __bpl_v0 = __bpl_pat2;
      if (__bpl_v0.index() == 0) {
        [[maybe_unused]] auto __bpl_tryv0 = std::get<0>(__bpl_v0);
        v = __bpl_tryv0;
      } else if (__bpl_v0.index() == 1) {
        [[maybe_unused]] auto __bpl_trye1 = std::get<1>(__bpl_v0);
        return ::modules::bapel_core::inherents::Result<
            int64_t, ::modules::errors::MyError>::err(__bpl_trye1);
        ;
      }
    };
  };
  return ::modules::bapel_core::inherents::
      Result<int64_t, ::modules::errors::MyError>::ok(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              v, static_cast<int64_t>(1)));
}

}  // namespace modules::errors
namespace modules::errors {
::modules::bapel_core::Result<::modules::errors::Pair,
                              ::modules::errors::MyError>
propagate_nested(int64_t x) {
  int64_t __bpl_hoist0;
  {
    ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
        __bpl_pat2 = ::modules::errors::make_ok(x);
    {
      auto& __bpl_v1 = __bpl_pat2;
      if (__bpl_v1.index() == 0) {
        [[maybe_unused]] auto __bpl_tryv0 = std::get<0>(__bpl_v1);
        __bpl_hoist0 = __bpl_tryv0;
      } else if (__bpl_v1.index() == 1) {
        [[maybe_unused]] auto __bpl_trye1 = std::get<1>(__bpl_v1);
        return ::modules::bapel_core::inherents::
            Result<::modules::errors::Pair, ::modules::errors::MyError>::err(
                __bpl_trye1);
        ;
      }
    };
  };
  int64_t __bpl_hoist1;
  {
    ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
        __bpl_pat5 = ::modules::errors::make_ok(
            ::modules::bapel_core::traits::Numeric<int64_t>::add(
                x, static_cast<int64_t>(1)));
    {
      auto& __bpl_v2 = __bpl_pat5;
      if (__bpl_v2.index() == 0) {
        [[maybe_unused]] auto __bpl_tryv3 = std::get<0>(__bpl_v2);
        __bpl_hoist1 = __bpl_tryv3;
      } else if (__bpl_v2.index() == 1) {
        [[maybe_unused]] auto __bpl_trye4 = std::get<1>(__bpl_v2);
        return ::modules::bapel_core::inherents::
            Result<::modules::errors::Pair, ::modules::errors::MyError>::err(
                __bpl_trye4);
        ;
      }
    };
  };
  ::modules::errors::Pair p = {.a = __bpl_hoist0, .b = __bpl_hoist1};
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
    if (lt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n))) {
      int64_t v;
      {
        ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
            __bpl_pat2 = ::modules::errors::make_ok(i);
        {
          auto& __bpl_v3 = __bpl_pat2;
          if (__bpl_v3.index() == 0) {
            [[maybe_unused]] auto __bpl_tryv0 = std::get<0>(__bpl_v3);
            v = __bpl_tryv0;
          } else if (__bpl_v3.index() == 1) {
            [[maybe_unused]] auto __bpl_trye1 = std::get<1>(__bpl_v3);
            return ::modules::bapel_core::inherents::Result<
                int64_t, ::modules::errors::MyError>::err(__bpl_trye1);
            ;
          }
        };
      };
      sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(sum, v);
      i = ::modules::bapel_core::traits::Numeric<int64_t>::add(
          i, static_cast<int64_t>(1));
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
  int64_t __bpl_hoist0;
  {
    ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
        __bpl_pat2 = ::modules::errors::make_ok(x);
    {
      auto& __bpl_v4 = __bpl_pat2;
      if (__bpl_v4.index() == 0) {
        [[maybe_unused]] auto __bpl_tryv0 = std::get<0>(__bpl_v4);
        __bpl_hoist0 = __bpl_tryv0;
      } else if (__bpl_v4.index() == 1) {
        [[maybe_unused]] auto __bpl_trye1 = std::get<1>(__bpl_v4);
        return ::modules::bapel_core::inherents::Result<
            int64_t, ::modules::errors::MyError>::err(__bpl_trye1);
        ;
      }
    };
  };
  acc = __bpl_hoist0;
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
  ::modules::bapel_error::ErrorCode code =
      ::modules::bapel_error::traits::Error<
          ::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>>::
          error_code(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_core::Result<
                         int64_t, ::modules::errors::MyError>>::mk(r));
  return ::modules::bapel_error::inherents::ErrorCode::to_i32(
      ::modules::bapel_core::inherents::Ptr<
          ::modules::bapel_error::ErrorCode>::mk(code));
}

}  // namespace modules::errors
namespace modules::bapel_error::traits {
::modules::bapel_error::ErrorCode Error<::modules::errors::MyError>::error_code(
    ::modules::bapel_core::Ptr<::modules::errors::MyError> self) {
  {
    auto& __bpl_v5 =
        ::modules::bapel_core::inherents::Ptr<::modules::errors::MyError>::get(
            self);
    if (__bpl_v5.index() == 0) {
      return ::modules::bapel_error::ErrorCode(std::in_place_index<3>,
                                               std::monostate());
    } else if (__bpl_v5.index() == 1) {
      return ::modules::bapel_error::ErrorCode(std::in_place_index<5>,
                                               std::monostate());
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::bapel_error::traits
namespace modules::errors::inherents {
::modules::errors::MyError MyError::bad_input() {
  return ::modules::errors::MyError(std::in_place_index<0>, std::monostate());
}

::modules::errors::MyError MyError::missing() {
  return ::modules::errors::MyError(std::in_place_index<1>, std::monostate());
}

}  // namespace modules::errors::inherents