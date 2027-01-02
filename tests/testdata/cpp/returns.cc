
#include "returns.h"

#include "bapel/core.h"

namespace modules::returns::internal {
int8_t return1() { return static_cast<int8_t>(0); }

}  // namespace modules::returns::internal
namespace modules::returns::internal {
int8_t return2() {
  if (true) {
    return static_cast<int8_t>(0);
    ;
  };
  return static_cast<int8_t>(1);
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
int8_t return3() {
  if (true) {
    return static_cast<int8_t>(0);
    ;
  } else {
    return static_cast<int8_t>(1);
    ;
  };
  return static_cast<int8_t>(2);
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
std::monostate noop() { return std::monostate(); }

}  // namespace modules::returns::internal
namespace modules::returns::internal {
std::monostate unit_if_no_else(bool cond) {
  if (cond) {
    ::modules::returns::internal::noop();
    return std::monostate();
  } else {
    return std::monostate();
  };
  return std::monostate();
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
std::monostate unit_early_return_if(bool cond) {
  if (cond) {
    return std::monostate();
    ;
  };
  if (cond) {
    ::modules::returns::internal::noop();
    return std::monostate();
  } else {
    return std::monostate();
  };
  return std::monostate();
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
std::monostate unit_for_loop(int64_t n) {
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    if (lt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n))) {
      i = ::modules::bapel_core::traits::Numeric<int64_t>::add(
          i, static_cast<int64_t>(1));
      ::modules::returns::internal::noop();
      std::monostate();
    } else {
      break;
      ;
    };
  };
  return std::monostate();
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
int64_t value_if_else_implicit(bool cond) {
  if (cond) {
    return static_cast<int64_t>(1);
  } else {
    return static_cast<int64_t>(2);
  };
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
int64_t value_for_early_return(int64_t n) {
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    if (lt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n))) {
      if (eq_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                         ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                             static_cast<int64_t>(5)))) {
        return i;
        ;
      };
      i = ::modules::bapel_core::traits::Numeric<int64_t>::add(
          i, static_cast<int64_t>(1));
      std::monostate();
    } else {
      break;
      ;
    };
  };
  return static_cast<int64_t>(0);
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
int64_t match_exhaustive_value(::modules::returns::internal::Choice t) {
  {
    auto& __bpl_v0 = t;
    if (__bpl_v0.index() == 0) {
      [[maybe_unused]] auto x = std::get<0>(__bpl_v0);
      return x;
    } else if (__bpl_v0.index() == 1) {
      [[maybe_unused]] auto y = std::get<1>(__bpl_v0);
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(
          y, static_cast<int64_t>(1));
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
int64_t match_wildcard_value(::modules::returns::internal::Choice t) {
  {
    auto& __bpl_v1 = t;
    if (__bpl_v1.index() == 0) {
      [[maybe_unused]] auto x = std::get<0>(__bpl_v1);
      return x;
    } else {
      return static_cast<int64_t>(0);
    }
  };
}

}  // namespace modules::returns::internal
namespace modules::returns::internal {
std::monostate unit_match_exhaustive(::modules::returns::internal::Choice t) {
  {
    auto& __bpl_v2 = t;
    if (__bpl_v2.index() == 0) {
      [[maybe_unused]] auto v = std::get<0>(__bpl_v2);
      {
        ::modules::returns::internal::noop();
        return std::monostate();
      };
    } else if (__bpl_v2.index() == 1) {
      [[maybe_unused]] auto v = std::get<1>(__bpl_v2);
      {
        ::modules::returns::internal::noop();
        return std::monostate();
      };
    } else {
      __builtin_unreachable();
    }
  };
  return std::monostate();
}

}  // namespace modules::returns::internal
namespace modules::returns::inherents {
::modules::returns::internal::Choice Choice::a(int64_t val) {
  return ::modules::returns::internal::Choice(std::in_place_index<0>, val);
}

::modules::returns::internal::Choice Choice::b(int64_t val) {
  return ::modules::returns::internal::Choice(std::in_place_index<1>, val);
}

}  // namespace modules::returns::inherents