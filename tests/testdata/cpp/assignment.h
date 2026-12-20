#pragma once

#include <array>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <optional>
#include <string>
#include <tuple>
#include <variant>
#include <vector>

#include "bapel/core.h"
#include "bapel/core_variant.h"

namespace modules::assignment {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::assignment
namespace modules::assignment {
struct Outer {
  ::modules::assignment::Point inner;
};
}  // namespace modules::assignment
namespace modules::assignment {
struct OuterPtr {
  ::modules::bapel_core::Ptr<::modules::assignment::Point> inner_ptr;
};
}  // namespace modules::assignment
namespace modules::assignment::internal {
int64_t assignPrimitive();
}
namespace modules::assignment::internal {
::modules::assignment::Point assignStructField();
}
namespace modules::assignment::internal {
::modules::assignment::Outer assignNestedField();
}
namespace modules::assignment::internal {
std::monostate assignThroughPtr(
    ::modules::bapel_core::Ptr<::modules::assignment::Point> p);
}
namespace modules::assignment::internal {
std::monostate assignChainedPtr(
    ::modules::bapel_core::Ptr<::modules::assignment::OuterPtr> o);
}
namespace modules::assignment::internal {
std::monostate assignDerefPtr(::modules::bapel_core::Ptr<int64_t> q);
}
namespace modules::assignment::internal {
std::tuple<int64_t, bool> assignTupleElem();
}
namespace modules::assignment::internal {
int64_t assignTupleDestructure();
}
namespace modules::assignment::internal {
::modules::bapel_core::Result<int64_t, int32_t> assignVariant();
}
namespace modules::assignment::internal {
::modules::bapel_core::Result<int64_t, int32_t> getVal();
}
namespace modules::assignment::internal {
::modules::bapel_core::Result<std::monostate, int32_t> assignHoistedRhs(
    ::modules::bapel_core::Ptr<::modules::assignment::Point> p, bool cond);
}
