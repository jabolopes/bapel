
#include "bapel/core.h"
#include "context1_private.h"

namespace modules::context1::internal {
namespace core {
std::monostate print() { return std::monostate(); }

}  // namespace core
}  // namespace modules::context1::internal
namespace modules::context1::internal {
std::monostate callPrint() {
  return ::modules::context1::internal::core::print();
}

}  // namespace modules::context1::internal
