#pragma once

#include "returns.h"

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
  static inline ::modules::returns::internal::Choice a(int64_t val) {
    return ::modules::returns::internal::Choice(std::in_place_index<0>, val);
  }

  static inline ::modules::returns::internal::Choice b(int64_t val) {
    return ::modules::returns::internal::Choice(std::in_place_index<1>, val);
  }
};
}  // namespace modules::returns::inherents