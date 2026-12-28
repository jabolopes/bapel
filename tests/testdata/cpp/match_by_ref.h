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

#include "bapel/core.h"
#include "bapel/core_variant.h"

namespace modules::match_by_ref {
struct Counter_value {
  int64_t n;
};
}  // namespace modules::match_by_ref
namespace modules::match_by_ref {
BAPEL_VARIANT(Counter, (empty, (std::monostate)),
              (value, (::modules::match_by_ref::Counter_value)));
}
namespace modules::match_by_ref {
int64_t increment(
    ::modules::bapel_core::Ptr<::modules::match_by_ref::Counter> c);
}
namespace modules::match_by_ref {
int64_t peek(::modules::bapel_core::Ptr<::modules::match_by_ref::Counter> c);
}
namespace modules::match_by_ref::inherents {
struct Counter {
  Counter() = delete;
  static ::modules::match_by_ref::Counter empty();
  static ::modules::match_by_ref::Counter value(
      ::modules::match_by_ref::Counter_value val);
};
}  // namespace modules::match_by_ref::inherents