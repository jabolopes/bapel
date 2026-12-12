#pragma once

#include "cpp_parser/desugar_expr.h"
#include "bapel/compiler/comp.h"

namespace comp {

inline void substitute_self_in_function(ir::IrFunction& fn, const ir::IrType& self_type) {
  fn = ::comp_substitute_self_in_function(bapel::global_ctx().region, &fn, const_cast<ir::IrType*>(&self_type));
}

inline ir::IrDecl desugar_trait(const ast::Trait& trait) {
  ir::IrDecl decl = trait.decl();
  return ::comp_desugar_trait_decl(bapel::global_ctx().region, &decl);
}

inline ir::IrTraitImpl desugar_impl(const Impl& impl) {
  std::vector<ir::IrFunction> methods;
  methods.reserve(impl.methods.size());
  for (const auto& m : impl.methods) {
    ir::IrFunction fn = desugar_function(m);
    substitute_self_in_function(fn, impl.type_name);
    methods.push_back(std::move(fn));
  }
  if (impl.case_val == ImplCase::TraitImpl) {
    return ir::new_trait_impl(impl.type_params, impl.trait_type, impl.type_name, std::move(methods), impl.pos);
  }
  return ir::new_inherent_impl(impl.type_params, impl.type_name, std::move(methods), impl.pos);
}

struct DesugaredFile {
  ir::ModuleID module_id;
  std::vector<ir::IrImpl> impls;
  std::vector<std::string> flags;
  ir::IrFile file;
};

inline DesugaredFile desugar_source_file(const SourceFile& sf) {
  auto* r = bapel::global_ctx().region;
  DesugaredFile out;
  out.module_id = sf.header.module_id;
  out.file.case_val = sf.header.is(SourceFileCase::BaseSourceFile) ? ir::IrFileCase::mk_file_base() : ir::IrFileCase::mk_file_impl();
  out.file.filename = sf.header.filename;
  out.file.file_imports = bapel::Vec<ir::IrImport>(r);
  out.file.decls = bapel::Vec<ir::IrDecl>(r);
  out.file.trait_impls = bapel::Vec<ir::IrTraitImpl>(r);
  out.file.functions = bapel::Vec<ir::IrFunction>(r);

  for (const auto& id : sf.imports.ids) {
    out.file.file_imports.push(ir::new_import(id));
  }

  for (const auto& fn : sf.impls.filenames) {
    out.impls.push_back(ir::new_impl(fn));
  }

  for (const auto& f : sf.flags.filenames) {
    out.flags.push_back(f.value);
  }

  for (const auto& s : sf.body) {
    switch (s.case_val) {
      case SourceCase::DeclSource:
        if (s.decl_data) {
          out.file.decls.push(*s.decl_data);
        }
        break;
      case SourceCase::FunctionSource:
        if (s.function_data) {
          out.file.functions.push(desugar_function(*s.function_data));
        }
        break;
      case SourceCase::TraitSource:
        if (s.trait_data) {
          out.file.decls.push(desugar_trait(*s.trait_data));
        }
        break;
      case SourceCase::ImplSource:
        if (s.impl_data) {
          out.file.trait_impls.push(desugar_impl(*s.impl_data));
        }
        break;
    }
  }

  return out;
}

} // namespace comp
