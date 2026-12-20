
#include "context1.h"

#include "bapel/core.h"

namespace modules::context1::internal {
std::monostate print() { return std::monostate(); }

}  // namespace modules::context1::internal
namespace modules::context1::internal {
std::monostate callPrint() { return ::modules::context1::internal::print(); }

}  // namespace modules::context1::internal
