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

#ifndef BAPEL_ANONYMOUS_4591088945429812398
#define BAPEL_ANONYMOUS_4591088945429812398
namespace anonymous {
struct __anonym_4591088945429812398 {
  int64_t lhs;
  int64_t rhs;
};
}  // namespace anonymous
#endif
BAPEL_VARIANT(Expr, (lit, (int64_t)),
              (add, (::anonymous::__anonym_4591088945429812398)));
#ifndef BAPEL_ANONYMOUS_3433834150179409729
#define BAPEL_ANONYMOUS_3433834150179409729
namespace anonymous {
struct __anonym_3433834150179409729 {
  int64_t a;
  int64_t b;
};
}  // namespace anonymous
#endif
struct Outer {
  int64_t label;
  ::anonymous::__anonym_3433834150179409729 inner;
};
#ifndef BAPEL_ANONYMOUS_11548725740611542807
#define BAPEL_ANONYMOUS_11548725740611542807
namespace anonymous {
struct __anonym_11548725740611542807 {
  int64_t x;
  int64_t y;
};
}  // namespace anonymous
#endif
int64_t eval(::Expr e);
int64_t sum_point(::anonymous::__anonym_11548725740611542807 p);
::Expr make_expr();
namespace inherents {
struct Expr {
  Expr() = delete;
  static inline ::Expr lit(int64_t val) {
    return ::Expr(std::in_place_index<0>, val);
  }
};
}  // namespace inherents