
#include "bapel/core.h"
#include "errors_private.h"

::Result<int64_t, ::MyError> make_ok(int64_t x) {
  return ::inherents::Result<int64_t, ::MyError>::ok(x);
}

::Result<int64_t, ::MyError> make_err() {
  return ::inherents::Result<int64_t, ::MyError>::err(
      ::MyError(std::in_place_index<0>, std::monostate()));
}

::Result<int64_t, ::MyError> propagate_basic(int64_t x) {
  int64_t v;
  {
    auto __v_0 = make_ok(x);
    switch (__v_0.index()) {
      case 0: {
        auto& __try_v = std::get<0>(__v_0);
        v = __try_v;
        break;
      }
      case 1: {
        auto& __try_e = std::get<1>(__v_0);
        return ::Result<int64_t, ::MyError>(std::in_place_index<1>, __try_e);
        ;
        break;
      }
    }
  };
  return ::inherents::Result<int64_t, ::MyError>::ok((v) +
                                                     (static_cast<int64_t>(1)));
}

::Result<::Pair, ::MyError> propagate_nested(int64_t x) {
  int64_t __hoist_0;
  {
    auto __v_1 = make_ok(x);
    switch (__v_1.index()) {
      case 0: {
        auto& __try_v = std::get<0>(__v_1);
        __hoist_0 = __try_v;
        break;
      }
      case 1: {
        auto& __try_e = std::get<1>(__v_1);
        return ::Result<::Pair, ::MyError>(std::in_place_index<1>, __try_e);
        ;
        break;
      }
    }
  };
  int64_t __hoist_1;
  {
    auto __v_2 = make_ok((x) + (static_cast<int64_t>(1)));
    switch (__v_2.index()) {
      case 0: {
        auto& __try_v = std::get<0>(__v_2);
        __hoist_1 = __try_v;
        break;
      }
      case 1: {
        auto& __try_e = std::get<1>(__v_2);
        return ::Result<::Pair, ::MyError>(std::in_place_index<1>, __try_e);
        ;
        break;
      }
    }
  };
  ::Pair p = {.a = __hoist_0, .b = __hoist_1};
  return ::inherents::Result<::Pair, ::MyError>::ok(p);
}

::Result<int64_t, ::MyError> propagate_in_loop(int64_t n) {
  int64_t sum = static_cast<int64_t>(0);
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    if ((i) < (n)) {
      int64_t v;
      {
        auto __v_3 = make_ok(i);
        switch (__v_3.index()) {
          case 0: {
            auto& __try_v = std::get<0>(__v_3);
            v = __try_v;
            break;
          }
          case 1: {
            auto& __try_e = std::get<1>(__v_3);
            return ::Result<int64_t, ::MyError>(std::in_place_index<1>,
                                                __try_e);
            ;
            break;
          }
        }
      };
      sum = (sum) + (v);
      i = (i) + (static_cast<int64_t>(1));
    } else {
      break;
      ;
    };
  };
  return ::inherents::Result<int64_t, ::MyError>::ok(sum);
}

::Result<int64_t, ::MyError> propagate_assign(int64_t x) {
  int64_t acc = static_cast<int64_t>(0);
  int64_t __hoist_0;
  {
    auto __v_4 = make_ok(x);
    switch (__v_4.index()) {
      case 0: {
        auto& __try_v = std::get<0>(__v_4);
        __hoist_0 = __try_v;
        break;
      }
      case 1: {
        auto& __try_e = std::get<1>(__v_4);
        return ::Result<int64_t, ::MyError>(std::in_place_index<1>, __try_e);
        ;
        break;
      }
    }
  };
  acc = __hoist_0;
  return ::inherents::Result<int64_t, ::MyError>::ok(acc);
}

int32_t check_helpers(int64_t x) {
  ::Result<int64_t, ::MyError> r = make_ok(x);
  bool _ok = ::inherents::Result<int64_t, ::MyError>::is_ok(
      ::inherents::Ptr<::Result<int64_t, ::MyError>>::mk(r));
  bool _err = ::inherents::Result<int64_t, ::MyError>::is_err(
      ::inherents::Ptr<::Result<int64_t, ::MyError>>::mk(r));
  int64_t _u = ::inherents::Result<int64_t, ::MyError>::unwrap_or(
      ::inherents::Ptr<::Result<int64_t, ::MyError>>::mk(r),
      static_cast<int64_t>(0));
  ::ErrorCode code = ::traits::Error<::Result<int64_t, ::MyError>>::error_code(
      ::inherents::Ptr<::Result<int64_t, ::MyError>>::mk(r));
  return ::inherents::ErrorCode::to_i32(
      ::inherents::Ptr<::ErrorCode>::mk(code));
}
