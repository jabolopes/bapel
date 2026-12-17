#pragma once

#include "loops.h"

namespace modules::loops::internal {
std::monostate testLoop();
}
namespace modules::loops::internal {
int64_t testBreakContinueReturn(int64_t n);
}
namespace modules::loops::internal {
std::monostate testTailForLoop(int64_t n);
}
namespace modules::loops::internal {
std::monostate testTailForEndingWithReturn(int64_t n);
}
namespace modules::loops::internal {
std::monostate testTailForEndingWithBreak(int64_t n);
}
namespace modules::loops::internal {
std::monostate testTailForEndingWithContinue(int64_t n);
}
namespace modules::loops::internal {
int64_t testInfiniteLoop(int64_t n);
}
namespace modules::loops::internal {
::modules::bapel_core::Result<bool, int64_t> checkStep(int64_t i);
}
namespace modules::loops::internal {
::modules::bapel_core::Result<int64_t, int64_t> testTryInForCondition();
}
namespace modules::loops::internal {
int64_t testBreakInMatch(::modules::bapel_core::Optional<int64_t> opt);
}
