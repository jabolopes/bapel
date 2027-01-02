
#include "tuple.h"

#include "bapel/core.h"

namespace modules::tuple::internal {
std::tuple<int8_t, int16_t> mkTuple1() {
  return std::make_tuple(static_cast<int8_t>(1), static_cast<int16_t>(2));
}

}  // namespace modules::tuple::internal
namespace modules::tuple::internal {
std::tuple<int8_t, int16_t> mkTuple2() {
  return std::make_tuple(static_cast<int8_t>(1), static_cast<int16_t>(2));
}

}  // namespace modules::tuple::internal
namespace modules::tuple::internal {
std::tuple<int8_t, int16_t> mkTuple3() {
  std::tuple<int8_t, int16_t> r1 =
      std::make_tuple(static_cast<int8_t>(1), static_cast<int16_t>(2));
  std::tuple<int8_t, int16_t> r2 =
      std::make_tuple(static_cast<int8_t>(1), static_cast<int16_t>(2));
  int8_t x = std::get<0>(r1);
  int16_t y = std::get<1>(r1);
  std::get<0>(r1) = static_cast<int8_t>(3);
  std::get<1>(r1) = static_cast<int16_t>(4);
  std::tuple<int8_t, int16_t> r = r1;
  return r1;
}

}  // namespace modules::tuple::internal
namespace modules::tuple::internal {
::modules::tuple::internal::Point mkPoint1() {
  return std::make_tuple(static_cast<int8_t>(1), static_cast<int16_t>(2));
}

}  // namespace modules::tuple::internal
namespace modules::tuple::internal {
::modules::tuple::internal::Point mkPoint2() {
  return std::make_tuple(static_cast<int8_t>(1), static_cast<int16_t>(2));
}

}  // namespace modules::tuple::internal
namespace modules::tuple::internal {
::modules::tuple::internal::Point mkPoint3() {
  ::modules::tuple::internal::Point r1 =
      std::make_tuple(static_cast<int8_t>(1), static_cast<int16_t>(2));
  ::modules::tuple::internal::Point r2 =
      std::make_tuple(static_cast<int8_t>(1), static_cast<int16_t>(2));
  int8_t x = std::get<0>(r1);
  int16_t y = std::get<1>(r1);
  std::get<0>(r1) = static_cast<int8_t>(3);
  std::get<1>(r1) = static_cast<int16_t>(4);
  ::modules::tuple::internal::Point r = r1;
  return r1;
}

}  // namespace modules::tuple::internal
