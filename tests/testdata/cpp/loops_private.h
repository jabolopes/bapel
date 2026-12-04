#pragma once

#include "loops.h"

std::monostate testLoop();
int64_t testBreakContinueReturn(int64_t n);
std::monostate testTailForLoop(int64_t n);
std::monostate testTailForEndingWithReturn(int64_t n);
std::monostate testTailForEndingWithBreak(int64_t n);
std::monostate testTailForEndingWithContinue(int64_t n);
