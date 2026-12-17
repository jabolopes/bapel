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

namespace modules::bidirectional_infer {
struct Pair {
  int64_t x;
  int64_t y;
};
}  // namespace modules::bidirectional_infer
namespace modules::bidirectional_infer {
::modules::bapel_core::Optional<int64_t> make_vec();
}
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<int64_t, int32_t> make_ok_lit();
}
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<int64_t, int32_t> make_err_lit();
}
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<::modules::bapel_core::Optional<int64_t>, int32_t>
make_ok_vec();
}
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<::modules::bidirectional_infer::Pair, int32_t>
make_ok_struct();
}
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<std::tuple<int64_t, int32_t>, ::String>
make_ok_tuple();
}
namespace modules::bidirectional_infer {
::modules::bapel_core::Optional<int64_t> make_vec_annotated();
}
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<int64_t, int32_t> make_ok_lit_annotated();
}

namespace modules::bidirectional_infer::inherents {}
namespace inherents {
using namespace ::modules::bidirectional_infer::inherents;
}
