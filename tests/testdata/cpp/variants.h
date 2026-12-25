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

#include "bapel/core_variant.h"

namespace modules::variants::internal {
template <typename a>
BAPEL_VARIANT(Choice, (left, (a)), (right, (int8_t)));
}
namespace modules::variants {
template <typename a>
BAPEL_VARIANT(Maybe, (none, (std::monostate)), (some, (a)));
}
namespace modules::variants {
BAPEL_VARIANT(One, (one, (int64_t)));
}
namespace modules::variants::internal {
template <typename a>
::modules::variants::internal::Choice<a> mkLeft(a value);
}
namespace modules::variants::internal {
template <typename a>
::modules::variants::internal::Choice<a> mkRight(int8_t value);
}
namespace modules::variants {
template <typename a>
::modules::variants::Maybe<a> mkNone();
}
namespace modules::variants {
template <typename a>
::modules::variants::Maybe<a> mkSome(a value);
}
namespace modules::variants {
::modules::variants::One mkOne();
}
namespace modules::variants::inherents {
template <typename a>
struct Choice {
  Choice() = delete;
  static ::modules::variants::internal::Choice<a> left(a val);
  static ::modules::variants::internal::Choice<a> right(int8_t val);
};
}  // namespace modules::variants::inherents
namespace modules::variants::inherents {
template <typename a>
struct Maybe {
  Maybe() = delete;
  static ::modules::variants::Maybe<a> none();
  static ::modules::variants::Maybe<a> some(a val);
};
}  // namespace modules::variants::inherents
namespace modules::variants::inherents {
struct One {
  One() = delete;
  static ::modules::variants::One one(int64_t val);
};
}  // namespace modules::variants::inherents
namespace modules::variants::internal {
template <typename a>
::modules::variants::internal::Choice<a> mkLeft(a value) {
  ::modules::variants::internal::Choice<a> v =
      ::modules::variants::internal::Choice<a>(std::in_place_index<0>, value);
  a v1 = std::get<0>(v);
  a v2 = std::get<0>(v);
  a v3;
  {
    auto& __bpl_v0 = v;
    if (__bpl_v0.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__bpl_v0);
      v3 = l;
    } else if (__bpl_v0.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__bpl_v0);
      v3 = v1;
    }
  };
  {
    auto& __bpl_v1 = v;
    if (__bpl_v1.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__bpl_v1);
      (void)l;
    } else if (__bpl_v1.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__bpl_v1);
      (void)v1;
    }
  };
  v = ::modules::variants::internal::Choice<a>(std::in_place_index<0>, value);
  ::modules::variants::internal::Choice<a> r = v;
  return r;
}

}  // namespace modules::variants::internal
namespace modules::variants::internal {
template <typename a>
::modules::variants::internal::Choice<a> mkRight(int8_t value) {
  ::modules::variants::internal::Choice<a> v =
      ::modules::variants::internal::Choice<a>(std::in_place_index<1>, value);
  int8_t v1 = std::get<1>(v);
  int8_t v2 = std::get<1>(v);
  int8_t v3;
  {
    auto& __bpl_v2 = v;
    if (__bpl_v2.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__bpl_v2);
      v3 = v2;
    } else if (__bpl_v2.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__bpl_v2);
      v3 = r;
    }
  };
  {
    auto& __bpl_v3 = v;
    if (__bpl_v3.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__bpl_v3);
      (void)v2;
    } else if (__bpl_v3.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__bpl_v3);
      (void)r;
    }
  };
  v = ::modules::variants::internal::Choice<a>(std::in_place_index<1>, value);
  ::modules::variants::internal::Choice<a> r = v;
  return r;
}

}  // namespace modules::variants::internal
namespace modules::variants {
template <typename a>
::modules::variants::Maybe<a> mkNone() {
  ::modules::variants::Maybe<a> v =
      ::modules::variants::Maybe<a>(std::in_place_index<0>, std::monostate());
  std::monostate v1 = std::get<0>(v);
  std::monostate v2 = std::get<0>(v);
  std::monostate v3;
  {
    auto& __bpl_v4 = v;
    if (__bpl_v4.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__bpl_v4);
      v3 = l;
    } else if (__bpl_v4.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__bpl_v4);
      v3 = v1;
    }
  };
  {
    auto& __bpl_v5 = v;
    if (__bpl_v5.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__bpl_v5);
      (void)l;
    } else if (__bpl_v5.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__bpl_v5);
      (void)v1;
    }
  };
  v = ::modules::variants::Maybe<a>(std::in_place_index<0>, std::monostate());
  ::modules::variants::Maybe<a> r = v;
  return r;
}

}  // namespace modules::variants
namespace modules::variants {
template <typename a>
::modules::variants::Maybe<a> mkSome(a value) {
  ::modules::variants::Maybe<a> v =
      ::modules::variants::Maybe<a>(std::in_place_index<1>, value);
  a v1 = std::get<1>(v);
  a v2 = std::get<1>(v);
  a v3;
  {
    auto& __bpl_v6 = v;
    if (__bpl_v6.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__bpl_v6);
      v3 = v2;
    } else if (__bpl_v6.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__bpl_v6);
      v3 = r;
    }
  };
  {
    auto& __bpl_v7 = v;
    if (__bpl_v7.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__bpl_v7);
      (void)v2;
    } else if (__bpl_v7.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__bpl_v7);
      (void)r;
    }
  };
  v = ::modules::variants::Maybe<a>(std::in_place_index<1>, value);
  ::modules::variants::Maybe<a> r = v;
  return r;
}

}  // namespace modules::variants
namespace modules::variants::inherents {
template <typename a>
inline ::modules::variants::internal::Choice<a> Choice<a>::left(a val) {
  return ::modules::variants::internal::Choice<a>(std::in_place_index<0>, val);
}

template <typename a>
inline ::modules::variants::internal::Choice<a> Choice<a>::right(int8_t val) {
  return ::modules::variants::internal::Choice<a>(std::in_place_index<1>, val);
}

}  // namespace modules::variants::inherents
namespace modules::variants::inherents {
template <typename a>
inline ::modules::variants::Maybe<a> Maybe<a>::none() {
  return ::modules::variants::Maybe<a>(std::in_place_index<0>,
                                       std::monostate());
}

template <typename a>
inline ::modules::variants::Maybe<a> Maybe<a>::some(a val) {
  return ::modules::variants::Maybe<a>(std::in_place_index<1>, val);
}

}  // namespace modules::variants::inherents