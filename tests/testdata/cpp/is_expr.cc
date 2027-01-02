
#include "is_expr.h"

#include "bapel/core.h"

namespace modules::is_expr {
bool check_bool(::modules::is_expr::Val v) {
  bool a;
  {
    auto& __bpl_v0 = v;
    if (__bpl_v0.index() == 1) {
      a = true;
    } else {
      a = false;
    }
  };
  bool b;
  {
    auto& __bpl_v1 = v;
    if (__bpl_v1.index() == 1) {
      b = true;
    } else {
      b = false;
    }
  };
  bool __bpl_hoist0;
  {
    auto& __bpl_v2 = v;
    if (__bpl_v2.index() == 0) {
      __bpl_hoist0 = true;
    } else {
      __bpl_hoist0 = false;
    }
  };
  bool c = !(__bpl_hoist0);
  return ((a) && (b)) && (c);
}

}  // namespace modules::is_expr
namespace modules::is_expr {
int64_t if_is_basic(::modules::bapel_core::Optional<int64_t> a,
                    ::modules::bapel_core::Optional<int64_t> b) {
  int64_t out = static_cast<int64_t>(0);
  {
    auto& __bpl_v3 = a;
    if (__bpl_v3.index() == 1) {
      [[maybe_unused]] auto x = std::get<1>(__bpl_v3);
      {
        auto& __bpl_v4 = b;
        if (__bpl_v4.index() == 1) {
          [[maybe_unused]] auto y = std::get<1>(__bpl_v4);
          if (gt_op<int64_t>(
                  ::modules::bapel_core::inherents::Ptr<int64_t>::mk(x),
                  ::modules::bapel_core::inherents::Ptr<int64_t>::mk(y))) {
            out = ::modules::bapel_core::traits::Numeric<int64_t>::add(x, y);
            std::monostate();
          };
        } else {
          std::monostate();
        }
      };
    } else {
      std::monostate();
    }
  };
  return out;
}

}  // namespace modules::is_expr
namespace modules::is_expr {
int64_t if_is_by_ref(::modules::bapel_core::Ptr<::modules::is_expr::Val> v) {
  {
    auto& __bpl_v5 =
        ::modules::bapel_core::inherents::Ptr<::modules::is_expr::Val>::get(v);
    if (__bpl_v5.index() == 1) {
      [[maybe_unused]] auto n = &std::get<1>(__bpl_v5);
      {
        ::modules::bapel_core::inherents::Ptr<int64_t>::get(n) =
            ::modules::bapel_core::traits::Numeric<int64_t>::add(
                ::modules::bapel_core::inherents::Ptr<int64_t>::get(n),
                static_cast<int64_t>(10));
        std::monostate();
      };
    } else {
      std::monostate();
    }
  };
  {
    auto& __bpl_v6 =
        ::modules::bapel_core::inherents::Ptr<::modules::is_expr::Val>::get(v);
    if (__bpl_v6.index() == 2) {
      [[maybe_unused]] auto __bpl_pat0 = &std::get<2>(__bpl_v6);
      {
        int64_t a = std::get<0>(::modules::bapel_core::inherents::Ptr<
                                std::tuple<int64_t, int64_t>>::get(__bpl_pat0));
        ::modules::bapel_core::Ptr<int64_t> b =
            ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                std::get<1>(::modules::bapel_core::inherents::Ptr<
                            std::tuple<int64_t, int64_t>>::get(__bpl_pat0)));
        {
          ::modules::bapel_core::inherents::Ptr<int64_t>::get(b) =
              ::modules::bapel_core::traits::Numeric<int64_t>::add(
                  a, ::modules::bapel_core::inherents::Ptr<int64_t>::get(b));
          std::monostate();
        };
      };
    } else {
      std::monostate();
    }
  };
  {
    auto& __bpl_v7 =
        ::modules::bapel_core::inherents::Ptr<::modules::is_expr::Val>::get(v);
    if (__bpl_v7.index() == 3) {
      [[maybe_unused]] auto __bpl_pat1 = &std::get<3>(__bpl_v7);
      {
        int64_t x = ::modules::bapel_core::inherents::Ptr<
                        ::modules::is_expr::Val_node>::get(__bpl_pat1)
                        .x;
        ::modules::bapel_core::Ptr<int64_t> y =
            ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                ::modules::bapel_core::inherents::Ptr<
                    ::modules::is_expr::Val_node>::get(__bpl_pat1)
                    .y);
        {
          ::modules::bapel_core::inherents::Ptr<int64_t>::get(y) =
              ::modules::bapel_core::traits::Numeric<int64_t>::add(
                  x, ::modules::bapel_core::inherents::Ptr<int64_t>::get(y));
          std::monostate();
        };
      };
    } else {
      std::monostate();
    }
  };
  {
    auto& __bpl_v8 =
        ::modules::bapel_core::inherents::Ptr<::modules::is_expr::Val>::get(v);
    if (__bpl_v8.index() == 1) {
      [[maybe_unused]] auto n = std::get<1>(__bpl_v8);
      return n;
    } else if (__bpl_v8.index() == 2) {
      [[maybe_unused]] auto __bpl_pat2 = &std::get<2>(__bpl_v8);
      {
        int64_t b = std::get<1>(::modules::bapel_core::inherents::Ptr<
                                std::tuple<int64_t, int64_t>>::get(__bpl_pat2));
        return b;
      };
    } else if (__bpl_v8.index() == 3) {
      [[maybe_unused]] auto __bpl_pat3 = &std::get<3>(__bpl_v8);
      {
        int64_t y = ::modules::bapel_core::inherents::Ptr<
                        ::modules::is_expr::Val_node>::get(__bpl_pat3)
                        .y;
        return y;
      };
    } else if (__bpl_v8.index() == 0) {
      return static_cast<int64_t>(0);
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::is_expr
namespace modules::is_expr::internal {
::modules::bapel_core::Optional<int64_t> next_val(
    ::modules::bapel_core::Ptr<int64_t> cur) {
  if (le_op<int64_t>(
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
              ::modules::bapel_core::inherents::Ptr<int64_t>::get(cur)),
          ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
              static_cast<int64_t>(0)))) {
    return ::modules::bapel_core::inherents::Optional<int64_t>::none();
    ;
  };
  int64_t v = ::modules::bapel_core::inherents::Ptr<int64_t>::get(cur);
  ::modules::bapel_core::inherents::Ptr<int64_t>::get(cur) =
      ::modules::bapel_core::traits::Numeric<int64_t>::sub(
          v, static_cast<int64_t>(1));
  return ::modules::bapel_core::inherents::Optional<int64_t>::some(v);
}

}  // namespace modules::is_expr::internal
namespace modules::is_expr {
int64_t for_is_loop(int64_t n) {
  int64_t cur = n;
  int64_t sum = static_cast<int64_t>(0);
  while (true) {
    {
      ::modules::bapel_core::Optional<int64_t> __bpl_pat0 =
          ::modules::is_expr::internal::next_val(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(cur));
      {
        auto& __bpl_v9 = __bpl_pat0;
        if (__bpl_v9.index() == 1) {
          [[maybe_unused]] auto x = std::get<1>(__bpl_v9);
          {
            sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(sum, x);
            std::monostate();
          };
        } else {
          {
            break;
            ;
          };
        }
      };
    };
  };
  return sum;
}

}  // namespace modules::is_expr
namespace modules::is_expr::inherents {
::modules::is_expr::Val Val::none() {
  return ::modules::is_expr::Val(std::in_place_index<0>, std::monostate());
}

::modules::is_expr::Val Val::num(int64_t val) {
  return ::modules::is_expr::Val(std::in_place_index<1>, val);
}

::modules::is_expr::Val Val::pair(int64_t v0, int64_t v1) {
  return ::modules::is_expr::Val(std::in_place_index<2>,
                                 std::make_tuple(v0, v1));
}

::modules::is_expr::Val Val::node(::modules::is_expr::Val_node val) {
  return ::modules::is_expr::Val(std::in_place_index<3>, val);
}

}  // namespace modules::is_expr::inherents