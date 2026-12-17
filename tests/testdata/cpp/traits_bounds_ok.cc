
#include "traits_bounds_ok_private.h"

namespace modules::traits_bounds_ok {
int64_t test_vector(::modules::traits_bounds_ok::Ptr<
                    ::modules::traits_bounds_ok::Vector<int64_t>>
                        v) {
  return (::modules::traits_bounds_ok::print_size<
             ::modules::traits_bounds_ok::Vector<int64_t>>(v)) +
         (::modules::traits_bounds_ok::print_size_dot<
             ::modules::traits_bounds_ok::Vector<int64_t>>(v));
}

}  // namespace modules::traits_bounds_ok
namespace modules::traits_bounds_ok {
int64_t test_point() {
  ::modules::traits_bounds_ok::Point p = {.x = static_cast<int64_t>(10),
                                          .y = static_cast<int64_t>(32)};
  return (::modules::traits_bounds_ok::print_size<
             ::modules::traits_bounds_ok::Point>(
             ::modules::traits_bounds_ok::inherents::Ptr<
                 ::modules::traits_bounds_ok::Point>::mk(p))) +
         (::modules::traits_bounds_ok::print_size_dot<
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
