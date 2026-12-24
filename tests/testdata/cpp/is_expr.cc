
#include "is_expr.h"

#include "bapel/core.h"

namespace modules::is_expr {
bool check_bool(::modules::is_expr::Val v) {
  bool a;
  {
    auto& __v_0 = v;
    if (__v_0.index() == 1) {
      a = true;
    } else {
      a = false;
    }
  };
  bool b;
  {
    auto& __v_1 = v;
    if (__v_1.index() == 1) {
      b = true;
    } else {
      b = false;
    }
  };
  bool __hoist_0;
  {
    auto& __v_2 = v;
    if (__v_2.index() == 0) {
      __hoist_0 = true;
    } else {
      __hoist_0 = false;
    }
  };
  bool c = !(__hoist_0);
  return ((a) && (b)) && (c);
}

}  // namespace modules::is_expr
namespace modules::is_expr {
int64_t if_is_basic(::modules::bapel_core::Optional<int64_t> a,
                    ::modules::bapel_core::Optional<int64_t> b) {
  int64_t out = static_cast<int64_t>(0);
  {
    auto& __v_3 = a;
    if (__v_3.index() == 1) {
      [[maybe_unused]] auto x = std::get<1>(__v_3);
      {
        auto& __v_4 = b;
        if (__v_4.index() == 1) {
          [[maybe_unused]] auto y = std::get<1>(__v_4);
          if ((x) > (y)) {
            out = (x) + (y);
            std::monostate();
          } else
            std::monostate();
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
    auto& __v_5 =
        ::modules::bapel_core::inherents::Ptr<::modules::is_expr::Val>::get(v);
    if (__v_5.index() == 1) {
      [[maybe_unused]] auto n = &std::get<1>(__v_5);
      {
        ::modules::bapel_core::inherents::Ptr<int64_t>::get(n) =
            (::modules::bapel_core::inherents::Ptr<int64_t>::get(n)) +
            (static_cast<int64_t>(10));
        std::monostate();
      };
    } else {
      std::monostate();
    }
  };
  {
    auto& __v_6 =
        ::modules::bapel_core::inherents::Ptr<::modules::is_expr::Val>::get(v);
    if (__v_6.index() == 2) {
      [[maybe_unused]] auto __pat_0 = &std::get<2>(__v_6);
      {
        int64_t a = std::get<0>(::modules::bapel_core::inherents::Ptr<
                                std::tuple<int64_t, int64_t>>::get(__pat_0));
        ::modules::bapel_core::Ptr<int64_t> b =
            ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                std::get<1>(::modules::bapel_core::inherents::Ptr<
                            std::tuple<int64_t, int64_t>>::get(__pat_0)));
        {
          ::modules::bapel_core::inherents::Ptr<int64_t>::get(b) =
              (a) + (::modules::bapel_core::inherents::Ptr<int64_t>::get(b));
          std::monostate();
        };
      };
    } else {
      std::monostate();
    }
  };
  {
    auto& __v_7 =
        ::modules::bapel_core::inherents::Ptr<::modules::is_expr::Val>::get(v);
    if (__v_7.index() == 3) {
      [[maybe_unused]] auto __pat_1 = &std::get<3>(__v_7);
      {
        int64_t x =
            ::modules::bapel_core::inherents::Ptr<
                ::anonymous::__anonym_11548725740611542807>::get(__pat_1)
                .x;
        ::modules::bapel_core::Ptr<int64_t> y =
            ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                ::modules::bapel_core::inherents::Ptr<
                    ::anonymous::__anonym_11548725740611542807>::get(__pat_1)
                    .y);
        {
          ::modules::bapel_core::inherents::Ptr<int64_t>::get(y) =
              (x) + (::modules::bapel_core::inherents::Ptr<int64_t>::get(y));
          std::monostate();
        };
      };
    } else {
      std::monostate();
    }
  };
  {
    auto& __v_8 =
        ::modules::bapel_core::inherents::Ptr<::modules::is_expr::Val>::get(v);
    if (__v_8.index() == 1) {
      [[maybe_unused]] auto n = std::get<1>(__v_8);
      return n;
    } else if (__v_8.index() == 2) {
      [[maybe_unused]] auto __pat_2 = &std::get<2>(__v_8);
      {
        int64_t b = std::get<1>(::modules::bapel_core::inherents::Ptr<
                                std::tuple<int64_t, int64_t>>::get(__pat_2));
        return b;
      };
    } else if (__v_8.index() == 3) {
      [[maybe_unused]] auto __pat_3 = &std::get<3>(__v_8);
      {
        int64_t y =
            ::modules::bapel_core::inherents::Ptr<
                ::anonymous::__anonym_11548725740611542807>::get(__pat_3)
                .y;
        return y;
      };
    } else if (__v_8.index() == 0) {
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
  if ((::modules::bapel_core::inherents::Ptr<int64_t>::get(cur)) <=
      (static_cast<int64_t>(0))) {
    return ::modules::bapel_core::inherents::Optional<int64_t>::none();
    ;
  };
  int64_t v = ::modules::bapel_core::inherents::Ptr<int64_t>::get(cur);
  ::modules::bapel_core::inherents::Ptr<int64_t>::get(cur) =
      (v) - (static_cast<int64_t>(1));
  return ::modules::bapel_core::inherents::Optional<int64_t>::some(v);
}

}  // namespace modules::is_expr::internal
namespace modules::is_expr {
int64_t for_is_loop(int64_t n) {
  int64_t cur = n;
  int64_t sum = static_cast<int64_t>(0);
  while (true) {
    {
      ::modules::bapel_core::Optional<int64_t> __pat_4 =
          ::modules::is_expr::internal::next_val(
              ::modules::bapel_core::inherents::Ptr<int64_t>::mk(cur));
      {
        auto& __v_9 = __pat_4;
        if (__v_9.index() == 1) {
          [[maybe_unused]] auto x = std::get<1>(__v_9);
          {
            sum = (sum) + (x);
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

}  // namespace modules::is_expr::inherents