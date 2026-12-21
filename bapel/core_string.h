#pragma once

#include "bapel/region_runtime.h"

namespace modules::bapel_core {

namespace inherents {
struct String {
  String() = delete;

  static inline ::modules::bapel_core::String clone_into(::modules::bapel_core::String s, bapel::Region* dst) {
    return dst->copy_string(s.sv);
  }
  static inline int64_t size(::modules::bapel_core::String s) { return s.size(); }
  static inline bool empty(::modules::bapel_core::String s) { return s.empty(); }
  static inline bool eq(::modules::bapel_core::String a, ::modules::bapel_core::String b) { return a.sv == b.sv; }
  static inline char at(::modules::bapel_core::String s, int64_t idx) {
    return s.sv[static_cast<size_t>(idx)];
  }
  static inline ::modules::bapel_core::String substr(::modules::bapel_core::String s, int64_t pos, int64_t len) {
    if (pos < 0 || static_cast<size_t>(pos) > s.sv.size()) {
      return ::modules::bapel_core::String{};
    }
    if (len < 0) {
      return ::modules::bapel_core::String{s.sv.substr(static_cast<size_t>(pos))};
    }
    return ::modules::bapel_core::String{s.sv.substr(static_cast<size_t>(pos), static_cast<size_t>(len))};
  }
  static inline int64_t find(::modules::bapel_core::String s, std::string_view needle, int64_t pos) {
    if (pos < 0 || static_cast<size_t>(pos) > s.sv.size()) {
      return -1;
    }
    size_t idx = s.sv.find(needle, static_cast<size_t>(pos));
    return idx == std::string_view::npos ? -1 : static_cast<int64_t>(idx);
  }
  static inline bool starts_with(::modules::bapel_core::String s, std::string_view prefix) {
    return s.sv.size() >= prefix.size() && s.sv.substr(0, prefix.size()) == prefix;
  }
  static inline bool ends_with(::modules::bapel_core::String s, std::string_view suffix) {
    return s.sv.size() >= suffix.size() &&
           s.sv.substr(s.sv.size() - suffix.size()) == suffix;
  }
};
}  // namespace inherents

using StringBuilder = bapel::StringBuilder;

namespace inherents {
struct StringBuilder {
  StringBuilder() = delete;

  static inline ::modules::bapel_core::StringBuilder mk(bapel::Region* r) {
    return ::modules::bapel_core::StringBuilder(r);
  }
  static inline bool append(::modules::bapel_core::StringBuilder* sb, std::string_view sv) {
    return sb->append(sv);
  }
  static inline bool append_char(::modules::bapel_core::StringBuilder* sb, int8_t c) {
    char ch = static_cast<char>(c);
    return sb->append(std::string_view(&ch, 1));
  }
  static inline bool append_i64(::modules::bapel_core::StringBuilder* sb, int64_t n) {
    std::string s = std::to_string(n);
    return sb->append(s);
  }
  static inline int64_t size(::modules::bapel_core::StringBuilder* sb) { return sb->size(); }
  static inline ::modules::bapel_core::String freeze(::modules::bapel_core::StringBuilder* sb) {
    return sb->freeze();
  }
};
}  // namespace inherents

}  // namespace modules::bapel_core

