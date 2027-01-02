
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
          ::modules::bapel_collections::inherents::Vec<int64_t>::mk(r);
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(1));
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(2));
      ::modules::bapel_collections::inherents::Vec<int64_t>::push(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Vec<int64_t>>::mk(v),
          static_cast<int64_t>(3));
      int64_t sum = static_cast<int64_t>(0);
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
            auto& __bpl_v0 = __bpl_next1;
            if (__bpl_v0.index() == 0) {
              break;
              ;
            } else if (__bpl_v0.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__bpl_v0);
              {
                if (eq_op<int64_t>(
                        ::modules::bapel_core::inherents::Ptr<int64_t>::mk(x),
                        ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
                            static_cast<int64_t>(2)))) {
                  continue;
                  ;
                };
                sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(sum,
                                                                           x);
                std::monostate();
              };
            }
          };
        };
      };
      {
        ::modules::bapel_collections::VecPtrIter<int64_t> __bpl_it2 =
            ::modules::bapel_core::traits::IterablePtr<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecPtrIter<int64_t>>::
                iter_ptr(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::Vec<int64_t>>::mk(v));
        while (true) {
          ::modules::bapel_core::Optional<int64_t*> __bpl_next3 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecPtrIter<int64_t>, int64_t*>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::VecPtrIter<int64_t>>::
                           mk(__bpl_it2));
          {
            auto& __bpl_v1 = __bpl_next3;
            if (__bpl_v1.index() == 0) {
              break;
              ;
            } else if (__bpl_v1.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__bpl_v1);
              {
                ::RegionMutPtr::set<int64_t>(
                    x, ::modules::bapel_core::traits::Numeric<int64_t>::mul(
                           ::RegionMutPtr::get<int64_t>(x),
                           static_cast<int64_t>(10)));
                std::monostate();
              };
            }
          };
        };
      };
      int64_t count = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::VecIter<int64_t> __bpl_it4 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Vec<int64_t>>::mk(v));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __bpl_next5 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::VecIter<
                                         int64_t>>::mk(__bpl_it4));
          {
            auto& __bpl_v2 = __bpl_next5;
            if (__bpl_v2.index() == 0) {
              break;
              ;
            } else if (__bpl_v2.index() == 1) {
              {
                count = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    count, static_cast<int64_t>(1));
                std::monostate();
              };
            }
          };
        };
      };
      int64_t pairs = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::VecIter<int64_t> __bpl_it8 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Vec<int64_t>,
                ::modules::bapel_collections::VecIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Vec<int64_t>>::mk(v));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __bpl_next9 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::VecIter<
                                         int64_t>>::mk(__bpl_it8));
          {
            auto& __bpl_v3 = __bpl_next9;
            if (__bpl_v3.index() == 0) {
              break;
              ;
            } else if (__bpl_v3.index() == 1) {
              [[maybe_unused]] auto a = std::get<1>(__bpl_v3);
              {
                {
                  ::modules::bapel_collections::VecIter<int64_t> __bpl_it6 =
                      ::modules::bapel_core::traits::Iterable<
                          ::modules::bapel_collections::Vec<int64_t>,
                          ::modules::bapel_collections::VecIter<int64_t>>::
                          iter(::modules::bapel_core::inherents::Ptr<
                               ::modules::bapel_collections::Vec<int64_t>>::
                                   mk(v));
                  while (true) {
                    ::modules::bapel_core::Optional<int64_t> __bpl_next7 =
                        ::modules::bapel_core::traits::Iterator<
                            ::modules::bapel_collections::VecIter<int64_t>,
                            int64_t>::
                            next(::modules::bapel_core::inherents::Ptr<
                                 ::modules::bapel_collections::VecIter<
                                     int64_t>>::mk(__bpl_it6));
                    {
                      auto& __bpl_v4 = __bpl_next7;
                      if (__bpl_v4.index() == 0) {
                        break;
                        ;
                      } else if (__bpl_v4.index() == 1) {
                        [[maybe_unused]] auto b = std::get<1>(__bpl_v4);
                        {
                          pairs = ::modules::bapel_core::traits::Numeric<
                              int64_t>::add(::modules::bapel_core::traits::
                                                Numeric<int64_t>::add(pairs, a),
                                            b);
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
          ::modules::bapel_collections::inherents::Vec<
              ::modules::for_in::Point>::mk(r);
      ::modules::bapel_collections::inherents::Vec<::modules::for_in::Point>::
          push(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<::modules::for_in::Point>>::
                  mk(pts),
              {.x = static_cast<int64_t>(3), .y = static_cast<int64_t>(4)});
      int64_t px = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::VecPtrIter<::modules::for_in::Point>
            __bpl_it10 = ::modules::bapel_core::traits::IterablePtr<
                ::modules::bapel_collections::Vec<::modules::for_in::Point>,
                ::modules::bapel_collections::VecPtrIter<
                    ::modules::for_in::Point>>::
                iter_ptr(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::Vec<
                             ::modules::for_in::Point>>::mk(pts));
        while (true) {
          ::modules::bapel_core::Optional<::modules::for_in::Point*>
              __bpl_next11 = ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::VecPtrIter<
                      ::modules::for_in::Point>,
                  ::modules::for_in::Point*>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::VecPtrIter<
                           ::modules::for_in::Point>>::mk(__bpl_it10));
          {
            auto& __bpl_v5 = __bpl_next11;
            if (__bpl_v5.index() == 0) {
              break;
              ;
            } else if (__bpl_v5.index() == 1) {
              [[maybe_unused]] auto p = std::get<1>(__bpl_v5);
              {
                px = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    px, ::RegionMutPtr::get<::modules::for_in::Point>(p).x);
                std::monostate();
              };
            }
          };
        };
      };
      int64_t rsum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::Range __bpl_it12 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Range,
                ::modules::bapel_collections::Range>::
                iter(::modules::bapel_core::inherents::
                         Ptr<::modules::bapel_collections::Range>::mk(
                             ::modules::bapel_collections::inherents::Range::mk(
                                 static_cast<int64_t>(0),
                                 static_cast<int64_t>(5))));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __bpl_next13 =
              ::modules::bapel_core::traits::
                  Iterator<::modules::bapel_collections::Range, int64_t>::next(
                      ::modules::bapel_core::inherents::Ptr<
                          ::modules::bapel_collections::Range>::mk(__bpl_it12));
          {
            auto& __bpl_v6 = __bpl_next13;
            if (__bpl_v6.index() == 0) {
              break;
              ;
            } else if (__bpl_v6.index() == 1) {
              [[maybe_unused]] auto i = std::get<1>(__bpl_v6);
              {
                rsum = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    rsum, i);
                std::monostate();
              };
            }
          };
        };
      };
      ::modules::bapel_collections::Slice<int64_t> sl =
          ::modules::bapel_collections::inherents::Vec<int64_t>::as_slice(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      int64_t ssum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::SliceIter<int64_t> __bpl_it14 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Slice<int64_t>,
                ::modules::bapel_collections::SliceIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Slice<int64_t>>::mk(sl));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __bpl_next15 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::SliceIter<int64_t>, int64_t>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::SliceIter<int64_t>>::
                           mk(__bpl_it14));
          {
            auto& __bpl_v7 = __bpl_next15;
            if (__bpl_v7.index() == 0) {
              break;
              ;
            } else if (__bpl_v7.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__bpl_v7);
              {
                ssum = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    ssum, x);
                std::monostate();
              };
            }
          };
        };
      };
      {
        ::modules::bapel_collections::SlicePtrIter<int64_t> __bpl_it16 =
            ::modules::bapel_core::traits::IterablePtr<
                ::modules::bapel_collections::Slice<int64_t>,
                ::modules::bapel_collections::SlicePtrIter<int64_t>>::
                iter_ptr(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::Slice<int64_t>>::mk(sl));
        while (true) {
          ::modules::bapel_core::Optional<const int64_t*> __bpl_next17 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::SlicePtrIter<int64_t>,
                  const int64_t*>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::SlicePtrIter<int64_t>>::
                           mk(__bpl_it16));
          {
            auto& __bpl_v8 = __bpl_next17;
            if (__bpl_v8.index() == 0) {
              break;
              ;
            } else if (__bpl_v8.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__bpl_v8);
              {
                ssum = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    ssum, ::RegionPtr::get<int64_t>(x));
                std::monostate();
              };
            }
          };
        };
      };
      ::modules::bapel_collections::MutSlice<int64_t> msl =
          ::modules::bapel_collections::inherents::Vec<int64_t>::as_mut_slice(
              ::modules::bapel_core::inherents::Ptr<
                  ::modules::bapel_collections::Vec<int64_t>>::mk(v));
      {
        ::modules::bapel_collections::MutSlicePtrIter<int64_t> __bpl_it18 =
            ::modules::bapel_core::traits::IterablePtr<
                ::modules::bapel_collections::MutSlice<int64_t>,
                ::modules::bapel_collections::MutSlicePtrIter<int64_t>>::
                iter_ptr(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::MutSlice<int64_t>>::
                             mk(msl));
        while (true) {
          ::modules::bapel_core::Optional<int64_t*> __bpl_next19 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::MutSlicePtrIter<int64_t>,
                  int64_t*>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::MutSlicePtrIter<int64_t>>::
                           mk(__bpl_it18));
          {
            auto& __bpl_v9 = __bpl_next19;
            if (__bpl_v9.index() == 0) {
              break;
              ;
            } else if (__bpl_v9.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__bpl_v9);
              {
                ::RegionMutPtr::set<int64_t>(
                    x, ::modules::bapel_core::traits::Numeric<int64_t>::add(
                           ::RegionMutPtr::get<int64_t>(x),
                           static_cast<int64_t>(1)));
                std::monostate();
              };
            }
          };
        };
      };
      int64_t msum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::MutSliceIter<int64_t> __bpl_it20 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::MutSlice<int64_t>,
                ::modules::bapel_collections::MutSliceIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::MutSlice<int64_t>>::mk(msl));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __bpl_next21 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::MutSliceIter<int64_t>,
                  int64_t>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::MutSliceIter<int64_t>>::
                           mk(__bpl_it20));
          {
            auto& __bpl_v10 = __bpl_next21;
            if (__bpl_v10.index() == 0) {
              break;
              ;
            } else if (__bpl_v10.index() == 1) {
              [[maybe_unused]] auto x = std::get<1>(__bpl_v10);
              {
                msum = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    msum, x);
                std::monostate();
              };
            }
          };
        };
      };
      ::modules::bapel_collections::Map<int64_t, int64_t> mp =
          ::modules::bapel_collections::inherents::Map<int64_t, int64_t>::mk(r);
      ::modules::bapel_collections::inherents::Map<int64_t, int64_t>::insert(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Map<int64_t, int64_t>>::mk(mp),
          static_cast<int64_t>(1), static_cast<int64_t>(10));
      ::modules::bapel_collections::inherents::Map<int64_t, int64_t>::insert(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Map<int64_t, int64_t>>::mk(mp),
          static_cast<int64_t>(2), static_cast<int64_t>(20));
      int64_t map_sum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::MapIter<int64_t, int64_t> __bpl_it22 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Map<int64_t, int64_t>,
                ::modules::bapel_collections::MapIter<int64_t, int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Map<int64_t,
                                                       int64_t>>::mk(mp));
        while (true) {
          ::modules::bapel_core::Optional<std::tuple<int64_t, int64_t>>
              __bpl_next23 = ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::MapIter<int64_t, int64_t>,
                  std::tuple<int64_t, int64_t>>::
                  next(::modules::bapel_core::inherents::Ptr<
                       ::modules::bapel_collections::MapIter<
                           int64_t, int64_t>>::mk(__bpl_it22));
          {
            auto& __bpl_v11 = __bpl_next23;
            if (__bpl_v11.index() == 0) {
              break;
              ;
            } else if (__bpl_v11.index() == 1) {
              [[maybe_unused]] auto kv = std::get<1>(__bpl_v11);
              {
                map_sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    ::modules::bapel_core::traits::Numeric<int64_t>::add(
                        map_sum, std::get<0>(kv)),
                    std::get<1>(kv));
                std::monostate();
              };
            }
          };
        };
      };
      ::modules::bapel_collections::Set<int64_t> st =
          ::modules::bapel_collections::inherents::Set<int64_t>::mk(r);
      ::modules::bapel_collections::inherents::Set<int64_t>::insert(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Set<int64_t>>::mk(st),
          static_cast<int64_t>(5));
      ::modules::bapel_collections::inherents::Set<int64_t>::insert(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::bapel_collections::Set<int64_t>>::mk(st),
          static_cast<int64_t>(7));
      int64_t set_sum = static_cast<int64_t>(0);
      {
        ::modules::bapel_collections::SetIter<int64_t> __bpl_it24 =
            ::modules::bapel_core::traits::Iterable<
                ::modules::bapel_collections::Set<int64_t>,
                ::modules::bapel_collections::SetIter<int64_t>>::
                iter(::modules::bapel_core::inherents::Ptr<
                     ::modules::bapel_collections::Set<int64_t>>::mk(st));
        while (true) {
          ::modules::bapel_core::Optional<int64_t> __bpl_next25 =
              ::modules::bapel_core::traits::Iterator<
                  ::modules::bapel_collections::SetIter<int64_t>,
                  int64_t>::next(::modules::bapel_core::inherents::
                                     Ptr<::modules::bapel_collections::SetIter<
                                         int64_t>>::mk(__bpl_it24));
          {
            auto& __bpl_v12 = __bpl_next25;
            if (__bpl_v12.index() == 0) {
              break;
              ;
            } else if (__bpl_v12.index() == 1) {
              [[maybe_unused]] auto k = std::get<1>(__bpl_v12);
              {
                set_sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                    set_sum, k);
                std::monostate();
              };
            }
          };
        };
      };
      return ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_core::traits::Numeric<int64_t>::add(
                  ::modules::bapel_core::traits::Numeric<int64_t>::add(
                      ::modules::bapel_core::traits::Numeric<int64_t>::add(
                          ::modules::bapel_core::traits::Numeric<int64_t>::add(
                              ::modules::bapel_core::traits::Numeric<int64_t>::
                                  add(::modules::bapel_core::traits::Numeric<
                                          int64_t>::add(sum, count),
                                      pairs),
                              px),
                          rsum),
                      ssum),
                  msum),
              map_sum),
          set_sum);
    }
  };
}

}  // namespace modules::for_in
