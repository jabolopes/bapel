#pragma once

#include "autoderef.h"

namespace modules::autoderef::internal {
int64_t readField(::modules::bapel_core::Ptr<::modules::autoderef::Point> p);
}
namespace modules::autoderef::internal {
int64_t readNestedPtr(::modules::bapel_core::Ptr<
                      ::modules::bapel_core::Ptr<::modules::autoderef::Point>>
                          pp);
}
namespace modules::autoderef::internal {
int64_t readTupleElem(::modules::bapel_core::Ptr<std::tuple<int64_t, bool>> t);
}
namespace modules::autoderef::internal {
int64_t readChained(::modules::bapel_core::Ptr<::modules::autoderef::Outer> o);
}
