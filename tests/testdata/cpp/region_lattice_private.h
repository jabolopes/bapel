#pragma once

#include "region_lattice.h"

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
int64_t acceptSlice(::modules::bapel_region::Slice<int64_t> s);
}
namespace modules::region_lattice::internal {
int64_t acceptStr(::String s);
}
namespace modules::region_lattice::internal {
int64_t testCovariantSliceAndString(bool cond,
                                    ::modules::bapel_region::Slice<int64_t> gs,
                                    ::String gstr);
}
