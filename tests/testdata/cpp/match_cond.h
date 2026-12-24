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

namespace modules::match_cond {
int64_t classify(::modules::bapel_core::Optional<int64_t> a,
                 ::modules::bapel_core::Optional<int64_t> b, int64_t c);
}
namespace modules::match_cond {
std::monostate update_first(
    ::modules::bapel_core::Ptr<::modules::bapel_core::Optional<int64_t>> a,
    ::modules::bapel_core::Ptr<::modules::bapel_core::Optional<int64_t>> b);
}
