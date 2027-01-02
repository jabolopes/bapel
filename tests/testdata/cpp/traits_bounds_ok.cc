
#include "traits_bounds_ok.h"

#include "bapel/core.h"

namespace modules::traits_bounds_ok {
int64_t test_vector(::modules::traits_bounds_ok::Ptr<
                    ::modules::traits_bounds_ok::Vector<int64_t>>
                        v) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::traits_bounds_ok::print_size<
          ::modules::traits_bounds_ok::Vector<int64_t>>(v),
      ::modules::traits_bounds_ok::print_size_dot<
          ::modules::traits_bounds_ok::Vector<int64_t>>(v));
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok {
int64_t test_point() {
  ::modules::traits_bounds_ok::Point p = {.x = static_cast<int64_t>(10),
                                          .y = static_cast<int64_t>(32)};
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::traits_bounds_ok::print_size<
          ::modules::traits_bounds_ok::Point>(
          ::modules::traits_bounds_ok::inherents::Ptr<
              ::modules::traits_bounds_ok::Point>::mk(p)),
      ::modules::traits_bounds_ok::print_size_dot<
          ::modules::traits_bounds_ok::Point>(
          ::modules::traits_bounds_ok::inherents::Ptr<
              ::modules::traits_bounds_ok::Point>::mk(p)));
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok {
int64_t test_node(
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Node> n) {
  return ::modules::traits_bounds_ok::print_size<
      ::modules::traits_bounds_ok::Node>(n);
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok {
int64_t test_color() {
  ::modules::traits_bounds_ok::Color c = ::modules::traits_bounds_ok::Color(
      std::in_place_index<0>, std::monostate());
  return ::modules::traits_bounds_ok::print_size<
      ::modules::traits_bounds_ok::Color>(
      ::modules::traits_bounds_ok::inherents::Ptr<
          ::modules::traits_bounds_ok::Color>::mk(c));
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok {
int64_t test_int_list(
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::IntList> l) {
  return ::modules::traits_bounds_ok::print_size<
      ::modules::traits_bounds_ok::IntList>(l);
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok::traits {
int64_t Size<::modules::traits_bounds_ok::Point>::size(
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Point> p) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::traits_bounds_ok::inherents::Ptr<
          ::modules::traits_bounds_ok::Point>::get(p)
          .x,
      ::modules::traits_bounds_ok::inherents::Ptr<
          ::modules::traits_bounds_ok::Point>::get(p)
          .y);
}

}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
int64_t Size<::modules::traits_bounds_ok::Node>::size(
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Node> n) {
  return ::modules::traits_bounds_ok::inherents::Ptr<
             ::modules::traits_bounds_ok::Node>::get(n)
      .val;
}

}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
int64_t Size<::modules::traits_bounds_ok::Color>::size(
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::Color> c) {
  {
    auto& __bpl_v0 = ::modules::traits_bounds_ok::inherents::Ptr<
        ::modules::traits_bounds_ok::Color>::get(c);
    if (__bpl_v0.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__bpl_v0);
      return static_cast<int64_t>(1);
    } else {
      return static_cast<int64_t>(2);
    }
  };
}

}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::traits {
int64_t Size<::modules::traits_bounds_ok::IntList>::size(
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::IntList> l) {
  {
    auto& __bpl_v1 = ::modules::traits_bounds_ok::inherents::Ptr<
        ::modules::traits_bounds_ok::IntList>::get(l);
    if (__bpl_v1.index() == 0) {
      [[maybe_unused]] auto u = std::get<0>(__bpl_v1);
      return static_cast<int64_t>(0);
    } else if (__bpl_v1.index() == 1) {
      [[maybe_unused]] auto pair = std::get<1>(__bpl_v1);
      return std::get<0>(pair);
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::traits_bounds_ok::traits
namespace modules::traits_bounds_ok::inherents {
::modules::traits_bounds_ok::Color Color::red() {
  return ::modules::traits_bounds_ok::Color(std::in_place_index<0>,
                                            std::monostate());
}

::modules::traits_bounds_ok::Color Color::green() {
  return ::modules::traits_bounds_ok::Color(std::in_place_index<1>,
                                            std::monostate());
}

}  // namespace modules::traits_bounds_ok::inherents
namespace modules::traits_bounds_ok::inherents {
::modules::traits_bounds_ok::IntList IntList::nil() {
  return ::modules::traits_bounds_ok::IntList(std::in_place_index<0>,
                                              std::monostate());
}

::modules::traits_bounds_ok::IntList IntList::cons(
    int64_t v0,
    ::modules::traits_bounds_ok::Ptr<::modules::traits_bounds_ok::IntList> v1) {
  return ::modules::traits_bounds_ok::IntList(std::in_place_index<1>,
                                              std::make_tuple(v0, v1));
}

}  // namespace modules::traits_bounds_ok::inherents