#pragma once

#include "region_ops.h"

int64_t readNode(const ::Node* p);
int64_t testRegionAllocAndDefer();
int64_t readNode(const ::Node* p) {
  if (!(::RegionPtr::is_set<::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return ::RegionPtr::get<::Node>(p).val;
}
