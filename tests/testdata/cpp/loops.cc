
#include "bapel/core.h"
#include "loops_private.h"

std::monostate testLoop() {
  int64_t i = static_cast<int64_t>(0);
  while ((i) < (static_cast<int64_t>(10))) {
    ::core::print<int8_t>(static_cast<int8_t>(1));
    i = (i) + (static_cast<int64_t>(1));
  };
  return std::monostate();
}

int64_t testBreakContinueReturn(int64_t n) {
  int64_t i = static_cast<int64_t>(0);
  int64_t sum = static_cast<int64_t>(0);
  while ((i) < (n)) {
    i = (i) + (static_cast<int64_t>(1));
    if ((i) == (static_cast<int64_t>(2))) {
      continue;
      ;
    };
    if ((i) == (static_cast<int64_t>(5))) {
      break;
      ;
    };
    if ((i) == (static_cast<int64_t>(9))) {
      return static_cast<int64_t>(99);
      ;
    };
    sum = (sum) + (i);
  };
  return sum;
}

std::monostate testTailForLoop(int64_t n) {
  int64_t i = static_cast<int64_t>(0);
  while ((i) < (n)) {
    i = (i) + (static_cast<int64_t>(1));
    if ((i) == (static_cast<int64_t>(2))) {
      continue;
      ;
    };
    if ((i) == (static_cast<int64_t>(5))) {
      break;
      ;
    };
    if ((i) == (static_cast<int64_t>(9))) {
      return std::monostate();
      ;
    };
    ::core::print<int8_t>(static_cast<int8_t>(1));
  };
  return std::monostate();
}

std::monostate testTailForEndingWithReturn(int64_t n) {
  while ((n) > (static_cast<int64_t>(0))) {
    return std::monostate();
    ;
  };
  return std::monostate();
}

std::monostate testTailForEndingWithBreak(int64_t n) {
  while ((n) > (static_cast<int64_t>(0))) {
    break;
    ;
  };
  return std::monostate();
}

std::monostate testTailForEndingWithContinue(int64_t n) {
  while ((n) > (static_cast<int64_t>(0))) {
    continue;
    ;
  };
  return std::monostate();
}
