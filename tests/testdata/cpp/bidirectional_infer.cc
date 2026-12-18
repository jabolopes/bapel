
#include "bapel/core.h"
#include "bidirectional_infer_private.h"

namespace modules::bidirectional_infer {
::modules::bapel_core::Optional<int64_t> make_vec() {
  ::modules::bapel_core::Optional<int64_t> v =
      ::modules::bapel_core::inherents::Optional<int64_t>::none();
  return v;
}

}  // namespace modules::bidirectional_infer
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<int64_t, int32_t> make_ok_lit() {
  return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::ok(
      static_cast<int64_t>(42));
}

}  // namespace modules::bidirectional_infer
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<int64_t, int32_t> make_err_lit() {
  return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::err(
      static_cast<int32_t>(7));
}

}  // namespace modules::bidirectional_infer
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<::modules::bapel_core::Optional<int64_t>, int32_t>
make_ok_vec() {
  return ::modules::bapel_core::inherents::
      Result<::modules::bapel_core::Optional<int64_t>, int32_t>::ok(
          ::modules::bapel_core::inherents::Optional<int64_t>::none());
}

}  // namespace modules::bidirectional_infer
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<::modules::bidirectional_infer::Pair, int32_t>
make_ok_struct() {
  return ::modules::bapel_core::inherents::
      Result<::modules::bidirectional_infer::Pair, int32_t>::ok(
          {.x = static_cast<int64_t>(1), .y = static_cast<int64_t>(2)});
}

}  // namespace modules::bidirectional_infer
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<std::tuple<int64_t, int32_t>,
                              ::modules::bapel_core::String>
make_ok_tuple() {
  return ::modules::bapel_core::inherents::
      Result<std::tuple<int64_t, int32_t>, ::modules::bapel_core::String>::ok(
          std::make_tuple(static_cast<int64_t>(10), static_cast<int32_t>(20)));
}

}  // namespace modules::bidirectional_infer
namespace modules::bidirectional_infer {
::modules::bapel_core::Optional<int64_t> make_vec_annotated() {
  ::modules::bapel_core::Optional<int64_t> v =
      ::modules::bapel_core::inherents::Optional<int64_t>::none();
  return v;
}

}  // namespace modules::bidirectional_infer
namespace modules::bidirectional_infer {
::modules::bapel_core::Result<int64_t, int32_t> make_ok_lit_annotated() {
  return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::ok(
      static_cast<int64_t>(42));
}

}  // namespace modules::bidirectional_infer
