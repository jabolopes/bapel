#pragma once

#include "bapel/compiler/ir.h"
#include "bapel/core.h"
#include "bapel/region.h"
#include "cpp_parser/desugar_expr.h"
#include "cpp_parser/parser.h"

#include <string>
#include <string_view>

namespace parser_ffi {

// @bpl: pub parser_ffi::parse_file: forall ['m: Region] (RegionHandle 'm, StringView) -> Result (ParsedFile 'm) (String 'm)
inline ::Result<::ParsedFile, bapel::RegionString> parse_file(
    bapel::Region* reg, std::string_view filepath) {
  auto res = parser::parse_source_file_from_file(std::string(filepath));
  if (!res.ok) {
    std::string msg = res.error().empty()
                          ? ("failed to parse source file: " + std::string(filepath))
                          : res.error();
    return ::inherents::Result<::ParsedFile, bapel::RegionString>::err(
        reg->copy_string(msg));
  }

  const ast::SourceFile& sf = res.value;
  ::ParsedFile pf{
      .module_id = sf.header.module_id,
      .file_imports = bapel::Vec<::ModuleID>(reg),
      .file_impls = bapel::Vec<::Filename>(reg),
      .file_flags = bapel::Vec<::Filename>(reg),
      .decls = bapel::Vec<::IrDecl>(reg),
      .trait_impls = bapel::Vec<::IrTraitImpl>(reg),
      .functions = bapel::Vec<::IrFunction>(reg),
  };

  for (const auto& imp : sf.imports.ids) pf.file_imports.push(imp);
  for (const auto& impl : sf.impls.filenames) pf.file_impls.push(impl);
  for (const auto& flag : sf.flags.filenames) pf.file_flags.push(flag);

  for (const auto& s : sf.body) {
    switch (s.case_val) {
      case ast::SourceCase::DeclSource:
        if (s.decl_data) pf.decls.push(*s.decl_data);
        break;
      case ast::SourceCase::FunctionSource:
        if (s.function_data) pf.functions.push(comp::desugar_function(*s.function_data));
        break;
      case ast::SourceCase::TraitSource:
        if (s.trait_data) pf.decls.push(s.trait_data->decl());
        break;
      case ast::SourceCase::ImplSource:
        if (s.impl_data) {
          const auto& impl = *s.impl_data;
          bapel::Vec<ir::TypeParam> tpv(reg);
          for (const auto& tp : impl.type_params) tpv.push(tp);
          bapel::Vec<::IrFunction> mv(reg);
          for (const auto& m : impl.methods) mv.push(comp::desugar_function(m));
          if (impl.case_val == ast::ImplCase::TraitImpl) {
            pf.trait_impls.push(::inherents::IrTraitImpl::new_trait_impl(tpv, impl.trait_type, impl.type_name, mv, impl.pos));
          } else {
            pf.trait_impls.push(::inherents::IrTraitImpl::new_inherent_impl(tpv, impl.type_name, mv, impl.pos));
          }
        }
        break;
    }
  }

  return ::inherents::Result<::ParsedFile, bapel::RegionString>::ok(
      std::move(pf));
}

// @bpl: pub parser_ffi::parse_decl: forall ['m: Region] (RegionHandle 'm, StringView, StringView) -> Result (IrDecl 'm) (String 'm)
inline ::Result<::IrDecl, bapel::RegionString> parse_decl(
    bapel::Region* reg, std::string_view decl_text, std::string_view filename) {
  auto res = parser::parse_decl(std::string(decl_text), std::string(filename));
  if (!res.ok) {
    std::string msg = res.error().empty() ? "failed to parse decl" : res.error();
    return ::inherents::Result<::IrDecl, bapel::RegionString>::err(
        reg->copy_string(msg));
  }
  return ::inherents::Result<::IrDecl, bapel::RegionString>::ok(
      std::move(res.value));
}

}  // namespace parser_ffi
