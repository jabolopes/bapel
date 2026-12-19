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

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/core_variant.h"
#include "bapel/region.h"

namespace modules::block_semicolon {
std::monostate push_one(
    ::modules::bapel_core::Ptr<::modules::bapel_collections::Vec<int64_t>> v,
    int64_t x);
}
namespace modules::block_semicolon {
std::monostate let_only();
}
namespace modules::block_semicolon {
int64_t test_blocks(bool flag);
}
