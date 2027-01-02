
#include "structs.h"

#include "bapel/core.h"

namespace modules::structs::internal {
::modules::structs::internal::Point mkStruct1() {
  return ::modules::structs::internal::Point{.x = static_cast<int8_t>(1),
                                             .y = static_cast<int16_t>(2)};
}

}  // namespace modules::structs::internal
namespace modules::structs::internal {
::modules::structs::internal::Point mkStruct2() {
  return ::modules::structs::internal::Point{.x = static_cast<int8_t>(1),
                                             .y = static_cast<int16_t>(2)};
}

}  // namespace modules::structs::internal
namespace modules::structs::internal {
::modules::structs::internal::Point mkStruct3() {
  ::modules::structs::internal::Point r1 = {.x = static_cast<int8_t>(0),
                                            .y = static_cast<int16_t>(0)};
  ::modules::structs::internal::Point r2 = {.x = static_cast<int8_t>(0),
                                            .y = static_cast<int16_t>(0)};
  int8_t x = r1.x;
  int16_t y = r1.y;
  r1.x = static_cast<int8_t>(3);
  r1.y = static_cast<int16_t>(4);
  r1.x = static_cast<int8_t>(3);
  r1.y = static_cast<int16_t>(4);
  ::modules::structs::internal::Point r = r1;
  return r;
}

}  // namespace modules::structs::internal
namespace modules::structs::internal {
int8_t getStruct1(::modules::structs::internal::Single r) { return r.x; }

}  // namespace modules::structs::internal
namespace modules::structs::internal {
int16_t getStruct2(::modules::structs::internal::Point r) { return r.y; }

}  // namespace modules::structs::internal
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint1() {
  return {.x = static_cast<int8_t>(1), .y = static_cast<int16_t>(2)};
}

}  // namespace modules::structs::internal
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint2() {
  return {.x = static_cast<int8_t>(1), .y = static_cast<int16_t>(2)};
}

}  // namespace modules::structs::internal
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint3() {
  ::modules::structs::internal::Point r1 = {.x = static_cast<int8_t>(0),
                                            .y = static_cast<int16_t>(0)};
  ::modules::structs::internal::Point r2 = {.x = static_cast<int8_t>(0),
                                            .y = static_cast<int16_t>(0)};
  int8_t x = r1.x;
  int16_t y = r1.y;
  r1.x = static_cast<int8_t>(3);
  r1.y = static_cast<int16_t>(4);
  r1.x = static_cast<int8_t>(3);
  r1.y = static_cast<int16_t>(4);
  ::modules::structs::internal::Point r = r1;
  return r;
}

}  // namespace modules::structs::internal
namespace modules::structs::internal {
int8_t getPoint1(::modules::structs::internal::Point p) { return p.x; }

}  // namespace modules::structs::internal
namespace modules::structs::internal {
int16_t getPoint2(::modules::structs::internal::Point p) { return p.y; }

}  // namespace modules::structs::internal
