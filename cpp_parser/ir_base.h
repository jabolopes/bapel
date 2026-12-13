#pragma once

#include "bapel/compiler/ir.h"
#include "bapel/core_variant.h"

#include <algorithm>
#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <tuple>
#include <utility>
#include <vector>

namespace ir {

inline const std::string NamespaceSeparator = "::";
inline const std::string ModuleIDSeparator = ".";

enum class Position {
  TypePosition,
  BindPosition
};

enum class PrinterMode {
  ModePublicHeader,
  ModePrivateHeader,
  ModeSource
};

using ::ImplCase;
using ::IrFileCase;

using ::Pos;
using ::Filename;
using ::ModuleID;

inline std::string pos_to_string(const Pos& p, bool with_comment = false) {
  if (with_comment) {
    return ::inherents::Pos::to_comment_string(const_cast<::Pos*>(&p));
  }
  return ::inherents::Pos::to_string(const_cast<::Pos*>(&p));
}

inline Pos new_line_pos(std::string filename, int64_t line) {
  return Pos{std::move(filename), line, line};
}

inline Pos new_range_pos(std::string filename, int64_t begin_line, int64_t end_line) {
  return Pos{std::move(filename), begin_line, end_line};
}

inline std::string filename_to_string(const Filename& f, bool with_pos = false) {
  return ::inherents::Filename::to_string(const_cast<::Filename*>(&f), with_pos);
}

inline Filename new_filename(std::string value, Pos pos = Pos{}) {
  return Filename{std::move(value), std::move(pos)};
}

inline std::string module_id_to_string(const ModuleID& m, bool with_pos = false) {
  return ::inherents::ModuleID::to_string(const_cast<::ModuleID*>(&m), with_pos);
}

inline std::string module_id_to_filename(const ModuleID& m) {
  return ::inherents::ModuleID::to_filename(const_cast<::ModuleID*>(&m));
}

inline ModuleID new_module_id(std::string name, Pos pos = Pos{}) {
  return ModuleID{std::move(name), std::move(pos)};
}

using ::IrKind;

inline bool is_type_kind(const IrKind& k) {
  return k.is(IrKind::Tag::type_kind);
}

inline bool is_arrow_kind(const IrKind& k) {
  return k.is(IrKind::Tag::arrow_kind);
}

inline std::string kind_to_string(const IrKind& k) {
  return ::inherents::IrKind::to_bpl_string(const_cast<::IrKind*>(&k));
}

inline IrKind new_type_kind() {
  return IrKind::mk_type_kind();
}

inline IrKind new_region_kind() {
  return IrKind::mk_region_kind();
}

inline IrKind new_arrow_kind(IrKind left, IrKind right) {
  return ::inherents::IrKind::new_arrow(bapel::global_ctx().region, std::move(left), std::move(right));
}

inline bool equals_kind(const IrKind& k1, const IrKind& k2) {
  return ::ir_kind_equals(const_cast<::IrKind*>(&k1), const_cast<::IrKind*>(&k2));
}

} // namespace ir

inline bool operator==(const ::IrKind& k1, const ::IrKind& k2) {
  return ir::equals_kind(k1, k2);
}

namespace ir {

inline bool operator!=(const IrKind& k1, const IrKind& k2) {
  return !(k1 == k2);
}

// Forward declarations
using ::IrType;
using TypeParam = ::TypeParam<::IrType>;
using ::IrTerm;
using ::IrDecl;
using ::IrFunction;
using ::IrTraitImpl;
using ::IrFile;
using ::IrModule;
using ::IrTypedModule;

using ::FloatLit;
using ::IrLiteral;

inline bool is_int_literal(const IrLiteral& lit) { return lit.is(IrLiteral::Tag::int_lit); }
inline bool is_float_literal(const IrLiteral& lit) { return lit.is(IrLiteral::Tag::float_lit); }
inline bool is_rune_literal(const IrLiteral& lit) { return lit.is(IrLiteral::Tag::rune_lit); }
inline bool is_str_literal(const IrLiteral& lit) { return lit.is(IrLiteral::Tag::str_lit); }

inline std::string literal_to_string(const IrLiteral& lit) {
  return ::inherents::IrLiteral::to_string(const_cast<::IrLiteral*>(&lit));
}

inline IrLiteral new_int_literal(Pos /*pos*/, int64_t val) {
  return IrLiteral::mk_int_lit(val);
}

inline IrLiteral new_float_literal(Pos /*pos*/, int64_t integer, int64_t decimal) {
  return IrLiteral::mk_float_lit(FloatLit{integer, decimal});
}

inline IrLiteral new_rune_literal(Pos /*pos*/, std::string val) {
  return IrLiteral::mk_rune_lit(std::move(val));
}

inline IrLiteral new_str_literal(Pos /*pos*/, std::string val) {
  return IrLiteral::mk_str_lit(std::move(val));
}

template <typename T, typename SepFunc, typename ElemFunc>
inline void Interleave(const std::vector<T>& elems, SepFunc&& sep_func, ElemFunc&& elem_func) {
  for (size_t i = 0; i < elems.size(); ++i) {
    if (i > 0) {
      sep_func();
    }
    elem_func(static_cast<int>(i), elems[i]);
  }
}

template <typename T, typename SepFunc, typename ElemFunc>
inline void Interleave(const bapel::Vec<T>& elems, SepFunc&& sep_func, ElemFunc&& elem_func) {
  for (int64_t i = 0; i < elems.size(); ++i) {
    if (i > 0) {
      sep_func();
    }
    elem_func(static_cast<int>(i), elems.at(i));
  }
}

inline bool is_operator(const std::string& id) {
  static const std::vector<std::string> ops = {
      "+", "-", "*", "/", "%", "==", "!=", "<", "<=", ">", ">=",
      "&&", "||", "!", "&", "|", "^", "~", "<<", ">>"
  };
  return std::find(ops.begin(), ops.end(), id) != ops.end();
}

} // namespace ir
