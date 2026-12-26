
#include "callback_ffi.h"

#include "bapel/core.h"

namespace modules::callback_ffi::internal {
int64_t invoke0(std::function<int64_t()> cb) { return cb(); }

}  // namespace modules::callback_ffi::internal
namespace modules::callback_ffi::internal {
int64_t invoke1(std::function<int64_t(int64_t)> cb, int64_t a) { return cb(a); }

}  // namespace modules::callback_ffi::internal
namespace modules::callback_ffi::internal {
int64_t invoke2(std::function<int64_t(int64_t, int64_t)> cb, int64_t a,
                int64_t b) {
  return cb(a, b);
}

}  // namespace modules::callback_ffi::internal
namespace modules::callback_ffi::internal {
int64_t add_pair(int64_t x, int64_t y) { return (x) + (y); }

}  // namespace modules::callback_ffi::internal
namespace modules::callback_ffi::internal {
int64_t zero_fn() { return static_cast<int64_t>(42); }

}  // namespace modules::callback_ffi::internal
namespace modules::callback_ffi {
int64_t test_callbacks() {
  int64_t r0 = ::modules::callback_ffi::internal::invoke0(
      ::modules::callback_ffi::internal::zero_fn);
  int64_t r1 = ::modules::callback_ffi::internal::invoke0(
      [=]() mutable { return static_cast<int64_t>(10); });
  int64_t r2 = ::modules::callback_ffi::internal::invoke2(
      ::modules::callback_ffi::internal::add_pair, static_cast<int64_t>(3),
      static_cast<int64_t>(4));
  int64_t r3 = ::modules::callback_ffi::internal::invoke1(
      [=](int64_t x) mutable { return (x) * (static_cast<int64_t>(2)); },
      static_cast<int64_t>(5));
  return (((r0) + (r1)) + (r2)) + (r3);
}

}  // namespace modules::callback_ffi
