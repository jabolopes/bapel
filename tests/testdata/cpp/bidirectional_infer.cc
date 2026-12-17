
#include "bapel/core.h"
#include "bidirectional_infer_private.h"

::Optional<int64_t> make_vec() {
  ::Optional<int64_t> v = ::inherents::Optional<int64_t>::none();
  return v;
}

::Result<int64_t, int32_t> make_ok_lit() {
  return ::inherents::Result<int64_t, int32_t>::ok(static_cast<int64_t>(42));
}

::Result<int64_t, int32_t> make_err_lit() {
  return ::inherents::Result<int64_t, int32_t>::err(static_cast<int32_t>(7));
}

::Result<::Optional<int64_t>, int32_t> make_ok_vec() {
  return ::inherents::Result<::Optional<int64_t>, int32_t>::ok(
      ::inherents::Optional<int64_t>::none());
}

::Result<::Pair, int32_t> make_ok_struct() {
  return ::inherents::Result<::Pair, int32_t>::ok(
      {.x = static_cast<int64_t>(1), .y = static_cast<int64_t>(2)});
}

::Result<std::tuple<int64_t, int32_t>, ::String> make_ok_tuple() {
  return ::inherents::Result<std::tuple<int64_t, int32_t>, ::String>::ok(
      std::make_tuple(static_cast<int64_t>(10), static_cast<int32_t>(20)));
}

::Optional<int64_t> make_vec_annotated() {
  ::Optional<int64_t> v = ::inherents::Optional<int64_t>::none();
  return v;
}

::Result<int64_t, int32_t> make_ok_lit_annotated() {
  return ::inherents::Result<int64_t, int32_t>::ok(static_cast<int64_t>(42));
}
