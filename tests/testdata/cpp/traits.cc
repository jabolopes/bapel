
#include "traits_private.h"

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
  return (a) + (b);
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
  return ((((((tmp) + (a)) + (b)) + (c)) + (d)) + (e)) + (f);
}

}  // namespace modules::traits
namespace modules::traits {
int64_t test_node(::modules::traits::Ptr<::modules::traits::Node> n) {
  int64_t a = ::modules::traits::traits::Size<::modules::traits::Node>::size(n);
  int64_t b = ::modules::traits::traits::Size<::modules::traits::Node>::size(n);
  int64_t c = ::modules::traits::traits::Size<::modules::traits::Node>::size(n);
  return ((a) + (b)) + (c);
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
  return ((((a) + (b)) + (c)) + (d)) + (e);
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
  return ((((a) + (b)) + (c)) + (d)) + (e);
}

}  // namespace modules::traits
