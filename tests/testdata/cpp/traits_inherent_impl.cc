
#include "traits_inherent_impl.h"

#include "bapel/core.h"

namespace modules::traits_inherent_impl {
int64_t test_vector(::modules::traits_inherent_impl::Ptr<
                    ::modules::traits_inherent_impl::Vector<int64_t>>
                        v) {
  int64_t a = ::modules::traits_inherent_impl::inherents::Vector<int64_t>::get(
      v, static_cast<int64_t>(0));
  int64_t b = ::modules::traits_inherent_impl::inherents::Vector<int64_t>::get(
      v, static_cast<int64_t>(1));
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b);
}

}  // namespace modules::traits_inherent_impl
namespace modules::traits_inherent_impl {
int64_t test_point() {
  int64_t a = ::modules::traits_inherent_impl::inherents::Point::sum(
      ::modules::traits_inherent_impl::inherents::
          Ptr<::modules::traits_inherent_impl::Point>::mk(
              ::modules::traits_inherent_impl::inherents::Point::mk(
                  static_cast<int64_t>(1), static_cast<int64_t>(2))));
  ::modules::traits_inherent_impl::Point p1 =
      ::modules::traits_inherent_impl::inherents::Point::mk(
          static_cast<int64_t>(3), static_cast<int64_t>(4));
  int64_t b = ::modules::traits_inherent_impl::inherents::Point::sum(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Point>::mk(p1));
  ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Point>
      ref_p1 = ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Point>::mk(p1);
  int64_t c = ::modules::traits_inherent_impl::inherents::Point::sum(ref_p1);
  int64_t d = ::modules::traits_inherent_impl::inherents::Point::sum(ref_p1);
  ::modules::traits_inherent_impl::Point p2 =
      ::modules::traits_inherent_impl::inherents::Point::mk(
          static_cast<int64_t>(5), static_cast<int64_t>(6));
  ::modules::traits_inherent_impl::Point p3 =
      ::modules::traits_inherent_impl::inherents::Point::add(
          ::modules::traits_inherent_impl::inherents::Ptr<
              ::modules::traits_inherent_impl::Point>::mk(p1),
          ::modules::traits_inherent_impl::inherents::Ptr<
              ::modules::traits_inherent_impl::Point>::mk(p2));
  int64_t e = ::modules::traits_inherent_impl::inherents::Point::sum(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Point>::mk(p3));
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b), c),
          d),
      e);
}

}  // namespace modules::traits_inherent_impl
namespace modules::traits_inherent_impl {
int64_t test_node(
    ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Node>
        n) {
  int64_t a = ::modules::traits_inherent_impl::inherents::Node::get_val(n);
  int64_t b = ::modules::traits_inherent_impl::inherents::Node::get_val(n);
  int64_t c = ::modules::traits_inherent_impl::inherents::Node::next_val(n);
  int64_t d = ::modules::traits_inherent_impl::inherents::Node::next_val(n);
  int64_t e = ::modules::traits_inherent_impl::inherents::Node::get_val(n);
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b), c),
          d),
      e);
}

}  // namespace modules::traits_inherent_impl
namespace modules::traits_inherent_impl {
bool test_color() {
  ::modules::traits_inherent_impl::Color c1 =
      ::modules::traits_inherent_impl::Color(std::in_place_index<0>,
                                             std::monostate());
  bool a = ::modules::traits_inherent_impl::inherents::Color::is_red(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Color>::mk(c1));
  bool b = ::modules::traits_inherent_impl::inherents::Color::is_red(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Color>::mk(c1));
  ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Color>
      ref_c1 = ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Color>::mk(c1);
  bool c = ::modules::traits_inherent_impl::inherents::Color::is_red(ref_c1);
  bool d = ::modules::traits_inherent_impl::inherents::Color::is_red(ref_c1);
  bool e = ::modules::traits_inherent_impl::inherents::Color::is_red(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Color>::mk(c1));
  return ((((a) && (b)) && (c)) && (d)) && (e);
}

}  // namespace modules::traits_inherent_impl
namespace modules::traits_inherent_impl {
int64_t test_int_list(::modules::traits_inherent_impl::Ptr<
                      ::modules::traits_inherent_impl::IntList>
                          l) {
  ::modules::traits_inherent_impl::IntList empty =
      ::modules::traits_inherent_impl::IntList(std::in_place_index<0>,
                                               std::monostate());
  bool a = ::modules::traits_inherent_impl::inherents::IntList::is_nil(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::IntList>::mk(empty));
  bool b = ::modules::traits_inherent_impl::inherents::IntList::is_nil(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::IntList>::mk(empty));
  bool c = ::modules::traits_inherent_impl::inherents::IntList::is_nil(l);
  bool d = ::modules::traits_inherent_impl::inherents::IntList::is_nil(l);
  int64_t s1 = ::modules::traits_inherent_impl::inherents::IntList::sum(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::IntList>::mk(empty));
  int64_t s2 = ::modules::traits_inherent_impl::inherents::IntList::sum(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::IntList>::mk(empty));
  int64_t s3 = ::modules::traits_inherent_impl::inherents::IntList::sum(l);
  int64_t s4 = ::modules::traits_inherent_impl::inherents::IntList::sum(l);
  int64_t s5 = ::modules::traits_inherent_impl::inherents::IntList::sum(l);
  if ((((a) && (b)) && (c)) && (d)) {
    return ::modules::bapel_core::traits::Numeric<int64_t>::add(s1, s2);
  } else {
    return ::modules::bapel_core::traits::Numeric<int64_t>::add(
        ::modules::bapel_core::traits::Numeric<int64_t>::add(s3, s4), s5);
  };
}

}  // namespace modules::traits_inherent_impl
namespace modules::traits_inherent_impl::inherents {
::modules::traits_inherent_impl::Point Point::mk(int64_t x, int64_t y) {
  return {.x = x, .y = y};
}

int64_t Point::sum(
    ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Point>
        p) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Point>::get(p)
          .x,
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Point>::get(p)
          .y);
}

::modules::traits_inherent_impl::Point Point::add(
    ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Point>
        a,
    ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Point>
        b) {
  return {.x = ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::traits_inherent_impl::inherents::Ptr<
                  ::modules::traits_inherent_impl::Point>::get(a)
                  .x,
              ::modules::traits_inherent_impl::inherents::Ptr<
                  ::modules::traits_inherent_impl::Point>::get(b)
                  .x),
          .y = ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::traits_inherent_impl::inherents::Ptr<
                  ::modules::traits_inherent_impl::Point>::get(a)
                  .y,
              ::modules::traits_inherent_impl::inherents::Ptr<
                  ::modules::traits_inherent_impl::Point>::get(b)
                  .y)};
}

}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
int64_t Node::get_val(
    ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Node>
        n) {
  return ::modules::traits_inherent_impl::inherents::Ptr<
             ::modules::traits_inherent_impl::Node>::get(n)
      .val;
}

int64_t Node::next_val(
    ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Node>
        n) {
  return ::modules::traits_inherent_impl::inherents::Node::get_val(
      ::modules::traits_inherent_impl::inherents::Ptr<
          ::modules::traits_inherent_impl::Node>::get(n)
          .next);
}

}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
bool Color::is_red(
    ::modules::traits_inherent_impl::Ptr<::modules::traits_inherent_impl::Color>
        c) {
  {
    auto& __bpl_v0 = ::modules::traits_inherent_impl::inherents::Ptr<
        ::modules::traits_inherent_impl::Color>::get(c);
    if (__bpl_v0.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__bpl_v0);
      return true;
    } else {
      return false;
    }
  };
}

::modules::traits_inherent_impl::Color Color::red() {
  return ::modules::traits_inherent_impl::Color(std::in_place_index<0>,
                                                std::monostate());
}

::modules::traits_inherent_impl::Color Color::green() {
  return ::modules::traits_inherent_impl::Color(std::in_place_index<1>,
                                                std::monostate());
}

}  // namespace modules::traits_inherent_impl::inherents
namespace modules::traits_inherent_impl::inherents {
bool IntList::is_nil(::modules::traits_inherent_impl::Ptr<
                     ::modules::traits_inherent_impl::IntList>
                         l) {
  {
    auto& __bpl_v1 = ::modules::traits_inherent_impl::inherents::Ptr<
        ::modules::traits_inherent_impl::IntList>::get(l);
    if (__bpl_v1.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__bpl_v1);
      return true;
    } else {
      return false;
    }
  };
}

int64_t IntList::sum(::modules::traits_inherent_impl::Ptr<
                     ::modules::traits_inherent_impl::IntList>
                         l) {
  {
    auto& __bpl_v2 = ::modules::traits_inherent_impl::inherents::Ptr<
        ::modules::traits_inherent_impl::IntList>::get(l);
    if (__bpl_v2.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__bpl_v2);
      return static_cast<int64_t>(0);
    } else if (__bpl_v2.index() == 1) {
      [[maybe_unused]] auto pair = std::get<1>(__bpl_v2);
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(
          std::get<0>(pair),
          ::modules::traits_inherent_impl::inherents::IntList::sum(
              std::get<1>(pair)));
    } else {
      __builtin_unreachable();
    }
  };
}

::modules::traits_inherent_impl::IntList IntList::nil() {
  return ::modules::traits_inherent_impl::IntList(std::in_place_index<0>,
                                                  std::monostate());
}

::modules::traits_inherent_impl::IntList IntList::cons(
    int64_t v0, ::modules::traits_inherent_impl::Ptr<
                    ::modules::traits_inherent_impl::IntList>
                    v1) {
  return ::modules::traits_inherent_impl::IntList(std::in_place_index<1>,
                                                  std::make_tuple(v0, v1));
}

}  // namespace modules::traits_inherent_impl::inherents