
#include "scoping_private.h"

int64_t nested_block_shadow() {
  int64_t x = static_cast<int64_t>(10);
  bool b;
  {
    bool x = true;
    b = x;
  };
  if (b) {
    return (x) + (static_cast<int64_t>(1));
  } else {
    return x;
  };
}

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

int64_t lambda_shadow() {
  int64_t x = static_cast<int64_t>(42);
  std::function<bool(bool)> f = [&](bool x) { return x; };
  if (f(true)) {
    return x;
  } else {
    return static_cast<int64_t>(0);
  };
}

int64_t match_arm_shadow(::Opt<bool> o) {
  int64_t v = static_cast<int64_t>(7);
  bool b;
  {
    const auto& __v_0 = o;
    switch (__v_0.index()) {
      case 0: {
        b = false;
        break;
      }
      case 1: {
        auto v = std::get<1>(__v_0);
        b = v;
        break;
      }
    }
  };
  if (b) {
    return v;
  } else {
    return static_cast<int64_t>(0);
  };
}
