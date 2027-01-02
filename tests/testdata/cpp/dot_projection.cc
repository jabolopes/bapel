
#include "dot_projection.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

namespace modules::dot_projection {
std::tuple<::modules::dot_projection::Color, ::modules::dot_projection::Color,
           ::modules::dot_projection::MyOption<int64_t>,
           ::modules::dot_projection::MyOption<int64_t>>
test_variants() {
  ::modules::dot_projection::Color c1 =
      ::modules::dot_projection::inherents::Color::red();
  ::modules::dot_projection::Color c2 =
      ::modules::dot_projection::inherents::Color::rgb(static_cast<int32_t>(1),
                                                       static_cast<int32_t>(2),
                                                       static_cast<int32_t>(3));
  ::modules::dot_projection::MyOption<int64_t> o1 =
      ::modules::dot_projection::inherents::MyOption<int64_t>::none();
  ::modules::dot_projection::MyOption<int64_t> o2 =
      ::modules::dot_projection::inherents::MyOption<int64_t>::some(
          static_cast<int64_t>(42));
  return std::make_tuple(c1, c2, o1, o2);
}

}  // namespace modules::dot_projection
namespace modules::dot_projection {
int64_t test_associated() {
  ::modules::dot_projection::Point p =
      ::modules::dot_projection::inherents::Point::origin();
  int64_t s1 = ::modules::dot_projection::inherents::Point::sum(
      ::modules::bapel_core::inherents::Ptr<
          ::modules::dot_projection::Point>::mk(p));
  int64_t s2 = ::modules::dot_projection::inherents::Point::sum(
      ::modules::bapel_core::inherents::Ptr<
          ::modules::dot_projection::Point>::mk(p));
  ::modules::bapel_core::Optional<int64_t> opt =
      ::modules::bapel_core::inherents::Optional<int64_t>::some(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(s1, s2));
  ::modules::bapel_core::Result<int64_t, int64_t> res =
      ::modules::bapel_core::inherents::Result<int64_t, int64_t>::ok(
          static_cast<int64_t>(10));
  int64_t a;
  {
    auto& __bpl_v0 = opt;
    if (__bpl_v0.index() == 1) {
      [[maybe_unused]] auto v = std::get<1>(__bpl_v0);
      a = v;
    } else if (__bpl_v0.index() == 0) {
      a = static_cast<int64_t>(0);
    }
  };
  int64_t b;
  {
    auto& __bpl_v1 = res;
    if (__bpl_v1.index() == 0) {
      [[maybe_unused]] auto v = std::get<0>(__bpl_v1);
      b = v;
    } else if (__bpl_v1.index() == 1) {
      [[maybe_unused]] auto e = std::get<1>(__bpl_v1);
      b = e;
    }
  };
  {
    bapel::ArenaRegion __arena_r("r", &bapel::global_region());
    bapel::Region* r = &__arena_r.region;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec<int64_t>::mk(r);
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          ::modules::bapel_core::traits::Numeric<int64_t>::add(a, b));
      return ::modules::bapel_collections::inherents::Vec<int64_t>::get(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(0));
    }
  };
}

}  // namespace modules::dot_projection
namespace modules::dot_projection::inherents {
::modules::dot_projection::Point Point::origin() {
  return {.x = static_cast<int64_t>(0), .y = static_cast<int64_t>(0)};
}

int64_t Point::sum(
    ::modules::bapel_core::Ptr<::modules::dot_projection::Point> self) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::inherents::Ptr<
          ::modules::dot_projection::Point>::get(self)
          .x,
      ::modules::bapel_core::inherents::Ptr<
          ::modules::dot_projection::Point>::get(self)
          .y);
}

}  // namespace modules::dot_projection::inherents
namespace modules::dot_projection::inherents {
::modules::dot_projection::Color Color::red() {
  return ::modules::dot_projection::Color(std::in_place_index<0>,
                                          std::monostate());
}

::modules::dot_projection::Color Color::rgb(int32_t v0, int32_t v1,
                                            int32_t v2) {
  return ::modules::dot_projection::Color(std::in_place_index<1>,
                                          std::make_tuple(v0, v1, v2));
}

}  // namespace modules::dot_projection::inherents