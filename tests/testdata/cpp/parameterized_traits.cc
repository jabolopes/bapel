
#include "parameterized_traits.h"

#include "bapel/core.h"

namespace modules::parameterized_traits::internal {
int8_t run(::modules::parameterized_traits::internal::Ptr<
           ::modules::parameterized_traits::internal::Vector<int8_t>>
               v) {
  return ::modules::parameterized_traits::traits::Indexable<
      ::modules::parameterized_traits::internal::Vector<int8_t>,
      int8_t>::get(v, static_cast<int64_t>(0));
}

}  // namespace modules::parameterized_traits::internal
