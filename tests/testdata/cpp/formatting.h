#pragma once

#include <array>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <optional>
#include <string>
#include <tuple>
#include <variant>
#include <vector>

#include "bapel/core.h"
#include "bapel/core_variant.h"
#include "bapel/region.h"

namespace modules::formatting {
struct Point {
  int64_t x;
  int64_t y;
};
}  // namespace modules::formatting
namespace modules::formatting {
int64_t test_formatting();
}
namespace modules::bapel_core::traits {
template <>
struct Formatter<::modules::formatting::Point> {
  template <typename W,
            typename = std::enable_if_t<
                (sizeof(::modules::bapel_core::traits::Writer<W>) > 0)>>
  static std::monostate format(
      ::modules::bapel_core::Ptr<::modules::formatting::Point> self,
      ::modules::bapel_core::Ptr<W> w, ::modules::bapel_core::String spec);
};
}  // namespace modules::bapel_core::traits
namespace modules::bapel_core::traits {
template <typename W, typename>
inline std::monostate Formatter<::modules::formatting::Point>::format(
    ::modules::bapel_core::Ptr<::modules::formatting::Point> self,
    ::modules::bapel_core::Ptr<W> w, ::modules::bapel_core::String spec) {
  if ((spec) == ("pos")) {
    ::modules::bapel_core::traits::Writer<W>::write_str(w, "Point(");
    std::monostate();
  } else {
    ::modules::bapel_core::traits::Writer<W>::write_str(w, "(");
    std::monostate();
  };
  ::modules::bapel_core::traits::Formatter<int64_t>::template format<W>(
      ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::formatting::Point>::get(self)
              .x),
      w, "");
  ::modules::bapel_core::traits::Writer<W>::write_str(w, ", ");
  ::modules::bapel_core::traits::Formatter<int64_t>::template format<W>(
      ::modules::bapel_core::inherents::Ptr<int64_t>::mk(
          ::modules::bapel_core::inherents::Ptr<
              ::modules::formatting::Point>::get(self)
              .y),
      w, "");
  ::modules::bapel_core::traits::Writer<W>::write_str(w, ")");
  return std::monostate();
}

}  // namespace modules::bapel_core::traits