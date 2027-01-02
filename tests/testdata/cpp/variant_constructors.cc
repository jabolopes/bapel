
#include "variant_constructors.h"

#include "bapel/core.h"
#include "bapel/error.h"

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
::modules::bapel_error::ErrorCode make_error_code() {
  return ::modules::bapel_error::inherents::ErrorCode::not_found();
}

}  // namespace modules::variant_constructors
namespace modules::variant_constructors::inherents {
::modules::variant_constructors::Color Color::red() {
  return ::modules::variant_constructors::Color(std::in_place_index<0>,
                                                std::monostate());
}

::modules::variant_constructors::Color Color::green() {
  return ::modules::variant_constructors::Color(std::in_place_index<1>,
                                                std::monostate());
}

::modules::variant_constructors::Color Color::rgb(int32_t v0, int32_t v1,
                                                  int32_t v2) {
  return ::modules::variant_constructors::Color(std::in_place_index<2>,
                                                std::make_tuple(v0, v1, v2));
}

}  // namespace modules::variant_constructors::inherents