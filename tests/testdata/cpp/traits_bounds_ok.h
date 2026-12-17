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

#include "bapel/core_variant.h"
#include "tests/testdata/in/ptr.h"
#include "tests/testdata/in/vector.h"

namespace modules::traits_bounds_ok::inherents {
using ::inherents::Ptr;
}
namespace modules::traits_bounds_ok {
using ::vector_get;
}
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
template <typename t,
          typename = std::enable_if_t<
              (sizeof(::modules::traits_bounds_ok::traits::Size<t>) > 0)>>
int64_t print_size(::modules::traits_bounds_ok::Ptr<t> x);
}
namespace modules::traits_bounds_ok {
template <typename t,
          typename = std::enable_if_t<
              (sizeof(::modules::traits_bounds_ok::traits::Size<t>) > 0)>>
int64_t print_size_dot(::modules::traits_bounds_ok::Ptr<t> x);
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
namespace modules::traits_bounds_ok {
template <typename t, typename>
int64_t print_size(::modules::traits_bounds_ok::Ptr<t> x) {
  return ::modules::traits_bounds_ok::traits::Size<t>::size(x);
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok {
template <typename t, typename>
int64_t print_size_dot(::modules::traits_bounds_ok::Ptr<t> x) {
  return ::modules::traits_bounds_ok::traits::Size<t>::size(x);
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok::traits {
template <typename a>
struct Size<::modules::traits_bounds_ok::Vector<a>> {
  static inline int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Vector<a>>
          v) {
    return static_cast<int64_t>(0);
  }
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
template <>
struct Size<::modules::traits_bounds_ok::Point> {
  static inline int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Point> p) {
    return (::modules::traits_bounds_ok::inherents::Ptr<
                ::modules::traits_bounds_ok::Point>::get(p)
                .x) +
           (::modules::traits_bounds_ok::inherents::Ptr<
                ::modules::traits_bounds_ok::Point>::get(p)
                .y);
  }
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
template <>
struct Size<::modules::traits_bounds_ok::Node> {
  static inline int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Node> n) {
    return ::modules::traits_bounds_ok::inherents::Ptr<
               ::modules::traits_bounds_ok::Node>::get(n)
        .val;
  }
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
template <>
struct Size<::modules::traits_bounds_ok::Color> {
  static inline int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Color> c) {
    {
      const auto& __v_0 = ::modules::traits_bounds_ok::inherents::Ptr<
          ::modules::traits_bounds_ok::Color>::get(c);
      if (__v_0.index() == 0) {
        auto u = std::get<0>(__v_0);
        return static_cast<int64_t>(1);
      } else {
        return static_cast<int64_t>(2);
      }
    };
  }
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
template <>
struct Size<::modules::traits_bounds_ok::IntList> {
  static inline int64_t size(
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::IntList>
          l) {
    {
      const auto& __v_1 = ::modules::traits_bounds_ok::inherents::Ptr<
          ::modules::traits_bounds_ok::IntList>::get(l);
      if (__v_1.index() == 0) {
        auto u = std::get<0>(__v_1);
        return static_cast<int64_t>(0);
      } else if (__v_1.index() == 1) {
        auto pair = std::get<1>(__v_1);
        return std::get<0>(pair);
      } else {
        __builtin_unreachable();
      }
    };
  }
};
}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::inherents {
struct Color {
  Color() = delete;
  static inline ::modules::traits_bounds_ok::Color red() {
    return ::modules::traits_bounds_ok::Color(std::in_place_index<0>,
                                              std::monostate());
  }

  static inline ::modules::traits_bounds_ok::Color green() {
    return ::modules::traits_bounds_ok::Color(std::in_place_index<1>,
                                              std::monostate());
  }
};
}  // namespace modules::traits_bounds_ok::inherents
namespace modules::traits_bounds_ok::inherents {
struct IntList {
  IntList() = delete;
  static inline ::modules::traits_bounds_ok::IntList nil() {
    return ::modules::traits_bounds_ok::IntList(std::in_place_index<0>,
                                                std::monostate());
  }

  static inline ::modules::traits_bounds_ok::IntList cons(
      int64_t v0,
      ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::IntList>
          v1) {
    return ::modules::traits_bounds_ok::IntList(std::in_place_index<1>,
                                                std::make_tuple(v0, v1));
  }
};
}  // namespace modules::traits_bounds_ok::inherents
namespace modules::traits_bounds_ok::inherents {}
namespace inherents {
using namespace ::modules::traits_bounds_ok::inherents;
}
