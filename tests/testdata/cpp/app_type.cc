
#include "app_type.h"

#include "bapel/core.h"

namespace modules::app_type::internal {
std::monostate typeApplicativeConst() {
  static_cast<int8_t>(1);
  return std::monostate();
}

}  // namespace modules::app_type::internal
