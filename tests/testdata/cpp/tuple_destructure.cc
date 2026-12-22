
#include "tuple_destructure.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

namespace modules::tuple_destructure {
int64_t let_destructure() {
  std::tuple<int64_t, int64_t> __pat_0 =
      std::make_tuple(static_cast<int64_t>(10), static_cast<int64_t>(20));
  int64_t a = std::get<0>(__pat_0);
  int64_t b = std::get<1>(__pat_0);
  std::tuple<int64_t, std::tuple<int64_t, int64_t>> __pat_1 = std::make_tuple(
      static_cast<int64_t>(1),
      std::make_tuple(static_cast<int64_t>(2), static_cast<int64_t>(3)));
  int64_t c = std::get<0>(__pat_1);
  int64_t d = std::get<0>(std::get<1>(__pat_1));
  std::tuple<int64_t, int64_t> __pat_2 =
      std::make_tuple(static_cast<int64_t>(100), static_cast<int64_t>(200));
  int64_t x = std::get<0>(__pat_2);
  ::modules::bapel_core::Ptr<int64_t> y =
      ::modules::bapel_core::inherents::Ptr<int64_t>::mk(std::get<1>(__pat_2));
  ::modules::bapel_core::inherents::Ptr<int64_t>::get(y) =
      (::modules::bapel_core::inherents::Ptr<int64_t>::get(y)) +
      (static_cast<int64_t>(1));
  int64_t v = static_cast<int64_t>(5);
  ::modules::bapel_core::Ptr<int64_t> z =
      ::modules::bapel_core::inherents::Ptr<int64_t>::mk(v);
  ::modules::bapel_core::inherents::Ptr<int64_t>::get(z) =
      (::modules::bapel_core::inherents::Ptr<int64_t>::get(z)) +
      (static_cast<int64_t>(1));
  return ((((((a) + (b)) + (c)) + (d)) + (x)) +
          (::modules::bapel_core::inherents::Ptr<int64_t>::get(y))) +
         (::modules::bapel_core::inherents::Ptr<int64_t>::get(z));
}

}  // namespace modules::tuple_destructure
namespace modules::tuple_destructure {
int64_t match_destructure(::modules::tuple_destructure::Pair p) {
  {
    auto& __v_0 = p;
    if (__v_0.index() == 0) {
      return static_cast<int64_t>(0);
    } else if (__v_0.index() == 1) {
      [[maybe_unused]] auto __pat_3 = &std::get<1>(__v_0);
      {
        int64_t a = std::get<0>(::modules::bapel_core::inherents::Ptr<
                                std::tuple<int64_t, int64_t>>::get(__pat_3));
        int64_t b = std::get<1>(::modules::bapel_core::inherents::Ptr<
                                std::tuple<int64_t, int64_t>>::get(__pat_3));
        return (a) + (b);
      };
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::tuple_destructure
namespace modules::tuple_destructure {
int64_t for_destructure(::modules::bapel_core::Ptr<
                        ::modules::bapel_collections::Map<int64_t, int64_t>>
                            m) {
  int64_t sum = static_cast<int64_t>(0);
  {
    ::modules::bapel_collections::MapIter<int64_t, int64_t> __it =
        ::modules::bapel_core::traits::Iterable<
            ::modules::bapel_collections::Map<int64_t, int64_t>,
            ::modules::bapel_collections::MapIter<int64_t, int64_t>>::
            iter(::modules::bapel_core::inherents::Ptr<
                 ::modules::bapel_collections::Map<int64_t, int64_t>>::
                     mk(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::Map<int64_t,
                                                           int64_t>>::get(m)));
    while (true) {
      ::modules::bapel_core::Optional<std::tuple<int64_t, int64_t>> __next =
          ::modules::bapel_core::traits::Iterator<
              ::modules::bapel_collections::MapIter<int64_t, int64_t>,
              std::tuple<int64_t, int64_t>>::
              next(::modules::bapel_core::inherents::Ptr<
                   ::modules::bapel_collections::MapIter<int64_t,
                                                         int64_t>>::mk(__it));
      {
        auto& __v_1 = __next;
        if (__v_1.index() == 0) {
          break;
          ;
        } else if (__v_1.index() == 1) {
          [[maybe_unused]] auto __pat_4 = std::get<1>(__v_1);
          {
            int64_t k = std::get<0>(__pat_4);
            int64_t v = std::get<1>(__pat_4);
            {
              sum = ((sum) + (k)) + (v);
              std::monostate();
            };
          };
        }
      };
    };
  };
  return sum;
}

}  // namespace modules::tuple_destructure
namespace modules::tuple_destructure::inherents {
::modules::tuple_destructure::Pair Pair::none() {
  return ::modules::tuple_destructure::Pair(std::in_place_index<0>,
                                            std::monostate());
}

::modules::tuple_destructure::Pair Pair::pair(int64_t v0, int64_t v1) {
  return ::modules::tuple_destructure::Pair(std::in_place_index<1>,
                                            std::make_tuple(v0, v1));
}

}  // namespace modules::tuple_destructure::inherents