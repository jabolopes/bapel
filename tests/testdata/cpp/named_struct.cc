
#include "named_struct.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"
#include "bapel/sync.h"

namespace modules::named_struct {
::modules::named_struct::Point make_point() {
  ::modules::named_struct::Point p = ::modules::named_struct::Point{
      .x = static_cast<int64_t>(1), .y = static_cast<int64_t>(2)};
  return p;
}

}  // namespace modules::named_struct
namespace modules::named_struct {
int64_t test_vec_and_sync(bapel::Region* reg) {
  ::modules::bapel_collections::Vec<::modules::named_struct::Point> pts =
      ::modules::bapel_collections::inherents::Vec<
          ::modules::named_struct::Point>::mk(reg);
  ::modules::bapel_collections::inherents::Vec<::modules::named_struct::Point>::
      push(::modules::bapel_core::inherents::Ptr<
               ::modules::bapel_collections::Vec<
                   ::modules::named_struct::Point>>::mk(pts),
           ::modules::named_struct::Point{.x = static_cast<int64_t>(10),
                                          .y = static_cast<int64_t>(20)});
  ::modules::bapel_sync::SyncRegion<::modules::named_struct::Box> sr =
      ::modules::bapel_sync::inherents::SyncRegion<
          ::modules::named_struct::Box>::mk(reg, [](bapel::Region* creg) {
        ::modules::bapel_core::String s =
            ::modules::bapel_core::inherents::String::clone_into("hello", creg);
        return ::modules::named_struct::Box{.val = s};
      });
  return ::modules::bapel_sync::inherents::
      SyncRegion<::modules::named_struct::Box>::lock<int64_t>(
          sr, [pts](bapel::Region* creg,
                    ::modules::bapel_core::Ptr<::modules::named_struct::Box>
                        b) mutable {
            ::modules::bapel_core::String s =
                ::modules::bapel_core::inherents::String::clone_into(
                    ::modules::bapel_core::inherents::Ptr<
                        ::modules::named_struct::Box>::get(b)
                        .val,
                    creg);
            return ::modules::bapel_core::traits::Numeric<int64_t>::add(
                ::modules::bapel_core::inherents::String::size(s),
                ::modules::bapel_collections::inherents::
                    Vec<::modules::named_struct::Point>::size(
                        ::modules::bapel_core::inherents::Ptr<
                            ::modules::bapel_collections::Vec<
                                ::modules::named_struct::Point>>::mk(pts)));
          });
}

}  // namespace modules::named_struct
