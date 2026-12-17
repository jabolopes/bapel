
#include "autoderef_private.h"
#include "bapel/core.h"

namespace modules::autoderef::internal {
int64_t readField(::modules::bapel_core::Ptr<::modules::autoderef::Point> p) {
  return (::inherents::Ptr<::modules::autoderef::Point>::get(p).x) +
         (::inherents::Ptr<::modules::autoderef::Point>::get(p).y);
}

}  // namespace modules::autoderef::internal
namespace modules::autoderef::internal {
int64_t readNestedPtr(::modules::bapel_core::Ptr<
                      ::modules::bapel_core::Ptr<::modules::autoderef::Point>>
                          pp) {
  return ::inherents::Ptr<::modules::autoderef::Point>::get(
             ::inherents::Ptr<::modules::bapel_core::Ptr<
                 ::modules::autoderef::Point>>::get(pp))
      .x;
}

}  // namespace modules::autoderef::internal
namespace modules::autoderef::internal {
int64_t readTupleElem(::modules::bapel_core::Ptr<std::tuple<int64_t, bool>> t) {
  if (std::get<1>(::inherents::Ptr<std::tuple<int64_t, bool>>::get(t))) {
    return std::get<0>(::inherents::Ptr<std::tuple<int64_t, bool>>::get(t));
  } else {
    return static_cast<int64_t>(0);
  };
}

}  // namespace modules::autoderef::internal
namespace modules::autoderef::internal {
int64_t readChained(::modules::bapel_core::Ptr<::modules::autoderef::Outer> o) {
  return (::inherents::Ptr<::modules::autoderef::Point>::get(
              ::inherents::Ptr<::modules::autoderef::Outer>::get(o).inner)
              .x) +
         (::inherents::Point::sum(
             ::inherents::Ptr<::modules::autoderef::Outer>::get(o).inner));
}

}  // namespace modules::autoderef::internal
