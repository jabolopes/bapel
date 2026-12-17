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

BAPEL_VARIANT(One, (one, (int64_t)));
template <typename a>
BAPEL_VARIANT(Maybe, (none, (std::monostate)), (some, (a)));
template <typename a>
::Maybe<a> mkNone();
template <typename a>
::Maybe<a> mkSome(a value);
::One mkOne();
template <typename a>
::Maybe<a> mkNone() {
  ::Maybe<a> v = ::Maybe<a>(std::in_place_index<0>, std::monostate());
  std::monostate v1 = std::get<0>(v);
  std::monostate v2 = std::get<0>(v);
  std::monostate v3;
  {
    const auto& __v_0 = v;
    if (__v_0.index() == 0) {
      auto l = std::get<0>(__v_0);
      v3 = l;
    } else if (__v_0.index() == 1) {
      auto r = std::get<1>(__v_0);
      v3 = v1;
    }
  };
  {
    const auto& __v_1 = v;
    if (__v_1.index() == 0) {
      auto l = std::get<0>(__v_1);
      (void)l;
    } else if (__v_1.index() == 1) {
      auto r = std::get<1>(__v_1);
      (void)v1;
    }
  };
  v = ::Maybe<a>(std::in_place_index<0>, std::monostate());
  ::Maybe<a> r = v;
  return r;
}

template <typename a>
::Maybe<a> mkSome(a value) {
  ::Maybe<a> v = ::Maybe<a>(std::in_place_index<1>, value);
  a v1 = std::get<1>(v);
  a v2 = std::get<1>(v);
  a v3;
  {
    const auto& __v_2 = v;
    if (__v_2.index() == 0) {
      auto l = std::get<0>(__v_2);
      v3 = v2;
    } else if (__v_2.index() == 1) {
      auto r = std::get<1>(__v_2);
      v3 = r;
    }
  };
  {
    const auto& __v_3 = v;
    if (__v_3.index() == 0) {
      auto l = std::get<0>(__v_3);
      (void)v2;
    } else if (__v_3.index() == 1) {
      auto r = std::get<1>(__v_3);
      (void)r;
    }
  };
  v = ::Maybe<a>(std::in_place_index<1>, value);
  ::Maybe<a> r = v;
  return r;
}

namespace inherents {
template <typename a>
struct Maybe {
  Maybe() = delete;
  static inline ::Maybe<a> none() {
    return ::Maybe<a>(std::in_place_index<0>, std::monostate());
  }

  static inline ::Maybe<a> some(a val) {
    return ::Maybe<a>(std::in_place_index<1>, val);
  }
};
}  // namespace inherents
namespace inherents {
struct One {
  One() = delete;
  static inline ::One one(int64_t val) {
    return ::One(std::in_place_index<0>, val);
  }
};
}  // namespace inherents