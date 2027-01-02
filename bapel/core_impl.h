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

namespace internal {
template <typename To, typename From>
inline To cast_raw(From v) {
  return static_cast<To>(v);
}

template <typename T>
inline T bit_and_raw(T a, T b) {
  return static_cast<T>(a & b);
}

template <typename T>
inline T bit_or_raw(T a, T b) {
  return static_cast<T>(a | b);
}

template <typename T>
inline T bit_xor_raw(T a, T b) {
  return static_cast<T>(a ^ b);
}

template <typename T>
inline T bit_not_raw(T a) {
  return static_cast<T>(~a);
}

template <typename T>
inline T shl_raw(T a, int64_t n) {
  return static_cast<T>(a << n);
}

template <typename A, typename B>
inline bool eq_raw(const A& a, const B& b) {
  return a == b;
}

template <typename A, typename B>
inline bool lt_raw(const A& a, const B& b) {
  return a < b;
}

template <typename A, typename B>
inline bool gt_raw(const A& a, const B& b) {
  return a > b;
}

template <typename T>
inline T add_raw(T a, T b) {
  return static_cast<T>(a + b);
}

template <typename T>
inline T sub_raw(T a, T b) {
  return static_cast<T>(a - b);
}

template <typename T>
inline T mul_raw(T a, T b) {
  return static_cast<T>(a * b);
}

template <typename T>
inline T div_raw(T a, T b) {
  return static_cast<T>(a / b);
}

template <typename T>
inline T rem_raw(T a, T b) {
  return static_cast<T>(a % b);
}

template <typename T>
inline T shr_raw(T a, int64_t n) {
  return static_cast<T>(a >> n);
}
}  // namespace internal

template <typename T1, typename T2>
std::ostream& operator<<(std::ostream& os, std::tuple<T1, T2> const& v) {
  return os << "("
            << std::get<0>(v)
            << ", "
            << std::get<1>(v)
            << ")"
            << std::endl;
}

}  // namespace modules::bapel_core

