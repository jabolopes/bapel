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

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/core_variant.h"
#include "bapel/region.h"

namespace modules::struct_destructure {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::struct_destructure
namespace modules::struct_destructure {
struct Outer {
  int64_t label;
  ::modules::struct_destructure::Point inner;
};
}  // namespace modules::struct_destructure
#ifndef BAPEL_ANONYMOUS_4591088945429812398
#define BAPEL_ANONYMOUS_4591088945429812398
namespace anonymous {
struct __anonym_4591088945429812398 {
  int64_t lhs;
  int64_t rhs;
};
}  // namespace anonymous
#endif
namespace modules::struct_destructure {
BAPEL_VARIANT(Expr, (lit, (int64_t)),
              (add, (::anonymous::__anonym_4591088945429812398)));
}
namespace modules::struct_destructure {
int64_t let_struct();
}
namespace modules::struct_destructure {
int64_t match_struct(::modules::struct_destructure::Expr e);
}
namespace modules::struct_destructure {
int64_t for_struct(
    ::modules::bapel_core::Ptr<
        ::modules::bapel_collections::Vec<::modules::struct_destructure::Point>>
        pts);
}
namespace modules::struct_destructure::inherents {
struct Expr {
  Expr() = delete;
  static ::modules::struct_destructure::Expr lit(int64_t val);
};
}  // namespace modules::struct_destructure::inherents