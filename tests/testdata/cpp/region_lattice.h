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

namespace modules::region_lattice {
struct Node {
  int64_t val;
};
}  // namespace modules::region_lattice
namespace modules::region_lattice::internal {
std::monostate acceptGlobal(const ::modules::region_lattice::Node* p);
}
namespace modules::region_lattice::internal {
std::monostate acceptAny(const ::modules::region_lattice::Node* p);
}
namespace modules::region_lattice::internal {
std::monostate testCovariantPtr(const ::modules::region_lattice::Node* sp,
                                const ::modules::region_lattice::Node* gp,
                                ::modules::region_lattice::Node* gmp);
}
namespace modules::region_lattice::internal {
const ::modules::region_lattice::Node* testNonEscapingReturn(
    const ::modules::region_lattice::Node* gp);
}
namespace modules::region_lattice::internal {
int64_t testRegionPtrOps(const ::modules::region_lattice::Node* rp,
                         ::modules::region_lattice::Node* rmp);
}
namespace modules::region_lattice::internal {
std::monostate testRegionJoin(bool cond,
                              const ::modules::region_lattice::Node* sp,
                              const ::modules::region_lattice::Node* gp,
                              ::modules::region_lattice::Node* gmp);
}
namespace modules::region_lattice::internal {
int64_t acceptSlice(::modules::bapel_collections::Slice<int64_t> s);
}
namespace modules::region_lattice::internal {
int64_t acceptStr(::modules::bapel_core::String s);
}
namespace modules::region_lattice::internal {
int64_t testCovariantSliceAndString(
    bool cond, ::modules::bapel_collections::Slice<int64_t> gs,
    ::modules::bapel_core::String gstr);
}
