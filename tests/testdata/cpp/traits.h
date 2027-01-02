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

namespace modules::traits {
struct IntList;
}
namespace modules::traits {
struct Node;
}
namespace modules::traits {
using ::Ptr;
}
namespace modules::traits {
using ::Vector;
}
namespace modules::traits {
BAPEL_VARIANT(
    IntList, (nil, (std::monostate)),
    (cons, (std::tuple<int64_t,
                       ::modules::traits::Ptr<::modules::traits::IntList>>)));
}
namespace modules::traits {
BAPEL_VARIANT(Color, (red, (std::monostate)), (green, (std::monostate)));
}
namespace modules::traits {
struct Node {
  int64_t val;
  ::modules::traits::Ptr<::modules::traits::Node> next;
};
}  // namespace modules::traits
namespace modules::traits {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::traits
namespace modules::traits::traits {
template <typename Self>
struct Add;
}
namespace modules::traits::traits {
template <typename Self, typename __bpl_T_elem>
struct Indexable;
}
namespace modules::traits::traits {
template <typename Self>
struct Size;
}
namespace modules::traits {
::modules::traits::Point make_point(int64_t x, int64_t y);
}
namespace modules::traits {
int64_t test_vector(
    ::modules::traits::Ptr<::modules::traits::Vector<int64_t>> v);
}
namespace modules::traits {
int64_t test_point();
}
namespace modules::traits {
int64_t test_node(::modules::traits::Ptr<::modules::traits::Node> n);
}
namespace modules::traits {
int64_t test_color();
}
namespace modules::traits {
int64_t test_int_list(::modules::traits::Ptr<::modules::traits::IntList> l);
}
namespace modules::traits::traits {
template <typename __bpl_T_a>
struct Indexable<::modules::traits::Vector<__bpl_T_a>, __bpl_T_a> {
  static __bpl_T_a get(
      ::modules::traits::Ptr<::modules::traits::Vector<__bpl_T_a>> v,
      int64_t index);
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Size<::modules::traits::Point> {
  static int64_t size(::modules::traits::Ptr<::modules::traits::Point> p);
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Add<::modules::traits::Point> {
  static int64_t add(::modules::traits::Ptr<::modules::traits::Point> a,
                     ::modules::traits::Ptr<::modules::traits::Point> b);
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Size<::modules::traits::Node> {
  static int64_t size(::modules::traits::Ptr<::modules::traits::Node> n);
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Size<::modules::traits::Color> {
  static int64_t size(::modules::traits::Ptr<::modules::traits::Color> c);
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Size<::modules::traits::IntList> {
  static int64_t size(::modules::traits::Ptr<::modules::traits::IntList> l);
};
}  // namespace modules::traits::traits
namespace modules::traits::inherents {
struct Color {
  Color() = delete;
  static ::modules::traits::Color red();
  static ::modules::traits::Color green();
};
}  // namespace modules::traits::inherents
namespace modules::traits::inherents {
struct IntList {
  IntList() = delete;
  static ::modules::traits::IntList nil();
  static ::modules::traits::IntList cons(
      int64_t v0, ::modules::traits::Ptr<::modules::traits::IntList> v1);
};
}  // namespace modules::traits::inherents
namespace modules::traits::traits {
template <typename __bpl_T_a>
inline __bpl_T_a
Indexable<::modules::traits::Vector<__bpl_T_a>, __bpl_T_a>::get(
    ::modules::traits::Ptr<::modules::traits::Vector<__bpl_T_a>> v,
    int64_t index) {
  return ::modules::traits::vector_get<__bpl_T_a>(v, index);
}

}  // namespace modules::traits::traits