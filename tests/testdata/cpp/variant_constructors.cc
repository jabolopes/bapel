
#include "bapel/core.h"
#include "variant_constructors_private.h"

::Color make_red() { return ::inherents::Color::red(); }

::Color make_rgb(int32_t r, int32_t g, int32_t b) {
  return ::inherents::Color::rgb(r, g, b);
}

::MyOption<int64_t> make_none() {
  return ::inherents::MyOption<int64_t>::none();
}

::MyOption<int64_t> make_some(int64_t x) {
  return ::inherents::MyOption<int64_t>::some(x);
}

::ErrorCode make_error_code() { return ::inherents::ErrorCode::not_found(); }
