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

namespace modules::variants {
template <typename a>
BAPEL_VARIANT(Maybe, (none, (std::monostate)), (some, (a)));
}
namespace modules::variants {
BAPEL_VARIANT(One, (one, (int64_t)));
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
namespace modules::variants {
template <typename a>
::modules::variants::Maybe<a> mkNone() {
  ::modules::variants::Maybe<a> v =
      ::modules::variants::Maybe<a>(std::in_place_index<0>, std::monostate());
  std::monostate v1 = std::get<0>(v);
  std::monostate v2 = std::get<0>(v);
  std::monostate v3;
  {
    const auto& __v_0 = v;
    if (__v_0.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__v_0);
      v3 = l;
    } else if (__v_0.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__v_0);
      v3 = v1;
    }
  };
  {
    const auto& __v_1 = v;
    if (__v_1.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__v_1);
      (void)l;
    } else if (__v_1.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__v_1);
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
    const auto& __v_2 = v;
    if (__v_2.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__v_2);
      v3 = v2;
    } else if (__v_2.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__v_2);
      v3 = r;
    }
  };
  {
    const auto& __v_3 = v;
    if (__v_3.index() == 0) {
      [[maybe_unused]] auto l = std::get<0>(__v_3);
      (void)v2;
    } else if (__v_3.index() == 1) {
      [[maybe_unused]] auto r = std::get<1>(__v_3);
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
inline ::modules::variants::Maybe<a> Maybe<a>::none() {
  return ::modules::variants::Maybe<a>(std::in_place_index<0>,
                                       std::monostate());
}

template <typename a>
inline ::modules::variants::Maybe<a> Maybe<a>::some(a val) {
  return ::modules::variants::Maybe<a>(std::in_place_index<1>, val);
}

}  // namespace modules::variants::inherents