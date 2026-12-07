#pragma once

#include "assignment.h"

int64_t assignPrimitive();
::Point assignStructField();
::Outer assignNestedField();
std::monostate assignThroughPtr(::Ptr<::Point> p);
std::monostate assignChainedPtr(::Ptr<::OuterPtr> o);
std::monostate assignDerefPtr(::Ptr<int64_t> q);
std::tuple<int64_t, bool> assignTupleElem();
int64_t assignTupleDestructure();
::Result<int64_t, int32_t> assignVariant();
::Result<int64_t, int32_t> getVal();
::Result<std::monostate, int32_t> assignHoistedRhs(::Ptr<::Point> p, bool cond);
