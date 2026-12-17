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
namespace modules::anonymous_structs {
BAPEL_VARIANT(Expr, (lit, (int64_t)),
              (add, (::anonymous::__anonym_4591088945429812398)));
}
#ifndef BAPEL_ANONYMOUS_3433834150179409729
#define BAPEL_ANONYMOUS_3433834150179409729
namespace anonymous {
struct __anonym_3433834150179409729 {
  int64_t a;
  int64_t b;
};
}  // namespace anonymous
#endif
namespace modules::anonymous_structs {
struct Outer {
  int64_t label;
  ::anonymous::__anonym_3433834150179409729 inner;
};
}  // namespace modules::anonymous_structs
#ifndef BAPEL_ANONYMOUS_11548725740611542807
#define BAPEL_ANONYMOUS_11548725740611542807
namespace anonymous {
struct __anonym_11548725740611542807 {
  int64_t x;
  int64_t y;
};
}  // namespace anonymous
#endif
namespace modules::anonymous_structs {
int64_t eval(::modules::anonymous_structs::Expr e);
}
namespace modules::anonymous_structs {
int64_t sum_point(::anonymous::__anonym_11548725740611542807 p);
}
namespace modules::anonymous_structs {
::modules::anonymous_structs::Expr make_expr();
}
namespace modules::anonymous_structs::inherents {
struct Expr {
  Expr() = delete;
  static inline ::modules::anonymous_structs::Expr lit(int64_t val) {
    return ::modules::anonymous_structs::Expr(std::in_place_index<0>, val);
  }
};
}  // namespace modules::anonymous_structs::inherents
namespace modules::anonymous_structs::inherents {}
namespace inherents {
using namespace ::modules::anonymous_structs::inherents;
}
