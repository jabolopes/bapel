#pragma once

#include "region_lattice.h"

std::monostate acceptGlobal(const ::Node* p);
std::monostate acceptAny(const ::Node* p);
std::monostate testCovariantPtr(const ::Node* sp, const ::Node* gp,
                                ::Node* gmp);
const ::Node* testNonEscapingReturn(const ::Node* gp);
int64_t testRegionPtrOps(const ::Node* rp, ::Node* rmp);
std::monostate acceptAny(const ::Node* p) { return std::monostate(); }

int64_t testRegionPtrOps(const ::Node* rp, ::Node* rmp) {
  if (!(::RegionPtr::is_set<::Node>(rp))) {
    return static_cast<int64_t>(0);
    ;
  };
  if (::RegionMutPtr::is_set<::Node>(rmp)) {
    ::RegionMutPtr::get<::Node>(rmp).val = static_cast<int64_t>(99);
  };
  return ::RegionPtr::get<::Node>(rp).val;
}
