#pragma once

#include "ir_decl.h"

namespace ir {

using ::IrImport;
using ::IrImpl;
using ::IrResolvedImport;
using ::IrFile;
using ::IrModule;

inline IrImport new_import(ModuleID id) {
  return ::inherents::IrImport::new_import(std::move(id));
}

inline IrImpl new_impl(Filename filename) {
  return ::inherents::IrImpl::new_impl(std::move(filename));
}

inline std::string file_case_string(const IrFile& f) {
  return ::inherents::IrFile::case_string(const_cast<IrFile*>(&f));
}

inline std::string file_to_bpl_string(const IrFile& f, bool with_pos = true) {
  return ::inherents::IrFile::to_bpl_string(const_cast<IrFile*>(&f), with_pos);
}

inline std::string module_to_bpl_string(const IrModule& m, bool with_pos = true) {
  return ::inherents::IrModule::to_bpl_string(const_cast<IrModule*>(&m), with_pos);
}

inline std::vector<IrImport> clean_imports(std::vector<IrImport> imports) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<IrImport> v(r);
  for (auto& x : imports) v.push(std::move(x));
  auto res = ::ir_clean_imports(r, v);
  std::vector<IrImport> out;
  out.reserve(static_cast<size_t>(res.size()));
  for (int64_t i = 0; i < res.size(); ++i) out.push_back(res.at(i));
  return out;
}

inline std::vector<IrDecl> clean_decls(std::vector<IrDecl> decls) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<IrDecl> v(r);
  for (auto& x : decls) v.push(std::move(x));
  auto res = ::ir_clean_decls(r, v);
  std::vector<IrDecl> out;
  out.reserve(static_cast<size_t>(res.size()));
  for (int64_t i = 0; i < res.size(); ++i) out.push_back(res.at(i));
  return out;
}

inline std::vector<IrTraitImpl> clean_trait_impls(std::vector<IrTraitImpl> trait_impls) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<IrTraitImpl> v(r);
  for (auto& x : trait_impls) v.push(std::move(x));
  auto res = ::ir_clean_trait_impls(r, v);
  std::vector<IrTraitImpl> out;
  out.reserve(static_cast<size_t>(res.size()));
  for (int64_t i = 0; i < res.size(); ++i) out.push_back(res.at(i));
  return out;
}

} // namespace ir
