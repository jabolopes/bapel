#pragma once

#include "variants.h"

namespace modules::variants::internal {
template <typename a>
BAPEL_VARIANT(Choice, (left, (a)), (right, (int8_t)));
}
namespace modules::variants::internal {
template <typename a>
::modules::variants::internal::Choice<a> mkLeft(a value);
}
namespace modules::variants::internal {
template <typename a>
::modules::variants::internal::Choice<a> mkRight(int8_t value);
}
namespace modules::variants::inherents {
template <typename a>
struct Choice {
  Choice() = delete;
  static ::modules::variants::internal::Choice<a> left(a val);
  static ::modules::variants::internal::Choice<a> right(int8_t val);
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
  v = ::modules::variants::internal::Choice<a>(std::in_place_index<1>, value);
  ::modules::variants::internal::Choice<a> r = v;
  return r;
}

}  // namespace modules::variants::internal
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