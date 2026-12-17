
#include "structs_private.h"

::anonymous::__anonym_6676189813872021938 mkStruct1() {
  return {.x = static_cast<int8_t>(1), .y = static_cast<int16_t>(2)};
}

::anonymous::__anonym_6676189813872021938 mkStruct2() {
  return {.x = static_cast<int8_t>(1), .y = static_cast<int16_t>(2)};
}

::anonymous::__anonym_6676189813872021938 mkStruct3() {
  ::anonymous::__anonym_6676189813872021938 r1 = {.x = static_cast<int8_t>(0),
                                                  .y = static_cast<int16_t>(0)};
  ::anonymous::__anonym_6676189813872021938 r2 = {.x = static_cast<int8_t>(0),
                                                  .y = static_cast<int16_t>(0)};
  int8_t x = r1.x;
  int16_t y = r1.y;
  r1.x = static_cast<int8_t>(3);
  r1.y = static_cast<int16_t>(4);
  r1.x = static_cast<int8_t>(3);
  r1.y = static_cast<int16_t>(4);
  ::anonymous::__anonym_6676189813872021938 r = r1;
  return r;
}

int8_t getStruct1(::anonymous::__anonym_17929389288086054735 r) { return r.x; }

int16_t getStruct2(::anonymous::__anonym_6676189813872021938 r) { return r.y; }

::Point mkPoint1() {
  return {.x = static_cast<int8_t>(1), .y = static_cast<int16_t>(2)};
}

::Point mkPoint2() {
  return {.x = static_cast<int8_t>(1), .y = static_cast<int16_t>(2)};
}

::Point mkPoint3() {
  ::Point r1 = {.x = static_cast<int8_t>(0), .y = static_cast<int16_t>(0)};
  ::Point r2 = {.x = static_cast<int8_t>(0), .y = static_cast<int16_t>(0)};
  int8_t x = r1.x;
  int16_t y = r1.y;
  r1.x = static_cast<int8_t>(3);
  r1.y = static_cast<int16_t>(4);
  r1.x = static_cast<int8_t>(3);
  r1.y = static_cast<int16_t>(4);
  ::Point r = r1;
  return r;
}

int8_t getPoint1(::Point p) { return p.x; }

int16_t getPoint2(::Point p) { return p.y; }
