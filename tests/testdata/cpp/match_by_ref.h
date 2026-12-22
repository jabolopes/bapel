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

#ifndef BAPEL_ANONYMOUS_7108646815693643871
#define BAPEL_ANONYMOUS_7108646815693643871
namespace anonymous {
struct __anonym_7108646815693643871 {
  int64_t n;
};
}  // namespace anonymous
#endif
namespace modules::match_by_ref {
BAPEL_VARIANT(Counter, (empty, (std::monostate)),
              (value, (::anonymous::__anonym_7108646815693643871)));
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
};
}  // namespace modules::match_by_ref::inherents