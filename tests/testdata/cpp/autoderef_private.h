#pragma once

#include "autoderef.h"

int64_t readField(::Ptr<::Point> p);
int64_t readNestedPtr(::Ptr<::Ptr<::Point>> pp);
int64_t readTupleElem(::Ptr<std::tuple<int64_t, bool>> t);
int64_t readChained(::Ptr<::Outer> o);
