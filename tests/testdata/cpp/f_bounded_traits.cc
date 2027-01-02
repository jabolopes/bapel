
#include "f_bounded_traits.h"

#include "bapel/core.h"

namespace modules::f_bounded_traits::internal {
bool run(int64_t a, int64_t b) {
  return (::modules::f_bounded_traits::internal::check_same<int64_t>(a, b)) &&
         (lt_op<int64_t>(
             ::modules::bapel_core::inherents::Ptr<int64_t>::mk(a),
             ::modules::bapel_core::inherents::Ptr<int64_t>::mk(b)));
}

}  // namespace modules::f_bounded_traits::internal
namespace modules::f_bounded_traits::traits {
bool Same<int64_t, int64_t>::same(int64_t self, int64_t other) {
  return eq_op<int64_t>(
      ::modules::bapel_core::inherents::Ptr<int64_t>::mk(self),
      ::modules::bapel_core::inherents::Ptr<int64_t>::mk(other));
}

}  // namespace modules::f_bounded_traits::traits