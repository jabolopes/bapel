
#include "autoderef.h"

#include "bapel/core.h"

namespace modules::autoderef::internal {
int64_t readField(::modules::bapel_core::Ptr<::modules::autoderef::Point> p) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::inherents::Ptr<::modules::autoderef::Point>::get(p)
          .x,
      ::modules::bapel_core::inherents::Ptr<::modules::autoderef::Point>::get(p)
          .y);
}

}  // namespace modules::autoderef::internal
namespace modules::autoderef::internal {
int64_t readNestedPtr(::modules::bapel_core::Ptr<
                      ::modules::bapel_core::Ptr<::modules::autoderef::Point>>
                          pp) {
  return ::modules::bapel_core::inherents::Ptr<::modules::autoderef::Point>::
      get(::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::Ptr<::modules::autoderef::Point>>::get(pp))
          .x;
}

}  // namespace modules::autoderef::internal
namespace modules::autoderef::internal {
int64_t readTupleElem(::modules::bapel_core::Ptr<std::tuple<int64_t, bool>> t) {
  if (std::get<1>(
          ::modules::bapel_core::inherents::Ptr<std::tuple<int64_t, bool>>::get(
              t))) {
    return std::get<0>(
        ::modules::bapel_core::inherents::Ptr<std::tuple<int64_t, bool>>::get(
            t));
  } else {
    return static_cast<int64_t>(0);
  };
}

}  // namespace modules::autoderef::internal
namespace modules::autoderef::internal {
int64_t readChained(::modules::bapel_core::Ptr<::modules::autoderef::Outer> o) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::inherents::Ptr<::modules::autoderef::Point>::get(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::autoderef::Outer>::get(o)
              .inner)
          .x,
      ::modules::autoderef::inherents::Point::sum(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::autoderef::Outer>::get(o)
              .inner));
}

}  // namespace modules::autoderef::internal
namespace modules::autoderef::inherents {
int64_t Point::sum(
    ::modules::bapel_core::Ptr<::modules::autoderef::Point> self) {
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::inherents::Ptr<::modules::autoderef::Point>::get(
          self)
          .x,
      ::modules::bapel_core::inherents::Ptr<::modules::autoderef::Point>::get(
          self)
          .y);
}

}  // namespace modules::autoderef::inherents