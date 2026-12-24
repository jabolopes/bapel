
#include "loops.h"

#include "bapel/core.h"

namespace modules::loops::internal {
std::monostate testLoop() {
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    if ((i) < (static_cast<int64_t>(10))) {
      ::modules::bapel_core::print<int8_t>(static_cast<int8_t>(1));
      i = (i) + (static_cast<int64_t>(1));
    } else {
      break;
      ;
    };
  };
  return std::monostate();
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
int64_t testBreakContinueReturn(int64_t n) {
  int64_t i = static_cast<int64_t>(0);
  int64_t sum = static_cast<int64_t>(0);
  while (true) {
    if ((i) < (n)) {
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
      std::monostate();
    } else {
      break;
      ;
    };
  };
  return sum;
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
std::monostate testTailForLoop(int64_t n) {
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    if ((i) < (n)) {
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
      ::modules::bapel_core::print<int8_t>(static_cast<int8_t>(1));
      std::monostate();
    } else {
      break;
      ;
    };
  };
  return std::monostate();
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
std::monostate testTailForEndingWithReturn(int64_t n) {
  while (true) {
    if ((n) > (static_cast<int64_t>(0))) {
      return std::monostate();
      ;
    } else {
      break;
      ;
    };
  };
  return std::monostate();
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
std::monostate testTailForEndingWithBreak(int64_t n) {
  while (true) {
    if ((n) > (static_cast<int64_t>(0))) {
      break;
      ;
    } else {
      break;
      ;
    };
  };
  return std::monostate();
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
std::monostate testTailForEndingWithContinue(int64_t n) {
  while (true) {
    if ((n) > (static_cast<int64_t>(0))) {
      continue;
      ;
    } else {
      break;
      ;
    };
  };
  return std::monostate();
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
int64_t testInfiniteLoop(int64_t n) {
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    if ((i) >= (n)) {
      break;
      ;
    };
    i = (i) + (static_cast<int64_t>(1));
    std::monostate();
  };
  return i;
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
::modules::bapel_core::Result<bool, int64_t> checkStep(int64_t i) {
  if ((i) < (static_cast<int64_t>(5))) {
    return ::modules::bapel_core::inherents::Result<bool, int64_t>::ok(true);
  } else {
    return ::modules::bapel_core::inherents::Result<bool, int64_t>::ok(false);
  };
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
::modules::bapel_core::Result<int64_t, int64_t> testTryInForCondition() {
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    {
      bool __hoist_0;
      {
        ::modules::bapel_core::Result<bool, int64_t> __pat_0 =
            ::modules::loops::internal::checkStep(i);
        {
          auto& __v_0 = __pat_0;
          if (__v_0.index() == 0) {
            [[maybe_unused]] auto __try_v = std::get<0>(__v_0);
            __hoist_0 = __try_v;
          } else if (__v_0.index() == 1) {
            [[maybe_unused]] auto __try_e = std::get<1>(__v_0);
            return ::modules::bapel_core::inherents::Result<
                int64_t, int64_t>::err(__try_e);
            ;
          }
        };
      };
      if (__hoist_0) {
        i = (i) + (static_cast<int64_t>(1));
        std::monostate();
      } else {
        break;
        ;
      };
    };
  };
  return ::modules::bapel_core::inherents::Result<int64_t, int64_t>::ok(i);
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
int64_t testBreakInMatch(::modules::bapel_core::Optional<int64_t> opt) {
  int64_t sum = static_cast<int64_t>(0);
  while (true) {
    {
      auto& __v_1 = opt;
      if (__v_1.index() == 1) {
        [[maybe_unused]] auto v = std::get<1>(__v_1);
        {
          sum = (sum) + (v);
          break;
          ;
        };
      } else if (__v_1.index() == 0) {
        {
          break;
          ;
        };
      }
    };
  };
  return sum;
}

}  // namespace modules::loops::internal
