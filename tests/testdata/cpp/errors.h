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

namespace modules::errors {
struct Pair {
  int64_t a;
  int64_t b;
};
}  // namespace modules::errors
namespace modules::errors {
BAPEL_VARIANT(MyError, (bad_input, (std::monostate)),
              (missing, (std::monostate)));
}
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> make_ok(
    int64_t x);
}
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError> make_err();
}
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
propagate_basic(int64_t x);
}
namespace modules::errors {
::modules::bapel_core::Result<::modules::errors::Pair,
                              ::modules::errors::MyError>
propagate_nested(int64_t x);
}
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
propagate_in_loop(int64_t n);
}
namespace modules::errors {
::modules::bapel_core::Result<int64_t, ::modules::errors::MyError>
propagate_assign(int64_t x);
}
namespace modules::errors {
int32_t check_helpers(int64_t x);
}
namespace modules::bapel_core::traits {
template <>
struct Error<::modules::errors::MyError> {
  static inline ::modules::bapel_core::ErrorCode error_code(
      ::modules::bapel_core::Ptr<::modules::errors::MyError> self) {
    {
      const auto& __v_0 = ::modules::bapel_core::inherents::Ptr<
          ::modules::errors::MyError>::get(self);
      if (__v_0.index() == 0) {
        return ::modules::bapel_core::ErrorCode(std::in_place_index<3>,
                                                std::monostate());
      } else if (__v_0.index() == 1) {
        return ::modules::bapel_core::ErrorCode(std::in_place_index<5>,
                                                std::monostate());
      } else {
        __builtin_unreachable();
      }
    };
  }
};
}  // namespace modules::bapel_core::traits
namespace modules::errors::inherents {
struct MyError {
  MyError() = delete;
  static inline ::modules::errors::MyError bad_input() {
    return ::modules::errors::MyError(std::in_place_index<0>, std::monostate());
  }

  static inline ::modules::errors::MyError missing() {
    return ::modules::errors::MyError(std::in_place_index<1>, std::monostate());
  }
};
}  // namespace modules::errors::inherents
namespace modules::errors::inherents {}
namespace inherents {
using namespace ::modules::errors::inherents;
}
