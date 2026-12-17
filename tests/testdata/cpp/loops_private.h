#pragma once

#include "loops.h"

std::monostate testLoop();
int64_t testBreakContinueReturn(int64_t n);
std::monostate testTailForLoop(int64_t n);
std::monostate testTailForEndingWithReturn(int64_t n);
std::monostate testTailForEndingWithBreak(int64_t n);
std::monostate testTailForEndingWithContinue(int64_t n);
int64_t testInfiniteLoop(int64_t n);
::Result<bool, int64_t> checkStep(int64_t i);
::Result<int64_t, int64_t> testTryInForCondition();
int64_t testBreakInMatch(::Optional<int64_t> opt);
