
#include "bapel/core.h"
#include "bapel/region.h"
#include "bapel/stl.h"
#include "region_global_private.h"

int64_t testGlobalAlloc() {
  ::GlobalMutPtr<::Node> p =
      ::Global::alloc<::Node>({.val = static_cast<int64_t>(42)});
  if (!(::inherents::GlobalMutPtr<::Node>::is_set(p))) {
    return static_cast<int64_t>(0);
    ;
  };
  ::inherents::GlobalMutPtr<::Node>::set(p, {.val = static_cast<int64_t>(99)});
  ::GlobalPtr<::Node> rp = ::inherents::GlobalMutPtr<::Node>::as_ptr(p);
  if (::inherents::GlobalPtr<::Node>::is_set(rp)) {
    ::Node n = ::inherents::GlobalPtr<::Node>::get(rp);
    return n.val;
    ;
  };
  return static_cast<int64_t>(0);
}

bool testUnsetAndOom() {
  ::GlobalPtr<int64_t> u = ::inherents::GlobalPtr<int64_t>::unset();
  return (!(::inherents::GlobalPtr<int64_t>::is_set(u))) &&
         (!(::Global::is_oom()));
}
