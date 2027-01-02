
#include "loops.h"

#include "bapel/core.h"
#include "bapel/format.h"
#include "bapel/region.h"

namespace modules::loops::internal {
std::monostate testLoop() {
  int64_t i = static_cast<int64_t>(0);
  while (true) {
    if (lt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                           static_cast<int64_t>(10)))) {
      ::modules::bapel_format::print<int8_t>(static_cast<int8_t>(1));
      i = ::modules::bapel_core::traits::Numeric<int64_t>::add(
          i, static_cast<int64_t>(1));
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
    if (lt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n))) {
      i = ::modules::bapel_core::traits::Numeric<int64_t>::add(
          i, static_cast<int64_t>(1));
      if (eq_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                         ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                             static_cast<int64_t>(2)))) {
        continue;
        ;
      };
      if (eq_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                         ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                             static_cast<int64_t>(5)))) {
        break;
        ;
      };
      if (eq_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                         ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                             static_cast<int64_t>(9)))) {
        return static_cast<int64_t>(99);
        ;
      };
      sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(sum, i);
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
    if (lt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n))) {
      i = ::modules::bapel_core::traits::Numeric<int64_t>::add(
          i, static_cast<int64_t>(1));
      if (eq_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                         ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                             static_cast<int64_t>(2)))) {
        continue;
        ;
      };
      if (eq_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                         ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                             static_cast<int64_t>(5)))) {
        break;
        ;
      };
      if (eq_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                         ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                             static_cast<int64_t>(9)))) {
        return std::monostate();
        ;
      };
      ::modules::bapel_format::print<int8_t>(static_cast<int8_t>(1));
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
    if (gt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                           static_cast<int64_t>(0)))) {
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
    if (gt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                           static_cast<int64_t>(0)))) {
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
    if (gt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(n),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                           static_cast<int64_t>(0)))) {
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
    if (ge_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                       ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n))) {
      break;
      ;
    };
    i = ::modules::bapel_core::traits::Numeric<int64_t>::add(
        i, static_cast<int64_t>(1));
    std::monostate();
  };
  return i;
}

}  // namespace modules::loops::internal
namespace modules::loops::internal {
::modules::bapel_core::Result<bool, int64_t> checkStep(int64_t i) {
  if (lt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(i),
                     ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                         static_cast<int64_t>(5)))) {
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
      bool __bpl_hoist0;
      {
        ::modules::bapel_core::Result<bool, int64_t> __bpl_pat2 =
            ::modules::loops::internal::checkStep(i);
        {
          auto& __bpl_v0 = __bpl_pat2;
          if (__bpl_v0.index() == 0) {
            [[maybe_unused]] auto __bpl_tryv0 = std::get<0>(__bpl_v0);
            __bpl_hoist0 = __bpl_tryv0;
          } else if (__bpl_v0.index() == 1) {
            [[maybe_unused]] auto __bpl_trye1 = std::get<1>(__bpl_v0);
            return ::modules::bapel_core::inherents::Result<
                int64_t, int64_t>::err(__bpl_trye1);
            ;
          }
        };
      };
      if (__bpl_hoist0) {
        i = ::modules::bapel_core::traits::Numeric<int64_t>::add(
            i, static_cast<int64_t>(1));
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
      auto& __bpl_v1 = opt;
      if (__bpl_v1.index() == 1) {
        [[maybe_unused]] auto v = std::get<1>(__bpl_v1);
        {
          sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(sum, v);
          break;
          ;
        };
      } else if (__bpl_v1.index() == 0) {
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
