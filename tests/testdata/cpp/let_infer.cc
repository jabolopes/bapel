
#include "let_infer.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/format.h"
#include "bapel/region.h"

namespace modules::let_infer {
int64_t test_let_infer() {
  int64_t i = static_cast<int64_t>(0);
  double x = static_cast<double>(1.5);
  (void)(x);
  {
    bapel::ArenaRegion __arena_r("r", &bapel::global_region());
    bapel::Region* r = &__arena_r.region;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec<int64_t>::mk(r);
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(42));
      int64_t n = ::modules::bapel_collections::inherents::Vec<int64_t>::size(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      ::modules::bapel_format::StringBuilder sb =
          ::modules::bapel_format::inherents::StringBuilder::mk(r);
      ::modules::bapel_format::inherents::StringBuilder::append(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_format::StringBuilder>::mk(sb),
          "hi");
      ::modules::bapel_core::String s =
          ::modules::bapel_format::inherents::StringBuilder::freeze(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_format::StringBuilder>::mk(sb));
      int64_t j = static_cast<int64_t>(0);
      while (true) {
        if (lt_op<int64_t>(
                ::modules::bapel_core::inherents::Ptr<int64_t>::mk(j),
                ::modules::bapel_core::inherents::Ptr<int64_t>::mk(n))) {
          j = ::modules::bapel_core::traits::Numeric<int64_t>::add(
              j, static_cast<int64_t>(1));
          std::monostate();
        } else {
          break;
          ;
        };
      };
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(i, j),
          ::modules::bapel_core::inherents::String::size(s));
    }
  };
}

}  // namespace modules::let_infer
