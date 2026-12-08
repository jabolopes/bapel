#pragma once

#include "region_scope.h"

int64_t readNode(const ::Node* p);
int64_t sumTwo(const ::Node* a, const ::Node* b);
::Node* makeNode(bapel::Region* reg, int64_t v);
int64_t readWithOffset(int64_t offset, const ::Node* p);
int64_t testRegionScope();
