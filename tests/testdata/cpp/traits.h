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

namespace modules::traits::inherents {
using ::inherents::Ptr;
}
namespace modules::traits {
using ::vector_get;
}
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
template <typename Self, typename elem>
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
template <typename a>
struct Indexable<::modules::traits::Vector<a>, a> {
  static inline a get(::modules::traits::Ptr<::modules::traits::Vector<a>> v,
                      int64_t index) {
    return ::modules::traits::vector_get<a>(v, index);
  }
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Size<::modules::traits::Point> {
  static inline int64_t size(
      ::modules::traits::Ptr<::modules::traits::Point> p) {
    return (::modules::traits::inherents::Ptr<::modules::traits::Point>::get(p)
                .x) +
           (::modules::traits::inherents::Ptr<::modules::traits::Point>::get(p)
                .y);
  }
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Add<::modules::traits::Point> {
  static inline int64_t add(
      ::modules::traits::Ptr<::modules::traits::Point> a,
      ::modules::traits::Ptr<::modules::traits::Point> b) {
    return (((::modules::traits::inherents::Ptr<::modules::traits::Point>::get(
                  a)
                  .x) +
             (::modules::traits::inherents::Ptr<::modules::traits::Point>::get(
                  a)
                  .y)) +
            (::modules::traits::inherents::Ptr<::modules::traits::Point>::get(b)
                 .x)) +
           (::modules::traits::inherents::Ptr<::modules::traits::Point>::get(b)
                .y);
  }
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Size<::modules::traits::Node> {
  static inline int64_t size(
      ::modules::traits::Ptr<::modules::traits::Node> n) {
    return (::modules::traits::inherents::Ptr<::modules::traits::Node>::get(n)
                .val) +
           (::modules::traits::traits::Size<::modules::traits::Node>::size(
               ::modules::traits::inherents::Ptr<::modules::traits::Node>::get(
                   n)
                   .next));
  }
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Size<::modules::traits::Color> {
  static inline int64_t size(
      ::modules::traits::Ptr<::modules::traits::Color> c) {
    {
      const auto& __v_0 =
          ::modules::traits::inherents::Ptr<::modules::traits::Color>::get(c);
      if (__v_0.index() == 0) {
        auto u = std::get<0>(__v_0);
        return static_cast<int64_t>(1);
      } else {
        return static_cast<int64_t>(2);
      }
    };
  }
};
}  // namespace modules::traits::traits
namespace modules::traits::traits {
template <>
struct Size<::modules::traits::IntList> {
  static inline int64_t size(
      ::modules::traits::Ptr<::modules::traits::IntList> l) {
    {
      const auto& __v_1 =
          ::modules::traits::inherents::Ptr<::modules::traits::IntList>::get(l);
      if (__v_1.index() == 0) {
        auto u = std::get<0>(__v_1);
        return static_cast<int64_t>(0);
      } else if (__v_1.index() == 1) {
        auto pair = std::get<1>(__v_1);
        return (std::get<0>(pair)) +
               (::modules::traits::traits::Size<
                   ::modules::traits::IntList>::size(std::get<1>(pair)));
      } else {
        __builtin_unreachable();
      }
    };
  }
};
}  // namespace modules::traits::traits
namespace modules::traits::inherents {
struct Color {
  Color() = delete;
  static inline ::modules::traits::Color red() {
    return ::modules::traits::Color(std::in_place_index<0>, std::monostate());
  }

  static inline ::modules::traits::Color green() {
    return ::modules::traits::Color(std::in_place_index<1>, std::monostate());
  }
};
}  // namespace modules::traits::inherents
namespace modules::traits::inherents {
struct IntList {
  IntList() = delete;
  static inline ::modules::traits::IntList nil() {
    return ::modules::traits::IntList(std::in_place_index<0>, std::monostate());
  }

  static inline ::modules::traits::IntList cons(
      int64_t v0, ::modules::traits::Ptr<::modules::traits::IntList> v1) {
    return ::modules::traits::IntList(std::in_place_index<1>,
                                      std::make_tuple(v0, v1));
  }
};
}  // namespace modules::traits::inherents
namespace modules::traits::inherents {}
namespace inherents {
using namespace ::modules::traits::inherents;
}
