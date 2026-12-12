#pragma once

#include "bapel/compiler/comp.h"

#include <map>
#include <memory>
#include <string>

namespace comp {

class ModuleFinder {
 public:
  ModuleFinder() : inner_(::inherents::CompModuleFinder::empty()) {}
  ModuleFinder(std::map<std::string, std::string> by_name, std::map<std::string, std::string> by_prefix)
      : inner_(::inherents::CompModuleFinder::mk(std::move(by_name), std::move(by_prefix))) {}
  const ::CompModuleFinder& inner() const { return inner_; }

 private:
  ::CompModuleFinder inner_;
};

class Querier {
 public:
  Querier()
      : session_arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::inherents::CompQuerier::mk(&session_arena_->region, finder_.inner())) {}
  explicit Querier(ModuleFinder finder)
      : finder_(std::move(finder)),
        session_arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::inherents::CompQuerier::mk(&session_arena_->region, finder_.inner())) {}

  bapel::Region* session_region() const { return &session_arena_->region; }
  ::CompQuerier* comp_querier() const { return &inner_; }

 private:
  ModuleFinder finder_;
  mutable std::shared_ptr<bapel::ArenaRegion> session_arena_;
  mutable ::CompQuerier inner_;
};

// @bpl: pub type comp::Session
struct Session {
  Querier querier;

  Session() : querier(ModuleFinder({}, {{"", "."}})) {}
  explicit Session(Querier q) : querier(std::move(q)) {}
};

// @bpl: pub comp::mk_session: () -> comp::Session
inline Session mk_session() {
  return Session();
}

struct TypecheckOptions {
  bool skip_default_context = false;
  bool skip_term_typechecker = false;
  bool skip_undefined_term_checks = false;
};

inline bool typecheck_module_from_file(const Querier& querier, TypecheckOptions options, const std::string& base_filename, ir::IrTypedModule& out_typed, std::string& err) {
  bapel::RegionScope session_scope(querier.session_region());
  ::TypecheckOptions bpl_opts{
      options.skip_default_context,
      options.skip_term_typechecker,
      options.skip_undefined_term_checks,
  };
  auto res = ::comp_typecheck_module_from_file(querier.comp_querier(), bpl_opts, std::string_view(base_filename));
  if (::inherents::Result<::IrTypedModule, bapel::RegionString>::is_err(&res)) {
    err = std::string(std::get<1>(res).view());
    return false;
  }
  out_typed = std::move(std::get<0>(res));
  return true;
}

inline bool normalize_module(const Querier& querier, const std::string& base_filename, ir::IrModule& out_module, std::string& err) {
  bapel::RegionScope session_scope(querier.session_region());
  auto res = ::comp_normalize_module(querier.comp_querier(), std::string_view(base_filename));
  if (::inherents::Result<::IrModule, bapel::RegionString>::is_err(&res)) {
    err = std::string(std::get<1>(res).view());
    return false;
  }
  out_module = std::move(std::get<0>(res));
  return true;
}

}  // namespace comp
