
#include "wildcard.h"

#include "bapel/core.h"

namespace modules::wildcard {
::modules::bapel_core::Result<int64_t, int32_t> make_ok(int64_t x) {
  return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::ok(x);
}

}  // namespace modules::wildcard
namespace modules::wildcard {
int64_t multiple_wildcards(int64_t x) {
  (void)(::modules::bapel_core::traits::Numeric<int64_t>::add(
      x, static_cast<int64_t>(1)));
  (void)(::modules::bapel_core::traits::Numeric<int64_t>::add(
      x, static_cast<int64_t>(2)));
  (void)(gt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(x),
                        ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                            static_cast<int64_t>(0))));
  if (gt_op<int64_t>(::modules::bapel_core::inherents::Ptr<int64_t>::mk(x),
                     ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                         static_cast<int64_t>(0)))) {
    x;
  } else {
    static_cast<int64_t>(0);
  };
  return x;
}

}  // namespace modules::wildcard
namespace modules::wildcard {
::modules::bapel_core::Result<int64_t, int32_t> wildcard_with_try(int64_t x) {
  {
    ::modules::bapel_core::Result<int64_t, int32_t> __bpl_pat2 =
        ::modules::wildcard::make_ok(x);
    {
      auto& __bpl_v0 = __bpl_pat2;
      if (__bpl_v0.index() == 0) {
        [[maybe_unused]] auto __bpl_tryv0 = std::get<0>(__bpl_v0);
        (void)__bpl_tryv0;
      } else if (__bpl_v0.index() == 1) {
        [[maybe_unused]] auto __bpl_trye1 = std::get<1>(__bpl_v0);
        return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::err(
            __bpl_trye1);
        ;
      }
    };
  };
  {
    ::modules::bapel_core::Result<int64_t, int32_t> __bpl_pat5 =
        ::modules::wildcard::make_ok(
            ::modules::bapel_core::traits::Numeric<int64_t>::add(
                x, static_cast<int64_t>(1)));
    {
      auto& __bpl_v1 = __bpl_pat5;
      if (__bpl_v1.index() == 0) {
        [[maybe_unused]] auto __bpl_tryv3 = std::get<0>(__bpl_v1);
        (void)__bpl_tryv3;
      } else if (__bpl_v1.index() == 1) {
        [[maybe_unused]] auto __bpl_trye4 = std::get<1>(__bpl_v1);
        return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::err(
            __bpl_trye4);
        ;
      }
    };
  };
  {
    ::modules::bapel_core::Result<int64_t, int32_t> __bpl_pat8 =
        ::modules::wildcard::make_ok(
            ::modules::bapel_core::traits::Numeric<int64_t>::add(
                x, static_cast<int64_t>(2)));
    {
      auto& __bpl_v2 = __bpl_pat8;
      if (__bpl_v2.index() == 0) {
        [[maybe_unused]] auto __bpl_tryv6 = std::get<0>(__bpl_v2);
        (void)__bpl_tryv6;
      } else if (__bpl_v2.index() == 1) {
        [[maybe_unused]] auto __bpl_trye7 = std::get<1>(__bpl_v2);
        return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::err(
            __bpl_trye7);
        ;
      }
    };
  };
  return ::modules::bapel_core::inherents::Result<int64_t, int32_t>::ok(x);
}

}  // namespace modules::wildcard
