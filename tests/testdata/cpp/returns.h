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

namespace modules::returns::internal {
BAPEL_VARIANT(Choice, (a, (int64_t)), (b, (int64_t)));
}
namespace modules::returns::internal {
int8_t return1();
}
namespace modules::returns::internal {
int8_t return2();
}
namespace modules::returns::internal {
int8_t return3();
}
namespace modules::returns::internal {
std::monostate noop();
}
namespace modules::returns::internal {
std::monostate unit_if_no_else(bool cond);
}
namespace modules::returns::internal {
std::monostate unit_early_return_if(bool cond);
}
namespace modules::returns::internal {
std::monostate unit_for_loop(int64_t n);
}
namespace modules::returns::internal {
int64_t value_if_else_implicit(bool cond);
}
namespace modules::returns::internal {
int64_t value_for_early_return(int64_t n);
}
namespace modules::returns::internal {
int64_t match_exhaustive_value(::modules::returns::internal::Choice t);
}
namespace modules::returns::internal {
int64_t match_wildcard_value(::modules::returns::internal::Choice t);
}
namespace modules::returns::internal {
std::monostate unit_match_exhaustive(::modules::returns::internal::Choice t);
}
namespace modules::returns::inherents {
struct Choice {
  Choice() = delete;
  static ::modules::returns::internal::Choice a(int64_t val);
  static ::modules::returns::internal::Choice b(int64_t val);
};
}  // namespace modules::returns::inherents