#pragma once

#include "structs.h"

#ifndef BAPEL_ANONYMOUS_6676189813872021938
#define BAPEL_ANONYMOUS_6676189813872021938
namespace anonymous {
struct __anonym_6676189813872021938 {
  int8_t x;
  int16_t y;
};
}  // namespace anonymous
#endif
#ifndef BAPEL_ANONYMOUS_17929389288086054735
#define BAPEL_ANONYMOUS_17929389288086054735
namespace anonymous {
struct __anonym_17929389288086054735 {
  int8_t x;
};
}  // namespace anonymous
#endif
namespace modules::structs::internal {
struct Point {
  int8_t x;
  int16_t y;
};
}  // namespace modules::structs::internal
namespace modules::structs::internal {
::anonymous::__anonym_6676189813872021938 mkStruct1();
}
namespace modules::structs::internal {
::anonymous::__anonym_6676189813872021938 mkStruct2();
}
namespace modules::structs::internal {
::anonymous::__anonym_6676189813872021938 mkStruct3();
}
namespace modules::structs::internal {
int8_t getStruct1(::anonymous::__anonym_17929389288086054735 r);
}
namespace modules::structs::internal {
int16_t getStruct2(::anonymous::__anonym_6676189813872021938 r);
}
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint1();
}
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint2();
}
namespace modules::structs::internal {
::modules::structs::internal::Point mkPoint3();
}
namespace modules::structs::internal {
int8_t getPoint1(::modules::structs::internal::Point p);
}
namespace modules::structs::internal {
int16_t getPoint2(::modules::structs::internal::Point p);
}
