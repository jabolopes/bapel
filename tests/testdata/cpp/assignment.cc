
#include "assignment.h"

#include "bapel/core.h"

namespace modules::assignment::internal {
int64_t assignPrimitive() {
  int64_t x = static_cast<int64_t>(1);
  x = static_cast<int64_t>(2);
  return x;
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
::modules::assignment::Point assignStructField() {
  ::modules::assignment::Point p = {.x = static_cast<int64_t>(1),
                                    .y = static_cast<int64_t>(2)};
  p.x = static_cast<int64_t>(10);
  p.y = static_cast<int64_t>(20);
  return p;
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
::modules::assignment::Outer assignNestedField() {
  ::modules::assignment::Outer o = {
      .inner = {.x = static_cast<int64_t>(1), .y = static_cast<int64_t>(2)}};
  o.inner.x = static_cast<int64_t>(30);
  return o;
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
std::monostate assignThroughPtr(
    ::modules::bapel_core::Ptr<::modules::assignment::Point> p) {
  ::modules::bapel_core::inherents::Ptr<::modules::assignment::Point>::get(p)
      .x = static_cast<int64_t>(40);
  ::modules::bapel_core::inherents::Ptr<::modules::assignment::Point>::get(p)
      .y = static_cast<int64_t>(50);
  return std::monostate();
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
std::monostate assignChainedPtr(
    ::modules::bapel_core::Ptr<::modules::assignment::OuterPtr> o) {
  ::modules::bapel_core::inherents::Ptr<::modules::assignment::Point>::get(
      ::modules::bapel_core::inherents::Ptr<
          ::modules::assignment::OuterPtr>::get(o)
          .inner_ptr)
      .x = static_cast<int64_t>(55);
  return std::monostate();
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
std::monostate assignDerefPtr(::modules::bapel_core::Ptr<int64_t> q) {
  ::modules::bapel_core::inherents::Ptr<int64_t>::get(q) =
      static_cast<int64_t>(60);
  return std::monostate();
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
std::tuple<int64_t, bool> assignTupleElem() {
  std::tuple<int64_t, bool> t = std::make_tuple(static_cast<int64_t>(1), false);
  std::get<0>(t) = static_cast<int64_t>(70);
  std::get<1>(t) = true;
  return t;
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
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

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
::modules::bapel_core::Result<int64_t, int32_t> assignVariant() {
  ::modules::bapel_core::Result<int64_t, int32_t> r =
      ::modules::bapel_core::inherents::Result<int64_t, int32_t>::err(
          static_cast<int32_t>(1));
  r = ::modules::bapel_core::inherents::Result<int64_t, int32_t>::ok(
      static_cast<int64_t>(90));
  return r;
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
::modules::bapel_core::Result<int64_t, int32_t> getVal() {
  return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::ok(
      static_cast<int64_t>(100));
}

}  // namespace modules::assignment::internal
namespace modules::assignment::internal {
::modules::bapel_core::Result<std::monostate, int32_t> assignHoistedRhs(
    ::modules::bapel_core::Ptr<::modules::assignment::Point> p, bool cond) {
  int64_t __hoist_0;
  {
    ::modules::bapel_core::Result<int64_t, int32_t> __pat_0 =
        ::modules::assignment::internal::getVal();
    {
      auto& __v_0 = __pat_0;
      if (__v_0.index() == 0) {
        [[maybe_unused]] auto __try_v = std::get<0>(__v_0);
        __hoist_0 = __try_v;
      } else if (__v_0.index() == 1) {
        [[maybe_unused]] auto __try_e = std::get<1>(__v_0);
        return ::modules::bapel_core::inherents::Result<std::monostate,
                                                        int32_t>::err(__try_e);
        ;
      }
    };
  };
  ::modules::bapel_core::inherents::Ptr<::modules::assignment::Point>::get(p)
      .x = __hoist_0;
  int64_t __hoist_1;
  if (cond) {
    __hoist_1 = static_cast<int64_t>(1);
  } else {
    __hoist_1 = static_cast<int64_t>(2);
  };
  ::modules::bapel_core::inherents::Ptr<::modules::assignment::Point>::get(p)
      .y = __hoist_1;
  return ::modules::bapel_core::inherents::Result<std::monostate, int32_t>::ok(
      std::monostate());
}

}  // namespace modules::assignment::internal
