
#include "bapel/core.h"
#include "variant_constructors_private.h"

namespace modules::variant_constructors {
::modules::variant_constructors::Color make_red() {
  return ::modules::variant_constructors::inherents::Color::red();
}

}  // namespace modules::variant_constructors
namespace modules::variant_constructors {
::modules::variant_constructors::Color make_rgb(int32_t r, int32_t g,
                                                int32_t b) {
  return ::modules::variant_constructors::inherents::Color::rgb(r, g, b);
}

}  // namespace modules::variant_constructors
namespace modules::variant_constructors {
::modules::variant_constructors::MyOption<int64_t> make_none() {
  return ::modules::variant_constructors::inherents::MyOption<int64_t>::none();
}

}  // namespace modules::variant_constructors
namespace modules::variant_constructors {
::modules::variant_constructors::MyOption<int64_t> make_some(int64_t x) {
  return ::modules::variant_constructors::inherents::MyOption<int64_t>::some(x);
}

}  // namespace modules::variant_constructors
namespace modules::variant_constructors {
::modules::bapel_core::ErrorCode make_error_code() {
  return ::modules::bapel_core::inherents::ErrorCode::not_found();
}

}  // namespace modules::variant_constructors
