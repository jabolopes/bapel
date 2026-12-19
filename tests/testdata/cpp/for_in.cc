
#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"
#include "for_in_private.h"

namespace modules::for_in {
int64_t test_for_in() {
  {
    bapel::ArenaRegion __arena_r("r", &bapel::global_region());
    bapel::Region* r = &__arena_r.region;
    {
      ::modules::bapel_collections::Vec<int64_t> v =
          ::modules::bapel_collections::inherents::Vec::mk<int64_t>(r);
      ::modules::bapel_collections::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(1));
      ::modules::bapel_collections::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(2));
      ::modules::bapel_collections::inherents::Vec::push<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(3));
      int64_t sum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::VecIter<int64_t> __it =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Vec<int64_t>>::mk(v));
        while (true) {
          {
            auto __v_0 = ::modules::bapel_core::traits::Iterator<
                ::modules::bapel_collections::VecIter<int64_t>, int64_t>::
                next(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::VecIter<int64_t>>::mk(__it));
            if (__v_0.index() == 0) {
              break;
              ;
            } else if (__v_0.index() == 1) {
              [[maybe_unused]] auto& x = std::get<1>(__v_0);
              {
                if ((x) == (static_cast<int64_t>(2))) {
                  continue;
                  ;
                };
                sum = (sum) + (x);
              };
            }
          };
        };
      };
      {
        ::modules::bapel_collections::VecPtrIter<int64_t> __it =
            ::modules::bapel_core::traits::IterablePtr<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecPtrIter<int64_t>>::
                iter_ptr(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::Vec<int64_t>>::mk(v));
        while (true) {
          {
            auto __v_1 = ::modules::bapel_core::traits::Iterator<
                ::modules::bapel_collections::VecPtrIter<int64_t>, int64_t*>::
                next(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::VecPtrIter<int64_t>>::
                         mk(__it));
            if (__v_1.index() == 0) {
              break;
              ;
            } else if (__v_1.index() == 1) {
              [[maybe_unused]] auto& x = std::get<1>(__v_1);
              {
                ::RegionMutPtr::set<int64_t>(x,
                                             (::RegionMutPtr::get<int64_t>(x)) *
                                                 (static_cast<int64_t>(10)));
              };
            }
          };
        };
      };
      int64_t count = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::VecIter<int64_t> __it =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Vec<int64_t>>::mk(v));
        while (true) {
          {
            auto __v_2 = ::modules::bapel_core::traits::Iterator<
                ::modules::bapel_collections::VecIter<int64_t>, int64_t>::
                next(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::VecIter<int64_t>>::mk(__it));
            if (__v_2.index() == 0) {
              break;
              ;
            } else if (__v_2.index() == 1) {
              {
                count = (count) + (static_cast<int64_t>(1));
              };
            }
          };
        };
      };
      int64_t pairs = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::VecIter<int64_t> __it =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Vec<int64_t>>::mk(v));
        while (true) {
          {
            auto __v_3 = ::modules::bapel_core::traits::Iterator<
                ::modules::bapel_collections::VecIter<int64_t>, int64_t>::
                next(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::VecIter<int64_t>>::mk(__it));
            if (__v_3.index() == 0) {
              break;
              ;
            } else if (__v_3.index() == 1) {
              [[maybe_unused]] auto& a = std::get<1>(__v_3);
              {
                {
                  ::modules::bapel_collections::VecIter<int64_t> __it =
                      ::modules::bapel_core::traits::Iterable<
                          ::modules::bapel_collections::Vec<int64_t>,
                          ::modules::bapel_collections::VecIter<int64_t>>::
                          iter(::modules::bapel_core::inherents::Ptr<
                               ::modules::bapel_collections::Vec<int64_t>>::
                                   mk(v));
                  while (true) {
                    {
                      auto __v_4 = ::modules::bapel_core::traits::Iterator<
                          ::modules::bapel_collections::VecIter<int64_t>,
                          int64_t>::
                          next(::modules::bapel_core::inherents::Ptr<
                               ::modules::bapel_collections::VecIter<int64_t>>::
                                   mk(__it));
                      if (__v_4.index() == 0) {
                        break;
                        ;
                      } else if (__v_4.index() == 1) {
                        [[maybe_unused]] auto& b = std::get<1>(__v_4);
                        {
                          pairs = ((pairs) + (a)) + (b);
                        };
                      }
                    };
                  };
                };
              };
            }
          };
        };
      };
      ::modules::bapel_collections::Vec<::modules::for_in::Point> pts =
          ::modules::bapel_collections::inherents::Vec::mk<
              ::modules::for_in::Point>(r);
      ::modules::bapel_collections::inherents::Vec::push<
          ::modules::for_in::Point>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<::modules::for_in::Point>>::
              mk(pts),
          {.x = static_cast<int64_t>(3), .y = static_cast<int64_t>(4)});
      int64_t px = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::VecPtrIter<::modules::for_in::Point>
            __it = ::modules::bapel_core::traits::IterablePtr<
                ::modules::bapel_collections::Vec<::modules::for_in::Point>,
                ::modules::bapel_collections::VecPtrIter<
                    ::modules::for_in::Point>>::
                iter_ptr(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::Vec<
                             ::modules::for_in::Point>>::mk(pts));
        while (true) {
          {
            auto __v_5 = ::modules::bapel_core::traits::Iterator<
                ::modules::bapel_collections::VecPtrIter<
                    ::modules::for_in::Point>,
                ::modules::for_in::Point*>::
                next(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::VecPtrIter<
                         ::modules::for_in::Point>>::mk(__it));
            if (__v_5.index() == 0) {
              break;
              ;
            } else if (__v_5.index() == 1) {
              [[maybe_unused]] auto& p = std::get<1>(__v_5);
              {
                px =
                    (px) + (::RegionMutPtr::get<::modules::for_in::Point>(p).x);
              };
            }
          };
        };
      };
      ::modules::for_in::Range rng = {.cur = static_cast<int64_t>(0),
                                      .end = static_cast<int64_t>(5)};
      int64_t rsum = static_cast<int64_t>(0);
      {
        ::modules::for_in::Range __it = ::modules::bapel_core::traits::
            Iterable<::modules::for_in::Range, ::modules::for_in::Range>::iter(
                ::modules::bapel_core::inherents::Ptr<
                    ::modules::for_in::Range>::mk(rng));
        while (true) {
          {
            auto __v_6 = ::modules::bapel_core::traits::
                Iterator<::modules::for_in::Range, int64_t>::next(
                    ::modules::bapel_core::inherents::Ptr<
                        ::modules::for_in::Range>::mk(__it));
            if (__v_6.index() == 0) {
              break;
              ;
            } else if (__v_6.index() == 1) {
              [[maybe_unused]] auto& i = std::get<1>(__v_6);
              {
                rsum = (rsum) + (i);
              };
            }
          };
        };
      };
      return ((((sum) + (count)) + (pairs)) + (px)) + (rsum);
    }
  };
}

}  // namespace modules::for_in
namespace modules::bapel_core::traits {
::modules::bapel_core::Optional<int64_t>
Iterator<::modules::for_in::Range, int64_t>::next(
    ::modules::bapel_core::Ptr<::modules::for_in::Range> self) {
  if ((::modules::bapel_core::inherents::Ptr<::modules::for_in::Range>::get(
           self)
           .cur) <
      (::modules::bapel_core::inherents::Ptr<::modules::for_in::Range>::get(
           self)
           .end)) {
    int64_t v =
        ::modules::bapel_core::inherents::Ptr<::modules::for_in::Range>::get(
            self)
            .cur;
    ::modules::bapel_core::inherents::Ptr<::modules::for_in::Range>::get(self)
        .cur = (v) + (static_cast<int64_t>(1));
    return ::modules::bapel_core::inherents::Optional<int64_t>::some(v);
  } else {
    return ::modules::bapel_core::inherents::Optional<int64_t>::none();
  };
}

}  // namespace modules::bapel_core::traits
namespace modules::bapel_core::traits {
::modules::for_in::Range
Iterable<::modules::for_in::Range, ::modules::for_in::Range>::iter(
    ::modules::bapel_core::Ptr<::modules::for_in::Range> self) {
  return ::modules::bapel_core::inherents::Ptr<::modules::for_in::Range>::get(
      self);
}

}  // namespace modules::bapel_core::traits