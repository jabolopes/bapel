#pragma once

#include "region_scope.h"

int64_t readNode(const ::Node* p);
int64_t sumTwo(const ::Node* a, const ::Node* b);
int64_t readWithOffset(int64_t offset, const ::Node* p);
int64_t testRegionScope();
int64_t readNode(const ::Node* p) {
  if (!(::RegionPtr::is_set<::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return ::RegionPtr::get<::Node>(p).val;
}

int64_t sumTwo(const ::Node* a, const ::Node* b) {
  return (readNode(a)) + (readNode(b));
}

int64_t readWithOffset(int64_t offset, const ::Node* p) {
  if (!(::RegionPtr::is_set<::Node>(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  return (::RegionPtr::get<::Node>(p).val) + (offset);
}
