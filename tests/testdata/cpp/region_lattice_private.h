#pragma once

#include "region_lattice.h"

std::monostate acceptGlobal(const ::Node* p);
std::monostate acceptAny(const ::Node* p);
std::monostate testCovariantPtr(const ::Node* sp, const ::Node* gp,
                                ::Node* gmp);
const ::Node* testNonEscapingReturn(const ::Node* gp);
int64_t testRegionPtrOps(const ::Node* rp, ::Node* rmp);
std::monostate testRegionJoin(bool cond, const ::Node* sp, const ::Node* gp,
                              ::Node* gmp);
