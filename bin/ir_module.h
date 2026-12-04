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
  return ::ir_clean_imports(std::move(imports));
}

inline std::vector<IrDecl> clean_decls(std::vector<IrDecl> decls) {
  return ::ir_clean_decls(std::move(decls));
}

inline std::vector<IrTraitImpl> clean_trait_impls(std::vector<IrTraitImpl> trait_impls) {
  return ::ir_clean_trait_impls(std::move(trait_impls));
}

} // namespace ir
