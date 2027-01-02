
#include "match_cond.h"

#include "bapel/core.h"

namespace modules::match_cond {
int64_t classify(::modules::bapel_core::Optional<int64_t> a,
                 ::modules::bapel_core::Optional<int64_t> b, int64_t c) {
  {
    std::function<int64_t(int64_t)> __bpl_fb1 = [&](int64_t _) {
      std::function<int64_t(int64_t)> __bpl_fb0 = [&](int64_t _) {
        if (eq_op<int64_t>(
                ::modules::bapel_core::inherents::Ptr<int64_t>::mk(c),
                ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                    static_cast<int64_t>(42)))) {
          return static_cast<int64_t>(42);
        } else
          return static_cast<int64_t>(0);
      };
      {
        auto& __bpl_v0 = a;
        if (__bpl_v0.index() == 1) {
          [[maybe_unused]] auto x = std::get<1>(__bpl_v0);
          if (gt_op<int64_t>(
                  ::modules::bapel_core::inherents::Ptr<int64_t>::mk(x),
                  ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                      static_cast<int64_t>(0)))) {
            return x;
          } else
            return __bpl_fb0(static_cast<int64_t>(0));
        } else {
          return __bpl_fb0(static_cast<int64_t>(0));
        }
      };
    };
    {
      auto& __bpl_v1 = a;
      if (__bpl_v1.index() == 1) {
        [[maybe_unused]] auto x = std::get<1>(__bpl_v1);
        {
          auto& __bpl_v2 = b;
          if (__bpl_v2.index() == 1) {
            [[maybe_unused]] auto y = std::get<1>(__bpl_v2);
            if (gt_op<int64_t>(
                    ::modules::bapel_core::inherents::Ptr<int64_t>::mk(x),
                    ::modules::bapel_core::inherents::Ptr<int64_t>::mk(y))) {
              return ::modules::bapel_core::traits::Numeric<int64_t>::add(x, y);
            } else
              return __bpl_fb1(static_cast<int64_t>(0));
          } else {
            return __bpl_fb1(static_cast<int64_t>(0));
          }
        };
      } else {
        return __bpl_fb1(static_cast<int64_t>(0));
      }
    };
  };
}

}  // namespace modules::match_cond
namespace modules::match_cond {
std::monostate update_first(
    ::modules::bapel_core::Ptr<::modules::bapel_core::Optional<int64_t>> a,
    ::modules::bapel_core::Ptr<::modules::bapel_core::Optional<int64_t>> b) {
  {
    auto& __bpl_v3 = ::modules::bapel_core::inherents::Ptr<
        ::modules::bapel_core::Optional<int64_t>>::get(a);
    if (__bpl_v3.index() == 1) {
      [[maybe_unused]] auto x = &std::get<1>(__bpl_v3);
      {
        ::modules::bapel_core::inherents::Ptr<int64_t>::get(x) =
            ::modules::bapel_core::traits::Numeric<int64_t>::add(
                ::modules::bapel_core::inherents::Ptr<int64_t>::get(x),
                static_cast<int64_t>(1));
        return std::monostate();
      };
    } else {
      {
        auto& __bpl_v4 = ::modules::bapel_core::inherents::Ptr<
            ::modules::bapel_core::Optional<int64_t>>::get(b);
        if (__bpl_v4.index() == 1) {
          [[maybe_unused]] auto y = &std::get<1>(__bpl_v4);
          {
            ::modules::bapel_core::inherents::Ptr<int64_t>::get(y) =
                ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    ::modules::bapel_core::inherents::Ptr<int64_t>::get(y),
                    static_cast<int64_t>(2));
            return std::monostate();
          };
        } else {
          return std::monostate();
        }
      };
    }
  };
  return std::monostate();
}

}  // namespace modules::match_cond
