
#include "match_by_ref.h"

#include "bapel/core.h"

namespace modules::match_by_ref {
int64_t increment(
    ::modules::bapel_core::Ptr<::modules::match_by_ref::Counter> c) {
  {
    auto& __bpl_v0 = ::modules::bapel_core::inherents::Ptr<
        ::modules::match_by_ref::Counter>::get(c);
    if (__bpl_v0.index() == 0) {
      return static_cast<int64_t>(0);
    } else if (__bpl_v0.index() == 1) {
      [[maybe_unused]] auto v = &std::get<1>(__bpl_v0);
      {
        ::modules::bapel_core::inherents::Ptr<
            ::modules::match_by_ref::Counter_value>::get(v)
            .n = ::modules::bapel_core::traits::Numeric<int64_t>::add(
            ::modules::bapel_core::inherents::Ptr<
                ::modules::match_by_ref::Counter_value>::get(v)
                .n,
            static_cast<int64_t>(1));
        return ::modules::bapel_core::inherents::Ptr<
                   ::modules::match_by_ref::Counter_value>::get(v)
            .n;
      };
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::match_by_ref
namespace modules::match_by_ref {
int64_t peek(::modules::bapel_core::Ptr<::modules::match_by_ref::Counter> c) {
  {
    auto& __bpl_v1 = ::modules::bapel_core::inherents::Ptr<
        ::modules::match_by_ref::Counter>::get(c);
    if (__bpl_v1.index() == 0) {
      return static_cast<int64_t>(0);
    } else if (__bpl_v1.index() == 1) {
      [[maybe_unused]] auto v = &std::get<1>(__bpl_v1);
      return ::modules::bapel_core::inherents::Ptr<
                 ::modules::match_by_ref::Counter_value>::get(v)
          .n;
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::match_by_ref
namespace modules::match_by_ref::inherents {
::modules::match_by_ref::Counter Counter::empty() {
  return ::modules::match_by_ref::Counter(std::in_place_index<0>,
                                          std::monostate());
}

::modules::match_by_ref::Counter Counter::value(
    ::modules::match_by_ref::Counter_value val) {
  return ::modules::match_by_ref::Counter(std::in_place_index<1>, val);
}

}  // namespace modules::match_by_ref::inherents