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
#include "bapel/region.h"

namespace modules::let_infer {
int64_t test_let_infer();
}

namespace modules::let_infer::inherents {}
namespace inherents {
using namespace ::modules::let_infer::inherents;
}
