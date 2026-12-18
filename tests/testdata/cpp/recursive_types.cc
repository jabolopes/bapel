
#include "bapel/core.h"
#include "bapel/region.h"
#include "recursive_types_private.h"

namespace modules::recursive_types {
::modules::recursive_types::Node mkNode(int64_t v) {
  return {.val = v,
          .next = ::modules::bapel_region::RegionPtr::unset<
              ::modules::recursive_types::Node>()};
}

}  // namespace modules::recursive_types
namespace modules::recursive_types {
int64_t sumList(const ::modules::recursive_types::IntList* l) {
  {
    auto __v_0 = ::RegionPtr::get<::modules::recursive_types::IntList>(l);
    if (__v_0.index() == 0) {
      auto& u = std::get<0>(__v_0);
      return static_cast<int64_t>(0);
    } else if (__v_0.index() == 1) {
      auto& pair = std::get<1>(__v_0);
      return (std::get<0>(pair)) +
             (::modules::recursive_types::sumList(std::get<1>(pair)));
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::recursive_types
namespace modules::recursive_types {
::modules::recursive_types::Expr mkApp(
    const ::modules::recursive_types::Expr* f,
    const ::modules::recursive_types::Expr* a) {
  return ::modules::recursive_types::Expr(
      std::in_place_index<1>,
      ::anonymous::__anonym_3018189094238766321{.fun = f, .arg = a});
}

}  // namespace modules::recursive_types
