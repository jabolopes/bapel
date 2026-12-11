#pragma once

#include "ir_function.h"

namespace ir {

using ::IrSignature;
using ::IrDeclData;
using ::IrDecl;
using ::IrTraitImpl;

inline std::string signature_to_string(const IrSignature& sig) {
  return ::inherents::IrSignature::to_bpl_string(const_cast<IrSignature*>(&sig));
}

inline std::string decl_id(const IrDecl& d) {
  return ::inherents::IrDecl::id(const_cast<IrDecl*>(&d));
}

inline IrDecl new_term_decl(std::string id, IrType type, bool export_flag = false) {
  return ::inherents::IrDecl::new_term(bapel::global_ctx().region->copy_string(id), std::move(type), export_flag, Pos{});
}

inline IrDecl new_alias_decl(std::string id, IrKind kind, IrType type, bool export_flag = false) {
  return ::inherents::IrDecl::new_alias(bapel::global_ctx().region->copy_string(id), std::move(kind), std::move(type), export_flag);
}

inline IrDecl new_name_decl(std::string id, IrKind kind, bool export_flag = false) {
  return ::inherents::IrDecl::new_name(bapel::global_ctx().region->copy_string(id), std::move(kind), export_flag);
}

inline IrDecl new_trait_decl(std::string id, std::vector<TypeParam> type_params, std::vector<IrSignature> methods, bool export_flag = false) {
  bapel::Vec<TypeParam> tpv(bapel::global_ctx().region);
  for (auto& tp : type_params) tpv.push(std::move(tp));
  bapel::Vec<IrSignature> mv(bapel::global_ctx().region);
  for (auto& m : methods) mv.push(std::move(m));
  return ::inherents::IrDecl::new_trait(bapel::global_ctx().region->copy_string(id), tpv, mv, export_flag, Pos{});
}

inline IrTraitImpl new_trait_impl(std::vector<TypeParam> type_params, IrType trait_type, IrType type_name, std::vector<IrFunction> methods = {}, Pos pos = {}) {
  bapel::Vec<TypeParam> tpv(bapel::global_ctx().region);
  for (auto& tp : type_params) tpv.push(std::move(tp));
  bapel::Vec<IrFunction> mv(bapel::global_ctx().region);
  for (auto& m : methods) mv.push(std::move(m));
  return ::inherents::IrTraitImpl::new_trait_impl(
      tpv, std::move(trait_type), std::move(type_name), mv, std::move(pos));
}

inline IrTraitImpl new_inherent_impl(std::vector<TypeParam> type_params, IrType type_name, std::vector<IrFunction> methods = {}, Pos pos = {}) {
  bapel::Vec<TypeParam> tpv(bapel::global_ctx().region);
  for (auto& tp : type_params) tpv.push(std::move(tp));
  bapel::Vec<IrFunction> mv(bapel::global_ctx().region);
  for (auto& m : methods) mv.push(std::move(m));
  return ::inherents::IrTraitImpl::new_inherent_impl(
      tpv, std::move(type_name), mv, std::move(pos));
}

inline std::string decl_to_string(const IrDecl& d, bool with_pos = false) {
  return ::inherents::IrDecl::to_bpl_string(const_cast<IrDecl*>(&d), with_pos);
}

inline IrDecl trait_impl_decl(const IrTraitImpl& ti) {
  return ::inherents::IrTraitImpl::to_decl(const_cast<IrTraitImpl*>(&ti), bapel::global_ctx().region);
}

inline std::string trait_impl_to_string(const IrTraitImpl& ti, bool with_pos = false) {
  return ::inherents::IrTraitImpl::to_bpl_string(const_cast<IrTraitImpl*>(&ti), with_pos);
}

inline IrDecl function_decl(const IrFunction& f) {
  return ::inherents::IrFunction::to_decl(const_cast<IrFunction*>(&f), bapel::global_ctx().region);
}

} // namespace ir
