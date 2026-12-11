#pragma once

#include "ast/ast_decl.h"
#include "comp/desugar.h"
#include "ast/ast_source_file.h"
#include "bin/ir_base.h"
#include "bin/ir_decl.h"
#include "bin/ir_module.h"
#include "comp/module_finder.h"
#include "cpp_parser/parser.h"

#include <algorithm>
#include <cstdio>
#include <fstream>
#include <map>
#include <sstream>
#include <string>
#include <vector>

namespace comp {

struct SourceFileQuery {
  std::vector<ir::ModuleID> imports;
  std::vector<ir::Filename> impls;
  std::vector<ir::Filename> flags;
  std::vector<ir::IrDecl> decls;
};

struct ModuleQuery {
  std::vector<ir::ModuleID> imports;
  std::vector<ir::Filename> impls;
  std::vector<ir::Filename> flags;
  std::vector<ir::IrDecl> decls;
};

inline void replace_all_str(std::string& str, const std::string& from, const std::string& to) {
  size_t start_pos = 0;
  while ((start_pos = str.find(from, start_pos)) != std::string::npos) {
    str.replace(start_pos, from.length(), to);
    start_pos += to.length();
  }
}

inline bool query_source_file(const std::string& filename, SourceFileQuery& out_query, std::string& err) {
  if ((filename.size() >= 3 && filename.substr(filename.size() - 3) == ".cc") ||
      (filename.size() >= 4 && filename.substr(filename.size() - 4) == ".cpp") ||
      (filename.size() >= 4 && filename.substr(filename.size() - 4) == ".cxx") ||
      (filename.size() >= 2 && filename.substr(filename.size() - 2) == ".c")) {
    return true;
  }
  if (filename.size() >= 2 && filename.substr(filename.size() - 2) == ".h") {
    std::ifstream ifs(filename);
    if (!ifs) {
      err = "failed to open header file: " + filename;
      return false;
    }
    std::string line;
    while (std::getline(ifs, line)) {
      auto idx = line.find("@bpl:");
      if (idx == std::string::npos) continue;
      std::string raw_decl = line.substr(idx + 5);
      auto opt_decl = ::normalize_annotation_decl(&raw_decl);
      if (!opt_decl.has_value()) continue;
      auto res = parser::parse_decl(*opt_decl, "<stdin>");
      if (res.ok) {
        out_query.decls.push_back(std::move(res.value));
      }
    }
    return true;
  }

  // Parse .bpl file via parser
  auto res = parser::parse_source_file_from_file(filename);
  if (!res.ok) {
    err = res.error().empty() ? ("failed to parse source file: " + filename) : res.error();
    return false;
  }

  const ast::SourceFile& sf = res.value;
  out_query.imports = sf.imports.ids;
  out_query.impls = sf.impls.filenames;
  out_query.flags = sf.flags.filenames;

  for (const auto& s : sf.body) {
    switch (s.case_val) {
      case ast::SourceCase::DeclSource:
        if (s.decl_data) out_query.decls.push_back(*s.decl_data);
        break;
      case ast::SourceCase::FunctionSource:
        if (s.function_data) out_query.decls.push_back(s.function_data->decl());
        break;
      case ast::SourceCase::TraitSource:
        if (s.trait_data) out_query.decls.push_back(comp::desugar_trait(*s.trait_data));
        break;
      case ast::SourceCase::ImplSource:
        if (s.impl_data) out_query.decls.push_back(ir::trait_impl_decl(comp::desugar_impl(*s.impl_data)));
        break;
    }
  }
  {
    auto* r = bapel::global_ctx().region;
    bapel::Vec<ir::IrDecl> v(r);
    for (auto& d : out_query.decls) v.push(std::move(d));
    auto res = ::comp_synthesize_query_variant_constructors(r, &v);
    out_query.decls.clear();
    out_query.decls.reserve(static_cast<size_t>(res.size()));
    for (int64_t i = 0; i < res.size(); ++i) out_query.decls.push_back(res.at(i));
  }
  return true;
}

class Querier {
 public:
  Querier() = default;
  explicit Querier(ModuleFinder finder)
      : finder_(std::move(finder)),
        session_arena_(std::make_shared<bapel::ArenaRegion>()) {}

  bapel::Region* session_region() const {
    if (!session_arena_) {
      session_arena_ = std::make_shared<bapel::ArenaRegion>();
    }
    return &session_arena_->region;
  }

  ir::Filename base_source_filename(const ir::ModuleID& module_id) const {
    return finder_.base_source_filename(module_id);
  }

  ir::Filename impl_source_filename(const ir::Filename& base_filename, const ir::Filename& relative_impl_filename) const {
    return finder_.impl_source_filename(base_filename, relative_impl_filename);
  }

  bool query_module(const ir::ModuleID& module_id, ModuleQuery& out_query, std::string& err) const {
    auto it = cached_modules_.find(module_id.name);
    if (it != cached_modules_.end()) {
      out_query = it->second;
      return true;
    }

    bapel::RegionScope session_scope(session_region());

    ir::Filename base_fn = finder_.base_source_filename(module_id);
    if (base_fn.value.empty()) {
      err = "could not find module " + module_id.name;
      return false;
    }

    SourceFileQuery base_query;
    if (!query_source_file(base_fn.value, base_query, err)) {
      return false;
    }

    out_query.imports = base_query.imports;
    out_query.impls = base_query.impls;
    out_query.flags = base_query.flags;
    out_query.decls = base_query.decls;

    for (const auto& rel_impl : base_query.impls) {
      ir::Filename impl_fn = finder_.impl_source_filename(base_fn, rel_impl);
      SourceFileQuery impl_query;
      if (query_source_file(impl_fn.value, impl_query, err)) {
        out_query.decls.insert(out_query.decls.end(), impl_query.decls.begin(), impl_query.decls.end());
      }
    }

    for (auto& d : out_query.decls) {
      d.pos.filename = module_id.name;
    }

    cached_modules_[module_id.name] = out_query;
    return true;
  }

  bool query_module_exports(const ir::ModuleID& module_id, ModuleQuery& out_query, std::string& err) const {
    if (!query_module(module_id, out_query, err)) {
      return false;
    }
    auto* r = bapel::global_ctx().region;
    bapel::Vec<ir::IrDecl> v(r);
    for (auto& d : out_query.decls) v.push(std::move(d));
    auto res = ::filter_exported_decls(r, &v);
    out_query.decls.clear();
    out_query.decls.reserve(static_cast<size_t>(res.size()));
    for (int64_t i = 0; i < res.size(); ++i) out_query.decls.push_back(res.at(i));
    return true;
  }

  void register_module(const std::string& name, ModuleQuery query) {
    cached_modules_[name] = std::move(query);
  }

  const ModuleFinder& finder() const { return finder_; }

 private:
  ModuleFinder finder_;
  mutable std::map<std::string, ModuleQuery> cached_modules_;
  mutable std::shared_ptr<bapel::ArenaRegion> session_arena_;
};

} // namespace comp
