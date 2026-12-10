
#include "bapel/core.h"
#include "bapel/stl.h"
#include "bidirectional_infer_private.h"

::stl::vector<int64_t> make_vec() {
  ::stl::vector<int64_t> v = ::stl::inherents::vector<int64_t>::mk();
  return v;
}

::Result<int64_t, int32_t> make_ok_lit() {
  return ::inherents::Result<int64_t, int32_t>::ok(static_cast<int64_t>(42));
}

::Result<int64_t, int32_t> make_err_lit() {
  return ::inherents::Result<int64_t, int32_t>::err(static_cast<int32_t>(7));
}

::Result<::stl::vector<int64_t>, int32_t> make_ok_vec() {
  return ::inherents::Result<::stl::vector<int64_t>, int32_t>::ok(
      ::stl::inherents::vector<int64_t>::mk());
}

::Result<::Pair, int32_t> make_ok_struct() {
  return ::inherents::Result<::Pair, int32_t>::ok(
      {.x = static_cast<int64_t>(1), .y = static_cast<int64_t>(2)});
}

::Result<std::tuple<int64_t, int32_t>, ::stl::string> make_ok_tuple() {
  return ::inherents::Result<std::tuple<int64_t, int32_t>, ::stl::string>::ok(
      std::make_tuple(static_cast<int64_t>(10), static_cast<int32_t>(20)));
}

::stl::vector<int64_t> make_vec_annotated() {
  ::stl::vector<int64_t> v = ::stl::inherents::vector<int64_t>::mk();
  return v;
}

::Result<int64_t, int32_t> make_ok_lit_annotated() {
  return ::inherents::Result<int64_t, int32_t>::ok(static_cast<int64_t>(42));
}
