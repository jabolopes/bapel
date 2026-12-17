#pragma once

#include "variants.h"

template <typename a>
BAPEL_VARIANT(Choice, (left, (a)), (right, (int8_t)));
template <typename a>
::Choice<a> mkLeft(a value);
template <typename a>
::Choice<a> mkRight(int8_t value);
template <typename a>
::Choice<a> mkLeft(a value) {
  ::Choice<a> v = ::Choice<a>(std::in_place_index<0>, value);
  a v1 = std::get<0>(v);
  a v2 = std::get<0>(v);
  a v3;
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
  v = ::Choice<a>(std::in_place_index<0>, value);
  ::Choice<a> r = v;
  return r;
}

template <typename a>
::Choice<a> mkRight(int8_t value) {
  ::Choice<a> v = ::Choice<a>(std::in_place_index<1>, value);
  int8_t v1 = std::get<1>(v);
  int8_t v2 = std::get<1>(v);
  int8_t v3;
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
  v = ::Choice<a>(std::in_place_index<1>, value);
  ::Choice<a> r = v;
  return r;
}

namespace inherents {
template <typename a>
struct Choice {
  Choice() = delete;
  static inline ::Choice<a> left(a val) {
    return ::Choice<a>(std::in_place_index<0>, val);
  }

  static inline ::Choice<a> right(int8_t val) {
    return ::Choice<a>(std::in_place_index<1>, val);
  }
};
}  // namespace inherents