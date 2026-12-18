#pragma once

#include "parameterized_traits.h"

namespace modules::parameterized_traits::internal {
using ::Ptr;
}
namespace modules::parameterized_traits::internal {
using ::Vector;
}
namespace modules::parameterized_traits::internal {
int8_t run(::modules::parameterized_traits::internal::Ptr<
           ::modules::parameterized_traits::internal::Vector<int8_t>>
               v);
}
namespace modules::parameterized_traits::traits {
template <typename a>
struct Indexable<::modules::parameterized_traits::internal::Vector<a>, a> {
  static a get(::modules::parameterized_traits::internal::Ptr<
                   ::modules::parameterized_traits::internal::Vector<a>>
                   v,
               int64_t index);
};
}  // namespace modules::parameterized_traits::traits
namespace modules::parameterized_traits::traits {
template <typename a>
inline a
Indexable<::modules::parameterized_traits::internal::Vector<a>, a>::get(
    ::modules::parameterized_traits::internal::Ptr<
        ::modules::parameterized_traits::internal::Vector<a>>
        v,
    int64_t index) {
  return ::modules::parameterized_traits::vector_get<a>(v, index);
}

}  // namespace modules::parameterized_traits::traits