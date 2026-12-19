#pragma once

#include <cassert>
#include <charconv>
#include <cstdint>
#include <iostream>
#include <span>
#include <string_view>
#include <tuple>
#include <variant>

namespace bapel {

template <typename T>
using Slice = std::span<const T>;

struct RegionString {
  std::string_view sv;

  RegionString() = default;
  constexpr RegionString(std::string_view s) : sv(s) {}
  constexpr RegionString(const char* s) : sv(s) {}
  constexpr operator std::string_view() const { return sv; }

  constexpr int64_t size() const { return static_cast<int64_t>(sv.size()); }
  constexpr bool empty() const { return sv.empty(); }
  constexpr std::string_view view() const { return sv; }

  Slice<uint8_t> as_bytes() const;

  constexpr bool operator==(const RegionString& other) const { return sv == other.sv; }
  constexpr bool operator!=(const RegionString& other) const { return sv != other.sv; }
  constexpr bool operator<(const RegionString& other) const { return sv < other.sv; }
  constexpr bool operator>(const RegionString& other) const { return sv > other.sv; }
  constexpr bool operator<=(const RegionString& other) const { return sv <= other.sv; }
  constexpr bool operator>=(const RegionString& other) const { return sv >= other.sv; }
};

inline std::ostream& operator<<(std::ostream& os, const RegionString& s) {
  return os << s.sv;
}

}  // namespace bapel

namespace modules::bapel_core {

using String = bapel::RegionString;

template <typename T>
[[noreturn]] inline T abort() {
  std::abort();
}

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

inline int32_t i8_to_i32(char c) { return c; }

inline int32_t i16_to_i32(int16_t c) { return c; }

inline int64_t i8_to_i64(char c) { return c; }

inline int64_t i16_to_i64(int16_t c) { return c; }

inline int64_t i32_to_i64(int32_t c) { return c; }

inline int32_t i64_to_i32(int64_t c) { return c; }

template <typename T1, typename T2>
std::ostream& operator<<(std::ostream& os, std::tuple<T1, T2> const& v) {
  return os << "("
            << std::get<0>(v)
            << ", "
            << std::get<1>(v)
            << ")"
            << std::endl;
}

template <typename T>
std::monostate print(const T& value) {
  std::cout << value << std::endl;
  return std::monostate();
}

template <typename T>
std::monostate eprint(const T& value) {
  std::cerr << value << std::endl;
  return std::monostate();
}

struct Stdout {};
struct Stderr {};

namespace inherents {
struct Stdout {
  Stdout() = delete;
  static inline ::modules::bapel_core::Stdout mk() { return {}; }
  static inline std::monostate write_raw(::modules::bapel_core::Stdout*, String s) {
    std::cout.write(s.sv.data(), static_cast<std::streamsize>(s.sv.size()));
    return std::monostate();
  }
  static inline std::monostate write_char_raw(::modules::bapel_core::Stdout*, char c) {
    std::cout.put(c);
    return std::monostate();
  }
};

struct Stderr {
  Stderr() = delete;
  static inline ::modules::bapel_core::Stderr mk() { return {}; }
  static inline std::monostate write_raw(::modules::bapel_core::Stderr*, String s) {
    std::cerr.write(s.sv.data(), static_cast<std::streamsize>(s.sv.size()));
    return std::monostate();
  }
  static inline std::monostate write_char_raw(::modules::bapel_core::Stderr*, char c) {
    std::cerr.put(c);
    return std::monostate();
  }
};
}  // namespace inherents

namespace traits {
template <typename Self>
struct Writer;
}  // namespace traits

template <typename W>
inline std::monostate format_i64_to(W* w, int64_t val, String spec) {
  char buf[80];
  int base = 10;
  bool upper = false;
  if (spec.sv == "x") {
    base = 16;
  } else if (spec.sv == "X") {
    base = 16;
    upper = true;
  } else if (spec.sv == "b") {
    base = 2;
  } else if (spec.sv == "o") {
    base = 8;
  }
  auto res = std::to_chars(buf, buf + sizeof(buf), val, base);
  if (res.ec == std::errc()) {
    if (upper) {
      for (char* p = buf; p < res.ptr; ++p) {
        if (*p >= 'a' && *p <= 'f') *p = static_cast<char>(*p - 'a' + 'A');
      }
    }
    traits::Writer<W>::write_str(w, String(std::string_view(buf, res.ptr - buf)));
  }
  return std::monostate();
}

template <typename W>
inline std::monostate format_f32_to(W* w, float val, String /*spec*/) {
  char buf[64];
  auto res = std::to_chars(buf, buf + sizeof(buf), val);
  if (res.ec == std::errc()) {
    traits::Writer<W>::write_str(w, String(std::string_view(buf, res.ptr - buf)));
  }
  return std::monostate();
}

template <typename W>
inline std::monostate format_f64_to(W* w, double val, String /*spec*/) {
  char buf[64];
  auto res = std::to_chars(buf, buf + sizeof(buf), val);
  if (res.ec == std::errc()) {
    traits::Writer<W>::write_str(w, String(std::string_view(buf, res.ptr - buf)));
  }
  return std::monostate();
}

}  // namespace modules::bapel_core

