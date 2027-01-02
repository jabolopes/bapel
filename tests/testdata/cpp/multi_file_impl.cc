
#include "multi_file_impl.h"

#include "bapel/core.h"

namespace modules::multi_file_impl {
int64_t test_counter() {
  ::modules::multi_file_impl::Counter c =
      ::modules::multi_file_impl::inherents::Counter::mk(
          static_cast<int64_t>(10));
  return ::modules::multi_file_impl::inherents::Counter::add(
      ::modules::bapel_core::inherents::Ptr<
          ::modules::multi_file_impl::Counter>::mk(c),
      static_cast<int64_t>(5));
}

}  // namespace modules::multi_file_impl
namespace modules::multi_file_impl::inherents {
::modules::multi_file_impl::Counter Counter::mk(int64_t v) {
  return {.val = v};
}

int64_t Counter::get(
    ::modules::bapel_core::Ptr<::modules::multi_file_impl::Counter> self) {
  return ::modules::bapel_core::inherents::Ptr<
             ::modules::multi_file_impl::Counter>::get(self)
      .val;
}

int64_t Counter::add(
    ::modules::bapel_core::Ptr<::modules::multi_file_impl::Counter> self,
    int64_t n) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::multi_file_impl::inherents::Counter::get(self), n);
}

}  // namespace modules::multi_file_impl::inherents