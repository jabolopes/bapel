
#include "bapel/core.h"
#include "bapel/region.h"
#include "region_global_private.h"

namespace modules::region_global::internal {
int64_t testGlobalAlloc() {
  ::modules::bapel_region::GlobalMutPtr<::modules::region_global::Node> p =
      ::Global::alloc<::modules::region_global::Node>(
          {.val = static_cast<int64_t>(42)});
  if (!(::inherents::GlobalMutPtr<::modules::region_global::Node>::is_set(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  ::inherents::GlobalMutPtr<::modules::region_global::Node>::set(
      p, {.val = static_cast<int64_t>(99)});
  ::modules::bapel_region::GlobalPtr<::modules::region_global::Node> rp =
      ::inherents::GlobalMutPtr<::modules::region_global::Node>::as_ptr(p);
  if (::inherents::GlobalPtr<::modules::region_global::Node>::is_set(rp)) {
    ::modules::region_global::Node n =
        ::inherents::GlobalPtr<::modules::region_global::Node>::get(rp);
    return n.val;
    ;
  };
  return static_cast<int64_t>(0);
}

}  // namespace modules::region_global::internal
namespace modules::region_global::internal {
bool testUnsetAndOom() {
  ::modules::bapel_region::GlobalPtr<int64_t> u =
      ::inherents::GlobalPtr<int64_t>::unset();
  return (!(::inherents::GlobalPtr<int64_t>::is_set(u))) &&
         (!(::Global::is_oom()));
}

}  // namespace modules::region_global::internal
