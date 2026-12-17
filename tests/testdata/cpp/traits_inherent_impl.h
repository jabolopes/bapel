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

namespace modules::traits_inherent_impl::inherents {
using ::inherents::Ptr;
}
namespace modules::traits_inherent_impl {
using ::vector_get;
}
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
template <typename a>
struct Vector {
  Vector() = delete;
  static inline a get(::modules::traits_inherent_impl::Ptr<
                          ::modules::traits_inherent_impl::Vector<a>>
                          v,
                      int64_t i) {
    return ::modules::traits_inherent_impl::vector_get<a>(v, i);
  }
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
struct Point {
  Point() = delete;
  static inline ::modules::traits_inherent_impl::Point mk(int64_t x,
                                                          int64_t y) {
    return {.x = x, .y = y};
  }

  static inline int64_t sum(::modules::traits_inherent_impl::Ptr<
                            ::modules::traits_inherent_impl::Point>
                                p) {
    return (::modules::traits_inherent_impl::inherents::Ptr<
                ::modules::traits_inherent_impl::Point>::get(p)
                .x) +
           (::modules::traits_inherent_impl::inherents::Ptr<
                ::modules::traits_inherent_impl::Point>::get(p)
                .y);
  }

  static inline ::modules::traits_inherent_impl::Point add(
      ::modules::traits_inherent_impl::Ptr<
          ::modules::traits_inherent_impl::Point>
          a,
      ::modules::traits_inherent_impl::Ptr<
          ::modules::traits_inherent_impl::Point>
          b) {
    return {.x = (::modules::traits_inherent_impl::inherents::Ptr<
                      ::modules::traits_inherent_impl::Point>::get(a)
                      .x) +
                 (::modules::traits_inherent_impl::inherents::Ptr<
                      ::modules::traits_inherent_impl::Point>::get(b)
                      .x),
            .y = (::modules::traits_inherent_impl::inherents::Ptr<
                      ::modules::traits_inherent_impl::Point>::get(a)
                      .y) +
                 (::modules::traits_inherent_impl::inherents::Ptr<
                      ::modules::traits_inherent_impl::Point>::get(b)
                      .y)};
  }
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
struct Node {
  Node() = delete;
  static inline int64_t get_val(::modules::traits_inherent_impl::Ptr<
                                ::modules::traits_inherent_impl::Node>
                                    n) {
    return ::modules::traits_inherent_impl::inherents::Ptr<
               ::modules::traits_inherent_impl::Node>::get(n)
        .val;
  }

  static inline int64_t next_val(::modules::traits_inherent_impl::Ptr<
                                 ::modules::traits_inherent_impl::Node>
                                     n) {
    return ::modules::traits_inherent_impl::inherents::Node::get_val(
        ::modules::traits_inherent_impl::inherents::Ptr<
            ::modules::traits_inherent_impl::Node>::get(n)
            .next);
  }
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
struct Color {
  Color() = delete;
  static inline bool is_red(::modules::traits_inherent_impl::Ptr<
                            ::modules::traits_inherent_impl::Color>
                                c) {
    {
      const auto& __v_0 = ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Color>::get(c);
      if (__v_0.index() == 0) {
        auto u = std::get<0>(__v_0);
        return true;
      } else {
        return false;
      }
    };
  }

  static inline ::modules::traits_inherent_impl::Color red() {
    return ::modules::traits_inherent_impl::Color(std::in_place_index<0>,
                                                  std::monostate());
  }

  static inline ::modules::traits_inherent_impl::Color green() {
    return ::modules::traits_inherent_impl::Color(std::in_place_index<1>,
                                                  std::monostate());
  }
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
struct IntList {
  IntList() = delete;
  static inline bool is_nil(::modules::traits_inherent_impl::Ptr<
                            ::modules::traits_inherent_impl::IntList>
                                l) {
    {
      const auto& __v_1 = ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::IntList>::get(l);
      if (__v_1.index() == 0) {
        auto u = std::get<0>(__v_1);
        return true;
      } else {
        return false;
      }
    };
  }

  static inline int64_t sum(::modules::traits_inherent_impl::Ptr<
                            ::modules::traits_inherent_impl::IntList>
                                l) {
    {
      const auto& __v_2 = ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::IntList>::get(l);
      if (__v_2.index() == 0) {
        auto u = std::get<0>(__v_2);
        return static_cast<int64_t>(0);
      } else if (__v_2.index() == 1) {
        auto pair = std::get<1>(__v_2);
        return (std::get<0>(pair)) +
               (::modules::traits_inherent_impl::inherents::IntList::sum(
                   std::get<1>(pair)));
      } else {
        __builtin_unreachable();
      }
    };
  }

  static inline ::modules::traits_inherent_impl::IntList nil() {
    return ::modules::traits_inherent_impl::IntList(std::in_place_index<0>,
                                                    std::monostate());
  }

  static inline ::modules::traits_inherent_impl::IntList cons(
      int64_t v0, ::modules::traits_inherent_impl::Ptr<
                      ::modules::traits_inherent_impl::IntList>
                      v1) {
    return ::modules::traits_inherent_impl::IntList(std::in_place_index<1>,
                                                    std::make_tuple(v0, v1));
  }
};
}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {}
namespace inherents {
using namespace ::modules::traits_inherent_impl::inherents;
}
