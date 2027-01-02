
#include "scoping.h"

#include "bapel/core.h"

namespace modules::scoping {
int64_t nested_block_shadow() {
  int64_t x = static_cast<int64_t>(10);
  bool b;
  {
    bool x = true;
    b = x;
  };
  if (b) {
    return ::modules::bapel_core::traits::Numeric<int64_t>::add(
        x, static_cast<int64_t>(1));
  } else {
    return x;
  };
}

}  // namespace modules::scoping
namespace modules::scoping {
int64_t sibling_blocks() {
  int64_t a;
  {
    int64_t y = static_cast<int64_t>(5);
    a = y;
  };
  bool b;
  {
    bool y = true;
    b = y;
  };
  if (b) {
    return a;
  } else {
    return static_cast<int64_t>(0);
  };
}

}  // namespace modules::scoping
namespace modules::scoping {
int64_t lambda_shadow() {
  int64_t x = static_cast<int64_t>(42);
  std::function<bool(bool)> f = [](bool x) { return x; };
  if (f(true)) {
    return x;
  } else {
    return static_cast<int64_t>(0);
  };
}

}  // namespace modules::scoping
namespace modules::scoping {
int64_t match_arm_shadow(::modules::scoping::Opt<bool> o) {
  int64_t v = static_cast<int64_t>(7);
  bool b;
  {
    auto& __bpl_v0 = o;
    if (__bpl_v0.index() == 0) {
      b = false;
    } else if (__bpl_v0.index() == 1) {
      [[maybe_unused]] auto v = std::get<1>(__bpl_v0);
      b = v;
    }
  };
  if (b) {
    return v;
  } else {
    return static_cast<int64_t>(0);
  };
}

}  // namespace modules::scoping
