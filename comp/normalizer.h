#pragma once

#include "bin/ir_base.h"
#include "bin/ir_decl.h"
#include "bin/ir_function.h"
#include "bin/ir_module.h"
#include "comp/rewrite_recursive_types.h"
#include "comp/querier.h"
#include "comp/resolver.h"

#include <string>

namespace comp {

inline bool normalize_module(const Querier& querier, const std::string& base_filename, ir::IrModule& out_module, std::string& err) {
  auto* r = bapel::global_ctx().region;
  auto res = ::comp_parse_and_desugar_file(r, std::string_view(base_filename), true);
  if (::inherents::Result<::CompDesugaredFile, bapel::RegionString>::is_err(&res)) {
    err = std::string(std::get<1>(res).view());
    return false;
  }
  auto base = std::move(std::get<0>(res));

  out_module = ir::IrModule{};
  out_module.module_id = std::move(base.module_id);
  out_module.mod_imports = bapel::Vec<ir::IrResolvedImport>(r);
  out_module.mod_flags = std::move(base.mod_flags);
  out_module.mod_impls = std::move(base.mod_impls);
  out_module.import_decls = bapel::Vec<ir::IrDecl>(r);
  out_module.files = bapel::Vec<ir::IrFile>(r);
  out_module.files.push(std::move(base.file));

  if (!resolve_module(querier, out_module, err)) {
    return false;
  }

  if (!rewrite_self_recursive_module(out_module, err)) {
    return false;
  }

  return true;
}

} // namespace comp
