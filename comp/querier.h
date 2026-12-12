#pragma once

#include "ast/ast_decl.h"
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
  Querier() : session_arena_(std::make_shared<bapel::ArenaRegion>()),
              inner_(::inherents::CompQuerier::mk(&session_arena_->region, finder_.inner())) {}
  explicit Querier(ModuleFinder finder)
      : finder_(std::move(finder)),
        session_arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::inherents::CompQuerier::mk(&session_arena_->region, finder_.inner())) {}

  bapel::Region* session_region() const {
    return &session_arena_->region;
  }

  ::CompQuerier* comp_querier() const {
    return &inner_;
  }

  ir::Filename base_source_filename(const ir::ModuleID& module_id) const {
    return finder_.base_source_filename(module_id);
  }

  ir::Filename impl_source_filename(const ir::Filename& base_filename, const ir::Filename& relative_impl_filename) const {
    return finder_.impl_source_filename(base_filename, relative_impl_filename);
  }

  bool query_module(const ir::ModuleID& module_id, ModuleQuery& out_query, std::string& err) const {
    bapel::RegionScope session_scope(session_region());
    auto res = ::inherents::CompQuerier::query_module(&inner_, const_cast<ir::ModuleID*>(&module_id));
    if (::inherents::Result<::CompSourceFileQuery, bapel::RegionString>::is_err(&res)) {
      err = std::string(std::get<1>(res).view());
      return false;
    }
    const auto& q = std::get<0>(res);
    out_query.imports.clear();
    out_query.impls.clear();
    out_query.flags.clear();
    out_query.decls.clear();
    for (int64_t i = 0; i < q.file_imports.size(); ++i) out_query.imports.push_back(q.file_imports.at(i));
    for (int64_t i = 0; i < q.file_impls.size(); ++i) out_query.impls.push_back(q.file_impls.at(i));
    for (int64_t i = 0; i < q.file_flags.size(); ++i) out_query.flags.push_back(q.file_flags.at(i));
    for (int64_t i = 0; i < q.decls.size(); ++i) out_query.decls.push_back(q.decls.at(i));
    return true;
  }

  bool query_module_exports(const ir::ModuleID& module_id, ModuleQuery& out_query, std::string& err) const {
    bapel::RegionScope session_scope(session_region());
    auto res = ::inherents::CompQuerier::query_module_exports(&inner_, const_cast<ir::ModuleID*>(&module_id));
    if (::inherents::Result<::CompSourceFileQuery, bapel::RegionString>::is_err(&res)) {
      err = std::string(std::get<1>(res).view());
      return false;
    }
    const auto& q = std::get<0>(res);
    out_query.imports.clear();
    out_query.impls.clear();
    out_query.flags.clear();
    out_query.decls.clear();
    for (int64_t i = 0; i < q.file_imports.size(); ++i) out_query.imports.push_back(q.file_imports.at(i));
    for (int64_t i = 0; i < q.file_impls.size(); ++i) out_query.impls.push_back(q.file_impls.at(i));
    for (int64_t i = 0; i < q.file_flags.size(); ++i) out_query.flags.push_back(q.file_flags.at(i));
    for (int64_t i = 0; i < q.decls.size(); ++i) out_query.decls.push_back(q.decls.at(i));
    return true;
  }

  void register_module(const std::string& name, ModuleQuery query) {
    auto* r = session_region();
    ::CompSourceFileQuery q{
        .file_imports = bapel::Vec<::ModuleID>(r),
        .file_impls = bapel::Vec<::Filename>(r),
        .file_flags = bapel::Vec<::Filename>(r),
        .decls = bapel::Vec<::IrDecl>(r),
    };
    for (const auto& imp : query.imports) q.file_imports.push(imp);
    for (const auto& im : query.impls) q.file_impls.push(im);
    for (const auto& fl : query.flags) q.file_flags.push(fl);
    for (const auto& d : query.decls) q.decls.push(d);
    ::inherents::CompQuerier::register_module(&inner_, std::string_view(name), std::move(q));
  }

  const ModuleFinder& finder() const { return finder_; }

 private:
  ModuleFinder finder_;
  mutable std::shared_ptr<bapel::ArenaRegion> session_arena_;
  mutable ::CompQuerier inner_;
};

} // namespace comp
