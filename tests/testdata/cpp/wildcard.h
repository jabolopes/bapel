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

namespace modules::wildcard {
::modules::bapel_core::Result<int64_t, int32_t> make_ok(int64_t x);
}
namespace modules::wildcard {
int64_t multiple_wildcards(int64_t x);
}
namespace modules::wildcard {
::modules::bapel_core::Result<int64_t, int32_t> wildcard_with_try(int64_t x);
}

namespace modules::wildcard::inherents {}
namespace inherents {
using namespace ::modules::wildcard::inherents;
}
