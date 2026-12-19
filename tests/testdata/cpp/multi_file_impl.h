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

namespace modules::multi_file_impl {
struct Counter {
  int64_t val;
};
}  // namespace modules::multi_file_impl
namespace modules::multi_file_impl {
int64_t test_counter();
}
namespace modules::multi_file_impl::inherents {
struct Counter {
  Counter() = delete;
  static ::modules::multi_file_impl::Counter mk(int64_t v);
  static int64_t get(
      ::modules::bapel_core::Ptr<::modules::multi_file_impl::Counter> self);
  static int64_t add(
      ::modules::bapel_core::Ptr<::modules::multi_file_impl::Counter> self,
      int64_t n);
};
}  // namespace modules::multi_file_impl::inherents