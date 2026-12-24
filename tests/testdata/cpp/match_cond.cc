
#include "match_cond.h"

#include "bapel/core.h"

namespace modules::match_cond {
int64_t classify(::modules::bapel_core::Optional<int64_t> a,
                 ::modules::bapel_core::Optional<int64_t> b, int64_t c) {
  {
    auto& __v_0 = a;
    if (__v_0.index() == 1) {
      [[maybe_unused]] auto x = std::get<1>(__v_0);
      {
        auto& __v_1 = b;
        if (__v_1.index() == 1) {
          [[maybe_unused]] auto y = std::get<1>(__v_1);
          if ((x) > (y)) {
            return (x) + (y);
          } else {
            auto& __v_2 = a;
            if (__v_2.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__v_2);
              if ((x) > (static_cast<int64_t>(0))) {
                return x;
              } else if ((c) == (static_cast<int64_t>(42))) {
                return static_cast<int64_t>(42);
              } else
                return static_cast<int64_t>(0);
            } else {
              if ((c) == (static_cast<int64_t>(42))) {
                return static_cast<int64_t>(42);
              } else
                return static_cast<int64_t>(0);
            }
          };
        } else {
          {
            auto& __v_3 = a;
            if (__v_3.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__v_3);
              if ((x) > (static_cast<int64_t>(0))) {
                return x;
              } else if ((c) == (static_cast<int64_t>(42))) {
                return static_cast<int64_t>(42);
              } else
                return static_cast<int64_t>(0);
            } else {
              if ((c) == (static_cast<int64_t>(42))) {
                return static_cast<int64_t>(42);
              } else
                return static_cast<int64_t>(0);
            }
          };
        }
      };
    } else {
      {
        auto& __v_4 = a;
        if (__v_4.index() == 1) {
          [[maybe_unused]] auto x = std::get<1>(__v_4);
          if ((x) > (static_cast<int64_t>(0))) {
            return x;
          } else if ((c) == (static_cast<int64_t>(42))) {
            return static_cast<int64_t>(42);
          } else
            return static_cast<int64_t>(0);
        } else {
          if ((c) == (static_cast<int64_t>(42))) {
            return static_cast<int64_t>(42);
          } else
            return static_cast<int64_t>(0);
        }
      };
    }
  };
}

}  // namespace modules::match_cond
namespace modules::match_cond {
std::monostate update_first(
    ::modules::bapel_core::Ptr<::modules::bapel_core::Optional<int64_t>> a,
    ::modules::bapel_core::Ptr<::modules::bapel_core::Optional<int64_t>> b) {
  {
    auto& __v_5 = ::modules::bapel_core::inherents::Ptr<
        ::modules::bapel_core::Optional<int64_t>>::get(a);
    if (__v_5.index() == 1) {
      [[maybe_unused]] auto x = &std::get<1>(__v_5);
      {
        ::modules::bapel_core::inherents::Ptr<int64_t>::get(x) =
            (::modules::bapel_core::inherents::Ptr<int64_t>::get(x)) +
            (static_cast<int64_t>(1));
        return std::monostate();
      };
    } else {
      {
        auto& __v_6 = ::modules::bapel_core::inherents::Ptr<
            ::modules::bapel_core::Optional<int64_t>>::get(b);
        if (__v_6.index() == 1) {
          [[maybe_unused]] auto y = &std::get<1>(__v_6);
          {
            ::modules::bapel_core::inherents::Ptr<int64_t>::get(y) =
                (::modules::bapel_core::inherents::Ptr<int64_t>::get(y)) +
                (static_cast<int64_t>(2));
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
