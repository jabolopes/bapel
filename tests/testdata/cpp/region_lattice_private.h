#pragma once

#include "region_lattice.h"

std::monostate acceptGlobal(const ::Node* p);
std::monostate acceptAny(const ::Node* p);
std::monostate testCovariantPtr(const ::Node* sp, const ::Node* gp,
                                ::Node* gmp);
const ::Node* testNonEscapingReturn(const ::Node* gp);
std::monostate acceptAny(const ::Node* p) { return std::monostate(); }
