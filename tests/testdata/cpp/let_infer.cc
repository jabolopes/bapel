
#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"
#include "let_infer_private.h"

namespace modules::let_infer {
int64_t test_let_infer() {
  int64_t i = static_cast<int64_t>(0);
  double x = static_cast<double>(1.5);
  (void)(x);
  {
    std::pmr::monotonic_buffer_resource __arena_r(bapel::global_region().alloc);
    bapel::Region __reg_r(&__arena_r);
    bapel::Region* r = &__reg_r;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec::mk<int64_t>(r);
      ::modules::bapel_collections::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(42));
      int64_t n = ::modules::bapel_collections::inherents::Vec::size<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      ::modules::bapel_core::StringBuilder sb =
          ::modules::bapel_core::inherents::StringBuilder::mk(r);
      ::modules::bapel_core::inherents::StringBuilder::append(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_core::StringBuilder>::mk(sb),
          "hi");
      ::modules::bapel_core::String s =
          ::modules::bapel_core::inherents::StringBuilder::freeze(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_core::StringBuilder>::mk(sb));
      int64_t j = static_cast<int64_t>(0);
      while (true) {
        if ((j) < (n)) {
          j = (j) + (static_cast<int64_t>(1));
        } else {
          break;
          ;
        };
      };
      return ((i) + (j)) + (::modules::bapel_core::inherents::String::size(s));
    }
  };
}

}  // namespace modules::let_infer
