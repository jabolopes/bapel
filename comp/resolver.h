#pragma once

#include "bin/ir_base.h"
#include "bin/ir_decl.h"
#include "bin/ir_function.h"
#include "bin/ir_module.h"
#include "comp/querier.h"

#include <map>
#include <set>
#include <string>
#include <vector>

namespace comp {

struct ImportedModuleState {
  bool visiting = false;
  bool completed = false;
};

inline bool finalize_decls(bapel::Vec<ir::IrDecl>& decls, std::string& err) {
  auto res = ::comp_finalize_decls(bapel::global_ctx().region, &decls);
  if (std::get<0>(res).has_value()) {
    err = *std::get<0>(res);
    return false;
  }
  decls = std::move(std::get<1>(res));
  return true;
}

class Resolver {
 public:
  explicit Resolver(const Querier& querier) : querier_(querier) {}

  bool resolve_module(ir::IrModule& mod, std::string& err) {
    imported_modules_.clear();
    if (!mod.module_id.name.empty()) {
      imported_modules_[ir::module_id_to_filename(mod.module_id)] = ImportedModuleState{true, false};
    }

    // 1. Resolve all impls declared in the base file and append them to mod.files
    // in the exact order they appear in the base file's impls section.
    auto* r = bapel::global_ctx().region;
    std::vector<ir::Filename> rel_impls;
    for (int64_t i = 0; i < mod.mod_impls.size(); ++i) {
      rel_impls.push_back(mod.mod_impls.at(i).relative_filename);
    }
    mod.mod_impls = bapel::Vec<ir::IrImpl>(r);

    ir::Filename base_filename = mod.files.size() == 0 ? ir::Filename{} : mod.files.at(0).filename;
    std::set<std::string> seen_impls;
    for (const auto& rel_impl : rel_impls) {
      ir::Filename impl_fn = querier_.impl_source_filename(base_filename, rel_impl);
      if (!seen_impls.insert(impl_fn.value).second) {
        err = "duplicate implementation file \"" + impl_fn.value + "\" in impls section";
        return false;
      }
      mod.mod_impls.push(ir::new_impl(impl_fn));

      const std::string& path = impl_fn.value;
      bool is_bpl = (path.size() >= 4 && path.substr(path.size() - 4) == ".bpl");
      if (is_bpl) {
        auto res = parser::parse_source_file_from_file(path);
        if (!res.ok) {
          err = res.error().empty() ? ("failed to parse implementation file: " + path) : res.error();
          return false;
        }
        comp::DesugaredFile impl_desugared = comp::desugar_source_file(res.value);
        if (impl_desugared.module_id.name != mod.module_id.name) {
          err = "implementation file \"" + path + "\" declares module \"" + impl_desugared.module_id.name +
                "\", expected \"" + mod.module_id.name + "\"";
          return false;
        }
        if (!impl_desugared.impls.empty()) {
          err = "implementation file \"" + path + "\" cannot declare an impls section (only the base file may)";
          return false;
        }
        if (!impl_desugared.flags.empty()) {
          err = "implementation file \"" + path + "\" cannot declare a flags section (only the base file may)";
          return false;
        }
        impl_desugared.file.case_val = ir::IrFileCase::mk_file_impl();
        impl_desugared.file.filename = impl_fn;
        mod.files.push(std::move(impl_desugared.file));
      } else {
        SourceFileQuery sf_query;
        if (!query_source_file(path, sf_query, err)) {
          return false;
        }
        ir::IrFile f;
        f.case_val = ir::IrFileCase::mk_file_ffi();
        f.filename = impl_fn;
        f.file_imports = bapel::Vec<ir::IrImport>(r);
        f.decls = bapel::Vec<ir::IrDecl>(r);
        for (auto& d : sf_query.decls) f.decls.push(std::move(d));
        f.trait_impls = bapel::Vec<ir::IrTraitImpl>(r);
        f.functions = bapel::Vec<ir::IrFunction>(r);
        mod.files.push(std::move(f));
      }
    }

    // 2. For each file, add implicit function decls, clean per-file imports/decls/trait_impls,
    // and resolve all unique imported modules.
    for (int64_t fi = 0; fi < mod.files.size(); ++fi) {
      auto file = mod.files.at(fi);
      auto [prep_err, prep_file] = ::prepare_file_decls(r, &file);
      if (prep_err.has_value()) {
        err = *prep_err;
        return false;
      }
      mod.files.at(fi) = prep_file;

      for (int64_t ii = 0; ii < prep_file.file_imports.size(); ++ii) {
        if (!resolve_module_import(prep_file.file_imports.at(ii).module_id, mod, err)) {
          return false;
        }
      }
    }

    mod.mod_imports = ::sort_resolved_imports(r, &mod.mod_imports);

    if (!finalize_decls(mod.import_decls, err)) {
      return false;
    }

    return true;
  }

 private:
  bool resolve_module_import(const ir::ModuleID& module_id, ir::IrModule& mod, std::string& err) {
    std::string norm_name = ir::module_id_to_filename(module_id);
    auto it = imported_modules_.find(norm_name);
    if (it != imported_modules_.end()) {
      if (it->second.visiting) {
        err = "import cycle with module \"" + module_id.name + "\"";
        return false;
      }
      return true;
    }

    imported_modules_[norm_name] = ImportedModuleState{true, false};

    ModuleQuery module_query;
    if (!querier_.query_module_exports(module_id, module_query, err)) {
      return false;
    }

    ir::Filename imp_fn = querier_.base_source_filename(module_id);
    auto* r = bapel::global_ctx().region;
    bapel::Vec<ir::ModuleID> deps(r);
    for (const auto& dep : module_query.imports) deps.push(dep);
    mod.mod_imports.push(ir::IrResolvedImport{module_id, imp_fn, deps});

    for (const auto& dep : module_query.imports) {
      if (!resolve_module_import(dep, mod, err)) {
        return false;
      }
    }

    for (const auto& d : module_query.decls) {
      mod.import_decls.push(d);
    }

    imported_modules_[norm_name] = ImportedModuleState{false, true};
    return true;
  }

  const Querier& querier_;
  std::map<std::string, ImportedModuleState> imported_modules_;
};

inline bool resolve_module(const Querier& querier, ir::IrModule& mod, std::string& err) {
  Resolver resolver(querier);
  return resolver.resolve_module(mod, err);
}

} // namespace comp
