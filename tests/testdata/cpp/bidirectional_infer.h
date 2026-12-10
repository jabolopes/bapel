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
#include "bapel/stl.h"

struct Pair {
  int64_t x;
  int64_t y;
};
::stl::vector<int64_t> make_vec();
::Result<int64_t, int32_t> make_ok_lit();
::Result<int64_t, int32_t> make_err_lit();
::Result<::stl::vector<int64_t>, int32_t> make_ok_vec();
::Result<::Pair, int32_t> make_ok_struct();
::Result<std::tuple<int64_t, int32_t>, ::stl::string> make_ok_tuple();
::stl::vector<int64_t> make_vec_annotated();
::Result<int64_t, int32_t> make_ok_lit_annotated();
