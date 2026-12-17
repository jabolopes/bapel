#pragma once

#include "region_ops.h"

namespace modules::region_ops::internal {
int64_t readNode(const ::modules::region_ops::Node* p);
}
namespace modules::region_ops::internal {
int64_t testRegionAllocAndDefer();
}
