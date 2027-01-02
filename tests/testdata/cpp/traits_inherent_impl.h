#pragma once

#include <array>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <optional>
#include <string>
#include <tuple>
#include <variant>
#include <vector>

#include "bapel/core.h"
#include "bapel/core_variant.h"
#include "tests/testdata/in/ptr.h"
#include "tests/testdata/in/vector.h"

namespace modules::traits_inherent_impl {
struct IntList;
}
namespace modules::traits_inherent_impl {
struct Node;
}
namespace modules::traits_inherent_impl {
using ::Ptr;
}
namespace modules::traits_inherent_impl {
using ::Vector;
}
namespace modules::traits_inherent_impl {
BAPEL_VARIANT(
    IntList, (nil, (std::monostate)),
    (cons,
     (std::tuple<int64_t, ::modules::traits_inherent_impl::Ptr<
                              ::modules::traits_inherent_impl::IntList>>)));
}
namespace modules::traits_inherent_impl {
BAPEL_VARIANT(Color, (red, (std::monostate)), (green, (std::monostate)));
}
namespace modules::traits_inherent_impl {
struct Node {
  int64_t val;
  ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Node>
      next;
};
}  // namespace modules::traits_inherent_impl
namespace modules::traits_inherent_impl {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::traits_inherent_impl
namespace modules::traits_inherent_impl {
int64_t test_vector(::modules::traits_inherent_impl::Ptr<
                    ::modules::traits_inherent_impl::Vector<int64_t>>
                        v);
}
namespace modules::traits_inherent_impl {
int64_t test_point();
}
namespace modules::traits_inherent_impl {
int64_t test_node(
    ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Node>
        n);
}
namespace modules::traits_inherent_impl {
bool test_color();
}
namespace modules::traits_inherent_impl {
int64_t test_int_list(::modules::traits_inherent_impl::Ptr<
                      ::modules::traits_inherent_impl::IntList>
                          l);
}
namespace modules::traits_inherent_impl::inherents {
template <typename __bpl_T_a>
struct Vector {
  Vector() = delete;
  static __bpl_T_a get(::modules::traits_inherent_impl::Ptr<
                           ::modules::traits_inherent_impl::Vector<__bpl_T_a>>
                           v,
                       int64_t i);
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
struct Point {
  Point() = delete;
  static ::modules::traits_inherent_impl::Point mk(int64_t x, int64_t y);
  static int64_t sum(::modules::traits_inherent_impl::Ptr<
                     ::modules::traits_inherent_impl::Point>
                         p);
  static ::modules::traits_inherent_impl::Point add(
      ::modules::traits_inherent_impl::Ptr<
          ::modules::traits_inherent_impl::Point>
          a,
      ::modules::traits_inherent_impl::Ptr<
          ::modules::traits_inherent_impl::Point>
          b);
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
struct Node {
  Node() = delete;
  static int64_t get_val(::modules::traits_inherent_impl::Ptr<
                         ::modules::traits_inherent_impl::Node>
                             n);
  static int64_t next_val(::modules::traits_inherent_impl::Ptr<
                          ::modules::traits_inherent_impl::Node>
                              n);
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
struct Color {
  Color() = delete;
  static bool is_red(::modules::traits_inherent_impl::Ptr<
                     ::modules::traits_inherent_impl::Color>
                         c);
  static ::modules::traits_inherent_impl::Color red();
  static ::modules::traits_inherent_impl::Color green();
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
struct IntList {
  IntList() = delete;
  static bool is_nil(::modules::traits_inherent_impl::Ptr<
                     ::modules::traits_inherent_impl::IntList>
                         l);
  static int64_t sum(::modules::traits_inherent_impl::Ptr<
                     ::modules::traits_inherent_impl::IntList>
                         l);
  static ::modules::traits_inherent_impl::IntList nil();
  static ::modules::traits_inherent_impl::IntList cons(
      int64_t v0, ::modules::traits_inherent_impl::Ptr<
                      ::modules::traits_inherent_impl::IntList>
                      v1);
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
template <typename __bpl_T_a>
inline __bpl_T_a Vector<__bpl_T_a>::get(
    ::modules::traits_inherent_impl::Ptr<
        ::modules::traits_inherent_impl::Vector<__bpl_T_a>>
        v,
    int64_t i) {
  return ::modules::traits_inherent_impl::vector_get<__bpl_T_a>(v, i);
}

}  // namespace modules::traits_inherent_impl::inherents