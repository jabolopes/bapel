#ifndef BAPEL_STRING_IMPL_H
#define BAPEL_STRING_IMPL_H

#include <charconv>
#include <cstdint>
#include <string_view>
#include <tuple>

namespace modules::bapel_string {
namespace internal {

inline std::tuple<bool, int64_t> parse_i64_raw(std::string_view s) {
  if (s.empty()) {
    return {false, 0};
  }
  int base = 10;
  if (s.size() > 2 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X')) {
    base = 16;
    s.remove_prefix(2);
  }
  int64_t val = 0;
  auto res = std::from_chars(s.data(), s.data() + s.size(), val, base);
  if (res.ec != std::errc() || res.ptr != s.data() + s.size()) {
    return {false, 0};
  }
  return {true, val};
}

}  // namespace internal
}  // namespace modules::bapel_string

#endif  // BAPEL_STRING_IMPL_H
