
#include "bapel/core.h"
#include "polymorphism_private.h"

namespace modules::polymorphism::internal {
std::monostate callPolymorphic() {
  return ::modules::bapel_core::core::print<int8_t>(static_cast<int8_t>(1));
}

}  // namespace modules::polymorphism::internal
namespace modules::polymorphism::internal {
std::monostate functionSubtyping() {
  std::function<int8_t(int8_t)> id2 =
      ::modules::polymorphism::internal::id<int8_t>;
  return std::monostate();
}

}  // namespace modules::polymorphism::internal
