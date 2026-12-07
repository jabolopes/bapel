
#include "assignment_private.h"
#include "bapel/core.h"

int64_t assignPrimitive() {
  int64_t x = static_cast<int64_t>(1);
  x = static_cast<int64_t>(2);
  return x;
}

::Point assignStructField() {
  ::Point p = {.x = static_cast<int64_t>(1), .y = static_cast<int64_t>(2)};
  p.x = static_cast<int64_t>(10);
  p.y = static_cast<int64_t>(20);
  return p;
}

::Outer assignNestedField() {
  ::Outer o = {
      .inner = {.x = static_cast<int64_t>(1), .y = static_cast<int64_t>(2)}};
  o.inner.x = static_cast<int64_t>(30);
  return o;
}

std::monostate assignThroughPtr(::Ptr<::Point> p) {
  ::inherents::Ptr<::Point>::get(p).x = static_cast<int64_t>(40);
  ::inherents::Ptr<::Point>::get(p).y = static_cast<int64_t>(50);
  return std::monostate();
  return std::monostate();
}

std::monostate assignChainedPtr(::Ptr<::OuterPtr> o) {
  ::inherents::Ptr<::Point>::get(::inherents::Ptr<::OuterPtr>::get(o).inner_ptr)
      .x = static_cast<int64_t>(55);
  return std::monostate();
  return std::monostate();
}

std::monostate assignDerefPtr(::Ptr<int64_t> q) {
  ::inherents::Ptr<int64_t>::get(q) = static_cast<int64_t>(60);
  return std::monostate();
  return std::monostate();
}

std::tuple<int64_t, bool> assignTupleElem() {
  std::tuple<int64_t, bool> t = std::make_tuple(static_cast<int64_t>(1), false);
  std::get<0>(t) = static_cast<int64_t>(70);
  std::get<1>(t) = true;
  return t;
}

int64_t assignTupleDestructure() {
  int64_t a = static_cast<int64_t>(0);
  bool b = false;
  std::tie(a, b) = std::make_tuple(static_cast<int64_t>(80), true);
  if (b) {
    return a;
  } else {
    return static_cast<int64_t>(0);
  };
}

::Result<int64_t, int32_t> assignVariant() {
  ::Result<int64_t, int32_t> r =
      ::inherents::Result<int64_t, int32_t>::err(static_cast<int32_t>(1));
  r = ::inherents::Result<int64_t, int32_t>::ok(static_cast<int64_t>(90));
  return r;
}

::Result<int64_t, int32_t> getVal() {
  return ::inherents::Result<int64_t, int32_t>::ok(static_cast<int64_t>(100));
}

::Result<std::monostate, int32_t> assignHoistedRhs(::Ptr<::Point> p,
                                                   bool cond) {
  int64_t __hoist_0;
  {
    auto __v_0 = getVal();
    switch (__v_0.index()) {
      case 0: {
        auto& __try_v = std::get<0>(__v_0);
        __hoist_0 = __try_v;
        break;
      }
      case 1: {
        auto& __try_e = std::get<1>(__v_0);
        return ::Result<std::monostate, int32_t>(std::in_place_index<1>,
                                                 __try_e);
        ;
        break;
      }
    }
  };
  ::inherents::Ptr<::Point>::get(p).x = __hoist_0;
  int64_t __hoist_1;
  if (cond) {
    __hoist_1 = static_cast<int64_t>(1);
  } else {
    __hoist_1 = static_cast<int64_t>(2);
  };
  ::inherents::Ptr<::Point>::get(p).y = __hoist_1;
  return ::inherents::Result<std::monostate, int32_t>::ok(std::monostate());
}
