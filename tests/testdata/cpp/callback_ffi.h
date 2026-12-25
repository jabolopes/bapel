#pragma once

#include <array>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <optional>
#include <string>
#include <tuple>
#include <variant>
#include <vector>

#include "bapel/core.h"
#include "bapel/core_variant.h"

namespace modules::callback_ffi::internal {
int64_t invoke0(std::function<int64_t()> cb);
}
namespace modules::callback_ffi::internal {
int64_t invoke1(std::function<int64_t(int64_t)> cb, int64_t a);
}
namespace modules::callback_ffi::internal {
int64_t invoke2(std::function<int64_t(int64_t, int64_t)> cb, int64_t a,
                int64_t b);
}
namespace modules::callback_ffi::internal {
int64_t add_pair(int64_t x, int64_t y);
}
namespace modules::callback_ffi::internal {
int64_t zero_fn();
}
namespace modules::callback_ffi {
int64_t test_callbacks();
}
