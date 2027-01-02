
#include "f_bounded_traits.h"

#include "bapel/core.h"

namespace modules::f_bounded_traits::internal {
bool run(int64_t a, int64_t b) {
  return (::modules::f_bounded_traits::internal::check_same<int64_t>(a, b)) &&
         ((a) < (b));
}

}  // namespace modules::f_bounded_traits::internal
namespace modules::f_bounded_traits::traits {
bool Same<int64_t, int64_t>::same(int64_t self, int64_t other) {
  return (self) == (other);
}

}  // namespace modules::f_bounded_traits::traits