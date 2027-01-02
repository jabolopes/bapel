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

namespace modules::traits_bounds_ok {
struct IntList;
}
namespace modules::traits_bounds_ok {
struct Node;
}
namespace modules::traits_bounds_ok {
using ::Ptr;
}
namespace modules::traits_bounds_ok {
using ::Vector;
}
namespace modules::traits_bounds_ok {
BAPEL_VARIANT(
    IntList, (nil, (std::monostate)),
    (cons, (std::tuple<int64_t, ::modules::traits_bounds_ok::Ptr<
                                    ::modules::traits_bounds_ok::IntList>>)));
}
namespace modules::traits_bounds_ok {
BAPEL_VARIANT(Color, (red, (std::monostate)), (green, (std::monostate)));
}
namespace modules::traits_bounds_ok {
struct Node {
  int64_t val;
  ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Node> next;
};
}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok::traits {
template <typename Self>
struct Size;
}
namespace modules::traits_bounds_ok {
template <
    typename __bpl_T_t,
    typename = std::enable_if_t<
        (sizeof(::modules::traits_bounds_ok::traits::Size<__bpl_T_t>) > 0)>>
int64_t print_size(::modules::traits_bounds_ok::Ptr<__bpl_T_t> x);
}
namespace modules::traits_bounds_ok {
template <
    typename __bpl_T_t,
    typename = std::enable_if_t<
        (sizeof(::modules::traits_bounds_ok::traits::Size<__bpl_T_t>) > 0)>>
int64_t print_size_dot(::modules::traits_bounds_ok::Ptr<__bpl_T_t> x);
}
namespace modules::traits_bounds_ok {
int64_t test_vector(::modules::traits_bounds_ok::Ptr<
                    ::modules::traits_bounds_ok::Vector<int64_t>>
                        v);
}
namespace modules::traits_bounds_ok {
int64_t test_point();
}
namespace modules::traits_bounds_ok {
int64_t test_node(
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Node> n);
}
namespace modules::traits_bounds_ok {
int64_t test_color();
}
namespace modules::traits_bounds_ok {
int64_t test_int_list(
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::IntList> l);
}
namespace modules::traits_bounds_ok::traits {
template <typename __bpl_T_a>
struct Size<::modules::traits_bounds_ok::Vector<__bpl_T_a>> {
  static int64_t size(::modules::traits_bounds_ok::Ptr<
                      ::modules::traits_bounds_ok::Vector<__bpl_T_a>>
                          v);
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
template <>
struct Size<::modules::traits_bounds_ok::Point> {
  static int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Point> p);
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
template <>
struct Size<::modules::traits_bounds_ok::Node> {
  static int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Node> n);
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
template <>
struct Size<::modules::traits_bounds_ok::Color> {
  static int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Color> c);
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
template <>
struct Size<::modules::traits_bounds_ok::IntList> {
  static int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::IntList> l);
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::inherents {
struct Color {
  Color() = delete;
  static ::modules::traits_bounds_ok::Color red();
  static ::modules::traits_bounds_ok::Color green();
};
}  // namespace modules::traits_bounds_ok::inherents
namespace modules::traits_bounds_ok::inherents {
struct IntList {
  IntList() = delete;
  static ::modules::traits_bounds_ok::IntList nil();
  static ::modules::traits_bounds_ok::IntList cons(
      int64_t v0,
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::IntList>
          v1);
};
}  // namespace modules::traits_bounds_ok::inherents
namespace modules::traits_bounds_ok {
template <typename __bpl_T_t, typename>
int64_t print_size(::modules::traits_bounds_ok::Ptr<__bpl_T_t> x) {
  return ::modules::traits_bounds_ok::traits::Size<__bpl_T_t>::size(x);
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok {
template <typename __bpl_T_t, typename>
int64_t print_size_dot(::modules::traits_bounds_ok::Ptr<__bpl_T_t> x) {
  return ::modules::traits_bounds_ok::traits::Size<__bpl_T_t>::size(x);
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok::traits {
template <typename __bpl_T_a>
inline int64_t Size<::modules::traits_bounds_ok::Vector<__bpl_T_a>>::size(
    ::modules::traits_bounds_ok::Ptr<
        ::modules::traits_bounds_ok::Vector<__bpl_T_a>>
        v) {
  return static_cast<int64_t>(0);
}

}  // namespace modules::traits_bounds_ok::traits