
#include "array_private.h"
#include "bapel/core.h"

namespace modules::array::internal {
std::array<int8_t, 10> mkArray1() {
  return ::modules::bapel_core::arr::mk<int8_t>();
}

}  // namespace modules::array::internal
namespace modules::array::internal {
std::array<int8_t, 10> mkArray2() {
  std::array<int8_t, 10> a = ::modules::bapel_core::arr::mk<int8_t>();
  int8_t v1 =
      ::modules::bapel_core::arr::get<int8_t>(a, static_cast<int64_t>(0));
  int8_t v2 =
      ::modules::bapel_core::arr::get<int8_t>(a, static_cast<int64_t>(0));
  int64_t i = static_cast<int64_t>(0);
  ::modules::bapel_core::arr::set<int8_t>(a, i, static_cast<int8_t>(10));
  ::modules::bapel_core::arr::set<int8_t>(a, i, static_cast<int8_t>(10));
  std::array<int8_t, 10> r = a;
  return r;
}

}  // namespace modules::array::internal
