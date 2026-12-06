#pragma once

#include <array>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <optional>
#include <string>
#include <tuple>
#include <variant>
#include <vector>

#include "bapel/core.h"
#include "bapel/core_variant.h"

struct Pair {
  int64_t a;
  int64_t b;
};
BAPEL_VARIANT(MyError, (bad_input, (std::monostate)),
              (missing, (std::monostate)));
::Result<int64_t, ::MyError> make_ok(int64_t x);
::Result<int64_t, ::MyError> make_err();
::Result<int64_t, ::MyError> propagate_basic(int64_t x);
::Result<::Pair, ::MyError> propagate_nested(int64_t x);
::Result<int64_t, ::MyError> propagate_in_loop(int64_t n);
::Result<int64_t, ::MyError> propagate_assign(int64_t x);
int32_t check_helpers(int64_t x);
namespace traits {
template <>
struct Error<::MyError> {
  static inline ::ErrorCode error_code(::Ptr<::MyError> self) {
    {
      auto __v_0 = ::inherents::Ptr<::MyError>::get(self);
      switch (__v_0.index()) {
        case 0: {
          auto& _ = std::get<0>(__v_0);
          return ::ErrorCode(std::in_place_index<3>, std::monostate());
        }
        case 1: {
          auto& _ = std::get<1>(__v_0);
          return ::ErrorCode(std::in_place_index<5>, std::monostate());
        }
        default:
          __builtin_unreachable();
      }
    };
  }
};
}  // namespace traits
namespace inherents {
struct MyError {
  MyError() = delete;
  static inline ::MyError bad_input() {
    return ::MyError(std::in_place_index<0>, std::monostate());
  }

  static inline ::MyError missing() {
    return ::MyError(std::in_place_index<1>, std::monostate());
  }
};
}  // namespace inherents