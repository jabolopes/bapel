
#include "block_semicolon.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

namespace modules::block_semicolon {
std::monostate push_one(
    ::modules::bapel_core::Ptr<::modules::bapel_collections::Vec<int64_t>> v,
    int64_t x) {
  ::modules::bapel_collections::inherents::Vec<int64_t>::push(v, x);
  return std::monostate();
}

}  // namespace modules::block_semicolon
namespace modules::block_semicolon {
std::monostate let_only() {
  int64_t x = static_cast<int64_t>(42);
  return std::monostate();
}

}  // namespace modules::block_semicolon
namespace modules::block_semicolon {
int64_t test_blocks(bool flag) {
  {
    bapel::ArenaRegion __arena_r("r", &bapel::global_region());
    bapel::Region* r = &__arena_r.region;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec<int64_t>::mk(r);
      if (flag) {
        ::modules::bapel_collections::inherents::Vec<int64_t>::push(
            ::modules::bapel_core::inherents::Ptr<
                ::modules::bapel_collections::Vec<int64_t>>::mk(v),
            static_cast<int64_t>(10));
        std::monostate();
      };
      ::modules::bapel_core::Optional<int64_t> opt =
          ::modules::bapel_core::inherents::Optional<int64_t>::some(
              static_cast<int64_t>(20));
      {
        auto& __bpl_v0 = opt;
        if (__bpl_v0.index() == 1) {
          [[maybe_unused]] auto x = std::get<1>(__bpl_v0);
          {
            ::modules::bapel_collections::inherents::Vec<int64_t>::push(
                ::modules::bapel_core::inherents::Ptr<
                    ::modules::bapel_collections::Vec<int64_t>>::mk(v),
                x);
            std::monostate();
          };
        } else if (__bpl_v0.index() == 0) {
          std::monostate();
        }
      };
      ::modules::bapel_collections::Vec<int64_t> copy =
          ::modules::bapel_collections::inherents::Vec<int64_t>::mk(r);
      {
        ::modules::bapel_collections::VecIter<int64_t> __bpl_it0 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Vec<int64_t>>::mk(v));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __bpl_next1 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::VecIter<
                                         int64_t>>::mk(__bpl_it0));
          {
            auto& __bpl_v1 = __bpl_next1;
            if (__bpl_v1.index() == 0) {
              break;
              ;
            } else if (__bpl_v1.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__bpl_v1);
              {
                ::modules::bapel_collections::inherents::Vec<int64_t>::push(
                    ::modules::bapel_core::inherents::Ptr<
                        ::modules::bapel_collections::Vec<int64_t>>::mk(copy),
                    x);
                std::monostate();
              };
            }
          };
        };
      };
      int64_t early;
      if (!(flag)) {
        return static_cast<int64_t>(0);
        ;
      } else {
        early = static_cast<int64_t>(1);
      };
      int64_t sum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::VecIter<int64_t> __bpl_it2 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Vec<int64_t>>::mk(copy));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __bpl_next3 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::VecIter<
                                         int64_t>>::mk(__bpl_it2));
          {
            auto& __bpl_v2 = __bpl_next3;
            if (__bpl_v2.index() == 0) {
              break;
              ;
            } else if (__bpl_v2.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__bpl_v2);
              {
                if (eq_op<int64_t>(
                        ::modules::bapel_core::inherents::Ptr<int64_t>::mk(x),
                        ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                            static_cast<int64_t>(10)))) {
                  continue;
                  ;
                };
                sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(sum,
                                                                           x);
                if (gt_op<int64_t>(
                        ::modules::bapel_core::inherents::Ptr<int64_t>::mk(sum),
                        ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                            static_cast<int64_t>(100)))) {
                  break;
                  ;
                };
              };
            }
          };
        };
      };
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(sum, early);
    }
  };
}

}  // namespace modules::block_semicolon
