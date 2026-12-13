#pragma once

#include <charconv>
#include <cstdint>
#include <string>
#include <string_view>
#include <variant>
#include "bapel/stl_optional.h"


namespace stl {
using string = std::string;
}

// @bpl: pub to_string: forall ['a] 'a -> stl::string
template <typename T>
inline stl::string to_string(T value) { return std::to_string(value); }

// @bpl: pub getline: forall ['s] (Ptr 's, Ptr stl::string) -> bool
template <typename Stream>
inline bool getline(Stream* is, stl::string* s) {
  return static_cast<bool>(std::getline(*is, *s));
}

// @bpl: pub parse_i64: forall ['r: Region] String 'r -> Optional i64
inline Optional<int64_t> parse_i64(std::string_view s) {
  if (s.empty()) {
    return std::nullopt;
  }
  int base = 10;
  if (s.size() > 2 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X')) {
    base = 16;
    s.remove_prefix(2);
  }
  int64_t val = 0;
  auto res = std::from_chars(s.data(), s.data() + s.size(), val, base);
  if (res.ec != std::errc() || res.ptr != s.data() + s.size()) {
    return std::nullopt;
  }
  return std::make_optional(val);
}

// @bpl: pub StringImpl::empty: &stl::string -> bool
// @bpl: pub StringImpl::front: &stl::string -> i8
// @bpl: pub StringImpl::at: (&stl::string, i64) -> i8
// @bpl: pub StringImpl::size: &stl::string -> i64
// @bpl: pub StringImpl::view: &stl::string -> String Global
// @bpl: pub StringImpl::from_view: forall ['r: Region] String 'r -> stl::string
// @bpl: pub StringImpl::from_char: i8 -> stl::string
// @bpl: pub StringImpl::concat: (&stl::string, &stl::string) -> stl::string
// @bpl: pub StringImpl::append: forall ['r: Region] (&stl::string, String 'r) -> ()
// @bpl: pub StringImpl::push_back: (&stl::string, i8) -> ()
// @bpl: pub StringImpl::reserve: (&stl::string, i64) -> ()
// @bpl: pub StringImpl::substr: (&stl::string, i64, i64) -> stl::string
// @bpl: pub StringImpl::find: (&stl::string, &stl::string, i64) -> i64
// @bpl: pub StringImpl::replace: (&stl::string, i64, i64, &stl::string) -> stl::string
// @bpl: pub StringImpl::starts_with: (&stl::string, &stl::string) -> bool
// @bpl: pub StringImpl::ends_with: (&stl::string, &stl::string) -> bool
// @bpl: pub StringImpl::rfind: (&stl::string, &stl::string) -> i64
struct StringImpl {
  StringImpl() = delete;

  static inline stl::string from_view(std::string_view v) { return stl::string(v); }
  static inline stl::string from_char(char c) { return stl::string(1, c); }

  static inline bool empty(const stl::string* s) { return s->empty(); }
  static inline char front(const stl::string* s) { return s->front(); }
  static inline char at(const stl::string* s, int64_t i) { return s->at(i); }
  static inline int64_t size(const stl::string* s) { return s->size(); }
  static inline std::string_view view(const stl::string* s) { return *s; }
  static inline stl::string concat(const stl::string* a, const stl::string* b) { return *a + *b; }

  static inline std::monostate append(stl::string* s, std::string_view other) {
    s->append(other);
    return std::monostate();
  }

  static inline std::monostate push_back(stl::string* s, char c) {
    s->push_back(c);
    return std::monostate();
  }

  static inline std::monostate reserve(stl::string* s, int64_t cap) {
    if (cap > 0) {
      s->reserve(static_cast<size_t>(cap));
    }
    return std::monostate();
  }

  static inline stl::string substr(const stl::string* s, int64_t pos, int64_t len) {
    if (pos < 0 || pos > static_cast<int64_t>(s->size()) || len < 0) {
      return stl::string();
    }
    return s->substr(static_cast<size_t>(pos), static_cast<size_t>(len));
  }

  static inline int64_t find(const stl::string* s, const stl::string* target, int64_t pos) {
    if (pos < 0 || pos > static_cast<int64_t>(s->size())) {
        return -1;
    }
    size_t res = s->find(*target, pos);
    if (res == std::string::npos) {
        return -1;
    }
    return static_cast<int64_t>(res);
  }

  // TODO: rfind should return an Optional i64 instead.
  static inline int64_t rfind(const stl::string* s, const stl::string* target) {
    size_t res = s->rfind(*target);
    if (res == std::string::npos) {
        return -1;
    }
    return static_cast<int64_t>(res);
  }

  static inline stl::string replace(const stl::string* s, int64_t pos, int64_t count, const stl::string* to) {
    stl::string res = *s;
    // TODO: This is only needed because C++ uses size_t (which is
    // unsigned) whereas Bapel is using int64_t.
    if (pos < 0 || pos > static_cast<int64_t>(res.size()) || count < 0) {
        return res;
    }
    res.replace(pos, count, *to);
    return res;
  }

  static inline bool starts_with(const stl::string* s, const stl::string* prefix) {
    if (s->size() < prefix->size()) return false;
    return std::string_view(*s).substr(0, prefix->size()) == std::string_view(*prefix);
  }

  static inline bool ends_with(const stl::string* s, const stl::string* suffix) {
    if (s->size() < suffix->size()) return false;
    return std::string_view(*s).substr(s->size() - suffix->size(), suffix->size()) == std::string_view(*suffix);
  }
};
