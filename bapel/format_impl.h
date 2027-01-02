#pragma once

#include "bapel/core.h"

#include <charconv>
#include <cstdint>
#include <iostream>
#include <string_view>

namespace modules::bapel_format {

using String = ::modules::bapel_core::String;
using StringBuilder = ::modules::bapel_core::StringBuilder;

struct Stdout {};
struct Stderr {};

namespace inherents {
using StringBuilder = ::modules::bapel_core::inherents::StringBuilder;
struct Stdout {
  Stdout() = delete;
  static inline ::modules::bapel_format::Stdout mk() { return {}; }
  static inline std::monostate write_raw(::modules::bapel_format::Stdout*, String s) {
    std::cout.write(s.sv.data(), static_cast<std::streamsize>(s.sv.size()));
    return std::monostate();
  }
  static inline std::monostate write_char_raw(::modules::bapel_format::Stdout*, char c) {
    std::cout.put(c);
    return std::monostate();
  }
};

struct Stderr {
  Stderr() = delete;
  static inline ::modules::bapel_format::Stderr mk() { return {}; }
  static inline std::monostate write_raw(::modules::bapel_format::Stderr*, String s) {
    std::cerr.write(s.sv.data(), static_cast<std::streamsize>(s.sv.size()));
    return std::monostate();
  }
  static inline std::monostate write_char_raw(::modules::bapel_format::Stderr*, char c) {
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

template <typename T>
inline std::monostate print(const T& value) {
  std::cout << value << std::endl;
  return std::monostate();
}

template <typename T>
inline std::monostate eprint(const T& value) {
  std::cerr << value << std::endl;
  return std::monostate();
}

}  // namespace modules::bapel_format
