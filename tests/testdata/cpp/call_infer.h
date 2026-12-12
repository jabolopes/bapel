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
#include "bapel/stl.h"

::Optional<int64_t> test_opt(bool flag);
::Result<int64_t, int64_t> test_res(bool flag);
std::tuple<::Optional<int64_t>, int64_t> test_tuple(bool flag);
int64_t test_collections();
