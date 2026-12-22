
#include "for_in.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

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
          ::modules::bapel_core::Optional<int64_t> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::VecIter<
                                         int64_t>>::mk(__it));
          {
            auto& __v_0 = __next;
            if (__v_0.index() == 0) {
              break;
              ;
            } else if (__v_0.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__v_0);
              {
                if ((x) == (static_cast<int64_t>(2))) {
                  continue;
                  ;
                };
                sum = (sum) + (x);
                std::monostate();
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
          ::modules::bapel_core::Optional<int64_t*> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecPtrIter<int64_t>, int64_t*>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::VecPtrIter<int64_t>>::
                           mk(__it));
          {
            auto& __v_1 = __next;
            if (__v_1.index() == 0) {
              break;
              ;
            } else if (__v_1.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__v_1);
              {
                ::RegionMutPtr::set<int64_t>(x,
                                             (::RegionMutPtr::get<int64_t>(x)) *
                                                 (static_cast<int64_t>(10)));
                std::monostate();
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
          ::modules::bapel_core::Optional<int64_t> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::VecIter<
                                         int64_t>>::mk(__it));
          {
            auto& __v_2 = __next;
            if (__v_2.index() == 0) {
              break;
              ;
            } else if (__v_2.index() == 1) {
              {
                count = (count) + (static_cast<int64_t>(1));
                std::monostate();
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
          ::modules::bapel_core::Optional<int64_t> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::VecIter<
                                         int64_t>>::mk(__it));
          {
            auto& __v_3 = __next;
            if (__v_3.index() == 0) {
              break;
              ;
            } else if (__v_3.index() == 1) {
              [[maybe_unused]] auto a = std::get<1>(__v_3);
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
                    ::modules::bapel_core::Optional<int64_t> __next =
                        ::modules::bapel_core::traits::Iterator<
                            ::modules::bapel_collections::VecIter<int64_t>,
                            int64_t>::
                            next(::modules::bapel_core::inherents::Ptr<
                                 ::modules::bapel_collections::VecIter<
                                     int64_t>>::mk(__it));
                    {
                      auto& __v_4 = __next;
                      if (__v_4.index() == 0) {
                        break;
                        ;
                      } else if (__v_4.index() == 1) {
                        [[maybe_unused]] auto b = std::get<1>(__v_4);
                        {
                          pairs = ((pairs) + (a)) + (b);
                          std::monostate();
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
          ::modules::bapel_core::Optional<::modules::for_in::Point*> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecPtrIter<
                      ::modules::for_in::Point>,
                  ::modules::for_in::Point*>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::VecPtrIter<
                           ::modules::for_in::Point>>::mk(__it));
          {
            auto& __v_5 = __next;
            if (__v_5.index() == 0) {
              break;
              ;
            } else if (__v_5.index() == 1) {
              [[maybe_unused]] auto p = std::get<1>(__v_5);
              {
                px =
                    (px) + (::RegionMutPtr::get<::modules::for_in::Point>(p).x);
                std::monostate();
              };
            }
          };
        };
      };
      int64_t rsum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::Range __it =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Range,
                ::modules::bapel_collections::Range>::
                iter(::modules::bapel_core::inherents::
                         Ptr<::modules::bapel_collections::Range>::mk(
                             ::modules::bapel_collections::inherents::Range::mk(
                                 static_cast<int64_t>(0),
                                 static_cast<int64_t>(5))));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __next =
              ::modules::bapel_core::traits::
                  Iterator<::modules::bapel_collections::Range, int64_t>::next(
                      ::modules::bapel_core::inherents::Ptr<
                          ::modules::bapel_collections::Range>::mk(__it));
          {
            auto& __v_6 = __next;
            if (__v_6.index() == 0) {
              break;
              ;
            } else if (__v_6.index() == 1) {
              [[maybe_unused]] auto i = std::get<1>(__v_6);
              {
                rsum = (rsum) + (i);
                std::monostate();
              };
            }
          };
        };
      };
      ::modules::bapel_collections::Slice<int64_t> sl =
          ::modules::bapel_collections::inherents::Vec::as_slice<int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      int64_t ssum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::SliceIter<int64_t> __it =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Slice<int64_t>,
                ::modules::bapel_collections::SliceIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Slice<int64_t>>::mk(sl));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::SliceIter<int64_t>, int64_t>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::SliceIter<int64_t>>::
                           mk(__it));
          {
            auto& __v_7 = __next;
            if (__v_7.index() == 0) {
              break;
              ;
            } else if (__v_7.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__v_7);
              {
                ssum = (ssum) + (x);
                std::monostate();
              };
            }
          };
        };
      };
      {
        ::modules::bapel_collections::SlicePtrIter<int64_t> __it =
            ::modules::bapel_core::traits::IterablePtr<
                ::modules::bapel_collections::Slice<int64_t>,
                ::modules::bapel_collections::SlicePtrIter<int64_t>>::
                iter_ptr(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::Slice<int64_t>>::mk(sl));
        while (true) {
          ::modules::bapel_core::Optional<const int64_t*> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::SlicePtrIter<int64_t>,
                  const int64_t*>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::SlicePtrIter<int64_t>>::
                           mk(__it));
          {
            auto& __v_8 = __next;
            if (__v_8.index() == 0) {
              break;
              ;
            } else if (__v_8.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__v_8);
              {
                ssum = (ssum) + (::RegionPtr::get<int64_t>(x));
                std::monostate();
              };
            }
          };
        };
      };
      ::modules::bapel_collections::MutSlice<int64_t> msl =
          ::modules::bapel_collections::inherents::Vec::as_mut_slice<int64_t>(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      {
        ::modules::bapel_collections::MutSlicePtrIter<int64_t> __it =
            ::modules::bapel_core::traits::IterablePtr<
                ::modules::bapel_collections::MutSlice<int64_t>,
                ::modules::bapel_collections::MutSlicePtrIter<int64_t>>::
                iter_ptr(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::MutSlice<int64_t>>::
                             mk(msl));
        while (true) {
          ::modules::bapel_core::Optional<int64_t*> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::MutSlicePtrIter<int64_t>,
                  int64_t*>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::MutSlicePtrIter<int64_t>>::
                           mk(__it));
          {
            auto& __v_9 = __next;
            if (__v_9.index() == 0) {
              break;
              ;
            } else if (__v_9.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__v_9);
              {
                ::RegionMutPtr::set<int64_t>(x,
                                             (::RegionMutPtr::get<int64_t>(x)) +
                                                 (static_cast<int64_t>(1)));
                std::monostate();
              };
            }
          };
        };
      };
      int64_t msum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::MutSliceIter<int64_t> __it =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::MutSlice<int64_t>,
                ::modules::bapel_collections::MutSliceIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::MutSlice<int64_t>>::mk(msl));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::MutSliceIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::
                                             MutSliceIter<int64_t>>::mk(__it));
          {
            auto& __v_10 = __next;
            if (__v_10.index() == 0) {
              break;
              ;
            } else if (__v_10.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__v_10);
              {
                msum = (msum) + (x);
                std::monostate();
              };
            }
          };
        };
      };
      ::modules::bapel_collections::Map<int64_t, int64_t> mp =
          ::modules::bapel_collections::inherents::Map::mk<int64_t, int64_t>(r);
      ::modules::bapel_collections::inherents::Map::insert<int64_t, int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Map<int64_t, int64_t>>::mk(mp),
          static_cast<int64_t>(1), static_cast<int64_t>(10));
      ::modules::bapel_collections::inherents::Map::insert<int64_t, int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Map<int64_t, int64_t>>::mk(mp),
          static_cast<int64_t>(2), static_cast<int64_t>(20));
      int64_t map_sum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::MapIter<int64_t, int64_t> __it =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Map<int64_t, int64_t>,
                ::modules::bapel_collections::MapIter<int64_t, int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Map<int64_t,
                                                       int64_t>>::mk(mp));
        while (true) {
          ::modules::bapel_core::Optional<std::tuple<int64_t, int64_t>> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::MapIter<int64_t, int64_t>,
                  std::tuple<int64_t, int64_t>>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::MapIter<
                           int64_t, int64_t>>::mk(__it));
          {
            auto& __v_11 = __next;
            if (__v_11.index() == 0) {
              break;
              ;
            } else if (__v_11.index() == 1) {
              [[maybe_unused]] auto kv = std::get<1>(__v_11);
              {
                map_sum = ((map_sum) + (std::get<0>(kv))) + (std::get<1>(kv));
                std::monostate();
              };
            }
          };
        };
      };
      ::modules::bapel_collections::Set<int64_t> st =
          ::modules::bapel_collections::inherents::Set::mk<int64_t>(r);
      ::modules::bapel_collections::inherents::Set::insert<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Set<int64_t>>::mk(st),
          static_cast<int64_t>(5));
      ::modules::bapel_collections::inherents::Set::insert<int64_t>(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Set<int64_t>>::mk(st),
          static_cast<int64_t>(7));
      int64_t set_sum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::SetIter<int64_t> __it =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Set<int64_t>,
                ::modules::bapel_collections::SetIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Set<int64_t>>::mk(st));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __next =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::SetIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::SetIter<
                                         int64_t>>::mk(__it));
          {
            auto& __v_12 = __next;
            if (__v_12.index() == 0) {
              break;
              ;
            } else if (__v_12.index() == 1) {
              [[maybe_unused]] auto k = std::get<1>(__v_12);
              {
                set_sum = (set_sum) + (k);
                std::monostate();
              };
            }
          };
        };
      };
      return ((((((((sum) + (count)) + (pairs)) + (px)) + (rsum)) + (ssum)) +
               (msum)) +
              (map_sum)) +
             (set_sum);
    }
  };
}

}  // namespace modules::for_in
