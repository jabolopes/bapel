
#include "autoderef_private.h"
#include "bapel/core.h"

int64_t readField(::Ptr<::Point> p) {
  return (::inherents::Ptr<::Point>::get(p).x) +
         (::inherents::Ptr<::Point>::get(p).y);
}

int64_t readNestedPtr(::Ptr<::Ptr<::Point>> pp) {
  return ::inherents::Ptr<::Point>::get(
             ::inherents::Ptr<::Ptr<::Point>>::get(pp))
      .x;
}

int64_t readTupleElem(::Ptr<std::tuple<int64_t, bool>> t) {
  if (std::get<1>(::inherents::Ptr<std::tuple<int64_t, bool>>::get(t))) {
    return std::get<0>(::inherents::Ptr<std::tuple<int64_t, bool>>::get(t));
  } else {
    return static_cast<int64_t>(0);
  };
}

int64_t readChained(::Ptr<::Outer> o) {
  return (::inherents::Ptr<::Point>::get(
              ::inherents::Ptr<::Outer>::get(o).inner)
              .x) +
         (::inherents::Point::sum(::inherents::Ptr<::Outer>::get(o).inner));
}
