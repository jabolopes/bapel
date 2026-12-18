#pragma once

#include "bapel/region_runtime.h"

namespace modules::bapel_core {

// @bpl: pub String::from_view: forall ['r: Region, 's: Region] (RegionHandle 'r, String 's) -> String 'r
// @bpl: pub String::size: forall ['r: Region] String 'r -> i64
// @bpl: pub String::empty: forall ['r: Region] String 'r -> bool
// @bpl: pub String::at: forall ['r: Region] (String 'r, i64) -> i8
// @bpl: pub String::substr: forall ['r: Region] (String 'r, i64, i64) -> String 'r
// @bpl: pub String::find: forall ['r: Region, 's: Region] (String 'r, String 's, i64) -> i64
// @bpl: pub String::starts_with: forall ['r: Region, 's: Region] (String 'r, String 's) -> bool
// @bpl: pub String::ends_with: forall ['r: Region, 's: Region] (String 'r, String 's) -> bool
// @bpl: pub String::eq: forall ['r: Region, 's: Region] (String 'r, String 's) -> bool
namespace inherents {
struct String {
  String() = delete;

  static inline ::modules::bapel_core::String from_view(bapel::Region* r, std::string_view sv) {
    return r->copy_string(sv);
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

// @bpl: pub type StringBuilder ['r: Region]
using StringBuilder = bapel::StringBuilder;

// @bpl: pub StringBuilder::mk: forall ['r: Region] RegionHandle 'r -> StringBuilder 'r
// @bpl: pub StringBuilder::append: forall ['r: Region, 's: Region] (Ptr (StringBuilder 'r), String 's) -> bool
// @bpl: pub StringBuilder::append_char: forall ['r: Region] (Ptr (StringBuilder 'r), i8) -> bool
// @bpl: pub StringBuilder::append_i64: forall ['r: Region] (Ptr (StringBuilder 'r), i64) -> bool
// @bpl: pub StringBuilder::size: forall ['r: Region] Ptr (StringBuilder 'r) -> i64
// @bpl: pub StringBuilder::freeze: forall ['r: Region] Ptr (StringBuilder 'r) -> String 'r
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

// Temporary 1-cycle bootstrap bridge for print_ffi_decls (removed at end of Phase 0).
using ::modules::bapel_core::StringBuilder;
namespace inherents {
using ::modules::bapel_core::inherents::String;
using ::modules::bapel_core::inherents::StringBuilder;
}
