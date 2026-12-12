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
  auto* r = bapel::global_ctx().region;
  auto res = ::comp_query_source_file(r, std::string_view(filename));
  if (::inherents::Result<::CompSourceFileQuery, bapel::RegionString>::is_err(&res)) {
    err = std::string(std::get<1>(res).view());
    return false;
  }
  const auto& q = std::get<0>(res);
  out_query.imports.reserve(static_cast<size_t>(q.file_imports.size()));
  for (int64_t i = 0; i < q.file_imports.size(); ++i) out_query.imports.push_back(q.file_imports.at(i));
  out_query.impls.reserve(static_cast<size_t>(q.file_impls.size()));
  for (int64_t i = 0; i < q.file_impls.size(); ++i) out_query.impls.push_back(q.file_impls.at(i));
  out_query.flags.reserve(static_cast<size_t>(q.file_flags.size()));
  for (int64_t i = 0; i < q.file_flags.size(); ++i) out_query.flags.push_back(q.file_flags.at(i));
  out_query.decls.reserve(static_cast<size_t>(q.decls.size()));
  for (int64_t i = 0; i < q.decls.size(); ++i) out_query.decls.push_back(q.decls.at(i));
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
