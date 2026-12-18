#pragma once

#include "call_infer.h"

namespace modules::call_infer::internal {
struct Holder {
  ::modules::bapel_collections::Vec<int64_t> items;
  ::modules::bapel_core::Optional<int64_t> opt;
};
}  // namespace modules::call_infer::internal
