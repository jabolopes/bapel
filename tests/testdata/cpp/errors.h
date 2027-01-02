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
#include "bapel/error.h"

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
namespace modules::bapel_error::traits {
template <>
struct Error<::modules::errors::MyError> {
  static ::modules::bapel_error::ErrorCode error_code(
      ::modules::bapel_core::Ptr<::modules::errors::MyError> self);
};
}  // namespace modules::bapel_error::traits
namespace modules::errors::inherents {
struct MyError {
  MyError() = delete;
  static ::modules::errors::MyError bad_input();
  static ::modules::errors::MyError missing();
};
}  // namespace modules::errors::inherents