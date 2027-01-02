
#include "context3.h"

#include "bapel/core.h"

namespace modules::context3::internal {
std::monostate x() { return std::monostate(); }

}  // namespace modules::context3::internal
namespace modules::context3::internal {
int8_t y(int8_t x) { return x; }

}  // namespace modules::context3::internal
namespace modules::context3::internal {
int16_t z() {
  int16_t x = static_cast<int16_t>(0);
  return x;
}

}  // namespace modules::context3::internal
