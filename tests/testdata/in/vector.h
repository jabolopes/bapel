#pragma once

template <typename T>
struct Vector;

template <typename T>
T vector_get(Vector<T>*, int64_t);

namespace modules::parameterized_traits { using ::vector_get; }
namespace modules::traits { using ::vector_get; }
namespace modules::traits_bounds_ok { using ::vector_get; }
namespace modules::traits_inherent_impl { using ::vector_get; }
