#pragma once

#include "bapel/compiler/ir.h"
#include "bapel/core_variant.h"

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <tuple>
#include <utility>
#include <vector>

namespace ir {

using ::ImplCase;
using ::IrFileCase;
using ::Pos;
using ::Filename;
using ::ModuleID;
using ::IrKind;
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

inline std::string pos_to_string(const Pos& p, bool with_comment = false) {
  return with_comment
      ? ::inherents::Pos::to_comment_string(const_cast<::Pos*>(&p))
      : ::inherents::Pos::to_string(const_cast<::Pos*>(&p));
}

inline std::string filename_to_string(const Filename& f, bool with_pos = false) {
  return ::inherents::Filename::to_string(const_cast<::Filename*>(&f), with_pos);
}

inline std::string module_id_to_string(const ModuleID& m, bool with_pos = false) {
  return ::inherents::ModuleID::to_string(const_cast<::ModuleID*>(&m), with_pos);
}

inline IrKind new_arrow_kind(IrKind left, IrKind right) {
  return ::inherents::IrKind::new_arrow(bapel::global_ctx().region, std::move(left), std::move(right));
}

inline std::string literal_to_string(const IrLiteral& lit) {
  return ::inherents::IrLiteral::to_string(const_cast<::IrLiteral*>(&lit));
}

template <typename T, typename SepFunc, typename ElemFunc>
inline void Interleave(const std::vector<T>& elems, SepFunc&& sep_func, ElemFunc&& elem_func) {
  for (size_t i = 0; i < elems.size(); ++i) {
    if (i > 0) sep_func();
    elem_func(static_cast<int>(i), elems[i]);
  }
}

template <typename T, typename SepFunc, typename ElemFunc>
inline void Interleave(const bapel::Vec<T>& elems, SepFunc&& sep_func, ElemFunc&& elem_func) {
  for (int64_t i = 0; i < elems.size(); ++i) {
    if (i > 0) sep_func();
    elem_func(static_cast<int>(i), elems.at(i));
  }
}

}  // namespace ir

inline bool operator==(const ::IrKind& k1, const ::IrKind& k2) {
  return ::ir_kind_equals(const_cast<::IrKind*>(&k1), const_cast<::IrKind*>(&k2));
}

inline bool operator!=(const ::IrKind& k1, const ::IrKind& k2) {
  return !(k1 == k2);
}
