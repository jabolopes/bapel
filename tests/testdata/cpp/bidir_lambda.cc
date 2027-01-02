
#include "bidir_lambda.h"

#include "bapel/core.h"
#include "bapel/region.h"
#include "bapel/sync.h"

namespace modules::bidir_lambda::internal {
int64_t apply(std::function<int64_t(int64_t)> f, int64_t x) { return f(x); }

}  // namespace modules::bidir_lambda::internal
namespace modules::bidir_lambda {
int64_t test_plain() {
  return ::modules::bidir_lambda::internal::apply(
      [](int64_t x) {
        return ::modules::bapel_core::traits::Numeric<int64_t>::add(
            x, static_cast<int64_t>(1));
      },
      static_cast<int64_t>(41));
}

}  // namespace modules::bidir_lambda
namespace modules::bidir_lambda {
int64_t test_sync(bapel::Region* reg) {
  ::modules::bapel_sync::SyncRegion<::modules::bidir_lambda::internal::Box> sr =
      ::modules::bapel_sync::inherents::
          SyncRegion<::modules::bidir_lambda::internal::Box>::mk(
              reg, [](bapel::Region* creg) {
                ::modules::bidir_lambda::internal::Box b = {.val = "hi"};
                return b;
              });
  return ::modules::bapel_sync::inherents::
      SyncRegion<::modules::bidir_lambda::internal::Box>::lock<int64_t>(
          sr,
          [](bapel::Region* creg,
             ::modules::bapel_core::Ptr<::modules::bidir_lambda::internal::Box>
                 b) {
            ::modules::bapel_core::String s =
                ::modules::bapel_core::inherents::String::clone_into(
                    ::modules::bapel_core::inherents::Ptr<
                        ::modules::bidir_lambda::internal::Box>::get(b)
                        .val,
                    creg);
            return ::modules::bapel_core::inherents::String::size(s);
          });
}

}  // namespace modules::bidir_lambda
