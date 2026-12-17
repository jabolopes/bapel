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

#include "bapel/core_variant.h"
#include "tests/testdata/in/ptr.h"
#include "tests/testdata/in/vector.h"

namespace modules::parameterized_traits {
using ::vector_get;
}
namespace traits {
template <typename Self, typename elem>
struct Indexable;
}
namespace modules::parameterized_traits {}
using namespace ::modules::parameterized_traits;
