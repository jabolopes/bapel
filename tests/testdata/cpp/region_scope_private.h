#pragma once

#include "region_scope.h"

namespace modules::region_scope::internal {
int64_t readNode(const ::modules::region_scope::Node* p);
}
namespace modules::region_scope::internal {
int64_t sumTwo(const ::modules::region_scope::Node* a,
               const ::modules::region_scope::Node* b);
}
namespace modules::region_scope::internal {
::modules::region_scope::Node* makeNode(bapel::Region* reg, int64_t v);
}
namespace modules::region_scope::internal {
int64_t readWithOffset(int64_t offset, const ::modules::region_scope::Node* p);
}
namespace modules::region_scope::internal {
int64_t testRegionScope();
}
