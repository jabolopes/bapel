
#include "struct_destructure.h"

#include "bapel/collections.h"
#include "bapel/core.h"
#include "bapel/region.h"

namespace modules::struct_destructure {
int64_t let_struct() {
  ::modules::struct_destructure::Point p = {.x = static_cast<int64_t>(10),
                                            .y = static_cast<int64_t>(20)};
  int64_t x = p.x;
  int64_t y1 = p.y;
  int64_t a = p.x;
  ::modules::bapel_core::Ptr<int64_t> y =
      ::modules::bapel_core::inherents::Ptr<int64_t>::mk(p.y);
  ::modules::bapel_core::inherents::Ptr<int64_t>::get(y) =
      ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::inherents::Ptr<int64_t>::get(y),
          static_cast<int64_t>(1));
  ::modules::struct_destructure::Outer o = {.label = static_cast<int64_t>(5),
                                            .inner = p};
  int64_t label = o.label;
  int64_t ix = o.inner.x;
  return ::modules::bapel_core::traits::Numeric<int64_t>::add(
      ::modules::bapel_core::traits::Numeric<int64_t>::add(
          ::modules::bapel_core::traits::Numeric<int64_t>::add(
              ::modules::bapel_core::traits::Numeric<int64_t>::add(
                  ::modules::bapel_core::traits::Numeric<int64_t>::add(x, y1),
                  a),
              ::modules::bapel_core::inherents::Ptr<int64_t>::get(y)),
          label),
      ix);
}

}  // namespace modules::struct_destructure
namespace modules::struct_destructure {
int64_t match_struct(::modules::struct_destructure::Expr e) {
  {
    auto& __bpl_v0 = e;
    if (__bpl_v0.index() == 0) {
      [[maybe_unused]] auto n = std::get<0>(__bpl_v0);
      return n;
    } else if (__bpl_v0.index() == 1) {
      [[maybe_unused]] auto __bpl_pat0 = &std::get<1>(__bpl_v0);
      {
        int64_t lhs =
            ::modules::bapel_core::inherents::Ptr<
                ::modules::struct_destructure::Expr_add>::get(__bpl_pat0)
                .lhs;
        int64_t rhs =
            ::modules::bapel_core::inherents::Ptr<
                ::modules::struct_destructure::Expr_add>::get(__bpl_pat0)
                .rhs;
        return ::modules::bapel_core::traits::Numeric<int64_t>::add(lhs, rhs);
      };
    } else {
      __builtin_unreachable();
    }
  };
}

}  // namespace modules::struct_destructure
namespace modules::struct_destructure {
int64_t for_struct(
    ::modules::bapel_core::Ptr<
        ::modules::bapel_collections::Vec<::modules::struct_destructure::Point>>
        pts) {
  int64_t sum = static_cast<int64_t>(0);
  {
    ::modules::bapel_collections::VecIter<::modules::struct_destructure::Point>
        __bpl_it1 = ::modules::bapel_core::traits::Iterable<
            ::modules::bapel_collections::Vec<
                ::modules::struct_destructure::Point>,
            ::modules::bapel_collections::VecIter<
                ::modules::struct_destructure::Point>>::
            iter(::modules::bapel_core::inherents::Ptr<
                 ::modules::bapel_collections::Vec<
                     ::modules::struct_destructure::Point>>::
                     mk(::modules::bapel_core::inherents::Ptr<
                         ::modules::bapel_collections::Vec<
                             ::modules::struct_destructure::Point>>::get(pts)));
    while (true) {
      ::modules::bapel_core::Optional<::modules::struct_destructure::Point>
          __bpl_next2 = ::modules::bapel_core::traits::Iterator<
              ::modules::bapel_collections::VecIter<
                  ::modules::struct_destructure::Point>,
              ::modules::struct_destructure::Point>::
              next(::modules::bapel_core::inherents::Ptr<
                   ::modules::bapel_collections::VecIter<
                       ::modules::struct_destructure::Point>>::mk(__bpl_it1));
      {
        auto& __bpl_v1 = __bpl_next2;
        if (__bpl_v1.index() == 0) {
          break;
          ;
        } else if (__bpl_v1.index() == 1) {
          [[maybe_unused]] auto __bpl_pat0 = std::get<1>(__bpl_v1);
          {
            int64_t x = __bpl_pat0.x;
            int64_t y = __bpl_pat0.y;
            {
              sum = ::modules::bapel_core::traits::Numeric<int64_t>::add(
                  ::modules::bapel_core::traits::Numeric<int64_t>::add(sum, x),
                  y);
              std::monostate();
            };
          };
        }
      };
    };
  };
  return sum;
}

}  // namespace modules::struct_destructure
namespace modules::struct_destructure::inherents {
::modules::struct_destructure::Expr Expr::lit(int64_t val) {
  return ::modules::struct_destructure::Expr(std::in_place_index<0>, val);
}

::modules::struct_destructure::Expr Expr::add(
    ::modules::struct_destructure::Expr_add val) {
  return ::modules::struct_destructure::Expr(std::in_place_index<1>, val);
}

}  // namespace modules::struct_destructure::inherents