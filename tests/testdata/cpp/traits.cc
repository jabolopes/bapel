
#include "traits.h"

#include "bapel/core.h"

namespace modules::traits {
::modules::traits::Point make_point(int64_t x, int64_t y) {
  return {.x = x, .y = y};
}

}  // namespace modules::traits
namespace modules::traits {
int64_t test_vector(
    ::modules::traits::Ptr<::modules::traits::Vector<int64_t>> v) {
  int64_t a =
      ::modules::traits::traits::Indexable<::modules::traits::Vector<int64_t>,
                                           int64_t>::get(v,
                                                         static_cast<int64_t>(
                                                             0));
  int64_t b =
      ::modules::traits::traits::Indexable<::modules::traits::Vector<int64_t>,
                                           int64_t>::get(v,
                                                         static_cast<int64_t>(
                                                             1));
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b);
}

}  // namespace modules::traits
namespace modules::traits {
int64_t test_point() {
  int64_t tmp = ::modules::traits::traits::Size<::modules::traits::Point>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::mk(
          ::modules::traits::make_point(static_cast<int64_t>(1),
                                        static_cast<int64_t>(2))));
  ::modules::traits::Point p = ::modules::traits::make_point(
      static_cast<int64_t>(3), static_cast<int64_t>(4));
  ::modules::traits::Point p2 = ::modules::traits::make_point(
      static_cast<int64_t>(5), static_cast<int64_t>(6));
  int64_t a = ::modules::traits::traits::Size<::modules::traits::Point>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::mk(p));
  int64_t b = ::modules::traits::traits::Size<::modules::traits::Point>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::mk(p));
  ::modules::traits::Ptr<::modules::traits::Point> ref_p =
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::mk(p);
  int64_t c =
      ::modules::traits::traits::Size<::modules::traits::Point>::size(ref_p);
  int64_t d =
      ::modules::traits::traits::Size<::modules::traits::Point>::size(ref_p);
  int64_t e = ::modules::traits::traits::Size<::modules::traits::Point>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::mk(p));
  int64_t f = ::modules::traits::traits::Add<::modules::traits::Point>::add(
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::mk(p),
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::mk(p2));
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_core::traits::Numeric<int64_t>::add(
                  ::modules::bapel_core::traits::Numeric<int64_t>::add(
                      ::modules::bapel_core::traits::Numeric<int64_t>::add(tmp,
                                                                           a),
                      b),
                  c),
              d),
          e),
      f);
}

}  // namespace modules::traits
namespace modules::traits {
int64_t test_node(::modules::traits::Ptr<::modules::traits::Node> n) {
  int64_t a = ::modules::traits::traits::Size<::modules::traits::Node>::size(n);
  int64_t b = ::modules::traits::traits::Size<::modules::traits::Node>::size(n);
  int64_t c = ::modules::traits::traits::Size<::modules::traits::Node>::size(n);
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b), c);
}

}  // namespace modules::traits
namespace modules::traits {
int64_t test_color() {
  ::modules::traits::Color col =
      ::modules::traits::Color(std::in_place_index<0>, std::monostate());
  int64_t a = ::modules::traits::traits::Size<::modules::traits::Color>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::Color>::mk(col));
  int64_t b = ::modules::traits::traits::Size<::modules::traits::Color>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::Color>::mk(col));
  ::modules::traits::Ptr<::modules::traits::Color> ref_col =
      ::modules::traits::inherents::Ptr<::modules::traits::Color>::mk(col);
  int64_t c =
      ::modules::traits::traits::Size<::modules::traits::Color>::size(ref_col);
  int64_t d =
      ::modules::traits::traits::Size<::modules::traits::Color>::size(ref_col);
  int64_t e = ::modules::traits::traits::Size<::modules::traits::Color>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::Color>::mk(col));
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b), c),
          d),
      e);
}

}  // namespace modules::traits
namespace modules::traits {
int64_t test_int_list(::modules::traits::Ptr<::modules::traits::IntList> l) {
  ::modules::traits::IntList empty =
      ::modules::traits::IntList(std::in_place_index<0>, std::monostate());
  int64_t a = ::modules::traits::traits::Size<::modules::traits::IntList>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::IntList>::mk(empty));
  int64_t b = ::modules::traits::traits::Size<::modules::traits::IntList>::size(
      ::modules::traits::inherents::Ptr<::modules::traits::IntList>::mk(empty));
  int64_t c =
      ::modules::traits::traits::Size<::modules::traits::IntList>::size(l);
  int64_t d =
      ::modules::traits::traits::Size<::modules::traits::IntList>::size(l);
  int64_t e =
      ::modules::traits::traits::Size<::modules::traits::IntList>::size(l);
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b), c),
          d),
      e);
}

}  // namespace modules::traits
namespace modules::traits::traits {
int64_t Size<::modules::traits::Point>::size(
    ::modules::traits::Ptr<::modules::traits::Point> p) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::get(p).x,
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::get(p).y);
}

}  // namespace modules::traits::traits
namespace modules::traits::traits {
int64_t Add<::modules::traits::Point>::add(
    ::modules::traits::Ptr<::modules::traits::Point> a,
    ::modules::traits::Ptr<::modules::traits::Point> b) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::traits::inherents::Ptr<::modules::traits::Point>::get(
                  a)
                  .x,
              ::modules::traits::inherents::Ptr<::modules::traits::Point>::get(
                  a)
                  .y),
          ::modules::traits::inherents::Ptr<::modules::traits::Point>::get(b)
              .x),
      ::modules::traits::inherents::Ptr<::modules::traits::Point>::get(b).y);
}

}  // namespace modules::traits::traits
namespace modules::traits::traits {
int64_t Size<::modules::traits::Node>::size(
    ::modules::traits::Ptr<::modules::traits::Node> n) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::traits::inherents::Ptr<::modules::traits::Node>::get(n).val,
      ::modules::traits::traits::Size<::modules::traits::Node>::size(
          ::modules::traits::inherents::Ptr<::modules::traits::Node>::get(n)
              .next));
}

}  // namespace modules::traits::traits
namespace modules::traits::traits {
int64_t Size<::modules::traits::Color>::size(
    ::modules::traits::Ptr<::modules::traits::Color> c) {
  {
    auto& __bpl_v0 =
        ::modules::traits::inherents::Ptr<::modules::traits::Color>::get(c);
    if (__bpl_v0.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__bpl_v0);
      return static_cast<int64_t>(1);
    } else {
      return static_cast<int64_t>(2);
    }
  };
}

}  // namespace modules::traits::traits
namespace modules::traits::traits {
int64_t Size<::modules::traits::IntList>::size(
    ::modules::traits::Ptr<::modules::traits::IntList> l) {
  {
    auto& __bpl_v1 =
        ::modules::traits::inherents::Ptr<::modules::traits::IntList>::get(l);
    if (__bpl_v1.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__bpl_v1);
      return static_cast<int64_t>(0);
    } else if (__bpl_v1.index() == 1) {
      [[maybe_unused]] auto pair = std::get<1>(__bpl_v1);
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(
          std::get<0>(pair),
          ::modules::traits::traits::Size<::modules::traits::IntList>::size(
              std::get<1>(pair)));
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::traits::traits
namespace modules::traits::inherents {
::modules::traits::Color Color::red() {
  return ::modules::traits::Color(std::in_place_index<0>, std::monostate());
}

::modules::traits::Color Color::green() {
  return ::modules::traits::Color(std::in_place_index<1>, std::monostate());
}

}  // namespace modules::traits::inherents
namespace modules::traits::inherents {
::modules::traits::IntList IntList::nil() {
  return ::modules::traits::IntList(std::in_place_index<0>, std::monostate());
}

::modules::traits::IntList IntList::cons(
    int64_t v0, ::modules::traits::Ptr<::modules::traits::IntList> v1) {
  return ::modules::traits::IntList(std::in_place_index<1>,
                                    std::make_tuple(v0, v1));
}

}  // namespace modules::traits::inherents