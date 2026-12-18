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

// @bpl: pub type String ['r: Region] = struct { data: 'r.Ptr i8, len: i64 }
using String = bapel::RegionString;

// @bpl: pub abort: forall ['a] () -> 'a
template <typename T>
[[noreturn]] inline T abort() {
  std::abort();
}

// @bpl: pub parse_i64_raw: forall ['r: Region] String 'r -> (bool, i64)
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

// @bpl: pub i8_to_i32: i8 -> i32
inline int32_t i8_to_i32(char c) { return c; }

// @bpl: pub i16_to_i32: i16 -> i32
inline int32_t i16_to_i32(int16_t c) { return c; }

// @bpl: pub i8_to_i64: i8 -> i64
inline int64_t i8_to_i64(char c) { return c; }

// @bpl: pub i16_to_i64: i16 -> i64
inline int64_t i16_to_i64(int16_t c) { return c; }

// @bpl: pub i32_to_i64: i32 -> i64
inline int64_t i32_to_i64(int32_t c) { return c; }

// @bpl: pub i64_to_i32: i64 -> i32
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

// @bpl: pub print: forall ['a] 'a -> ()
template <typename T>
std::monostate print(const T& value) {
  std::cout << value << std::endl;
  return std::monostate();
}

// @bpl: pub eprint: forall ['a] 'a -> ()
template <typename T>
std::monostate eprint(const T& value) {
  std::cerr << value << std::endl;
  return std::monostate();
}

}  // namespace modules::bapel_core

// Temporary 1-cycle bootstrap bridge for print_ffi_decls (removed at end of Phase 0).
using ::modules::bapel_core::String;
using ::modules::bapel_core::abort;
using ::modules::bapel_core::parse_i64_raw;
using ::modules::bapel_core::i8_to_i32;
using ::modules::bapel_core::i16_to_i32;
using ::modules::bapel_core::i8_to_i64;
using ::modules::bapel_core::i16_to_i64;
using ::modules::bapel_core::i32_to_i64;
using ::modules::bapel_core::i64_to_i32;
using ::modules::bapel_core::print;
using ::modules::bapel_core::eprint;
