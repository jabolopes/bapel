#pragma once

#include "bapel/compiler/codegen/cpp.h"
#include "bapel/compiler/comp.h"

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <map>
#include <memory>
#include <string>

namespace comp {
using namespace ::modules::bapel_core;
using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_ast;
using namespace ::modules::bapel_compiler_ts;
using namespace ::modules::bapel_compiler_comp;
using namespace ::modules::bapel_compiler_codegen_cpp;


class ModuleFinder {
 public:
  ModuleFinder()
      : arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::modules::bapel_compiler_comp::inherents::CompModuleFinder::empty(&arena_->region)) {}
  ModuleFinder(std::map<std::string, std::string> by_name, std::map<std::string, std::string> by_prefix)
      : arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::modules::bapel_compiler_comp::inherents::CompModuleFinder::empty(&arena_->region)) {
    for (const auto& [k, v] : by_name) {
      ::modules::bapel_compiler_comp::inherents::CompModuleFinder::add_module(&inner_, ::modules::bapel_core::String(k), ::modules::bapel_core::String(v));
    }
    for (const auto& [k, v] : by_prefix) {
      ::modules::bapel_compiler_comp::inherents::CompModuleFinder::add_prefix(&inner_, ::modules::bapel_core::String(k), ::modules::bapel_core::String(v));
    }
  }
  const CompModuleFinder& inner() const { return inner_; }

 private:
  std::shared_ptr<bapel::ArenaRegion> arena_;
  CompModuleFinder inner_;
};

class Querier {
 public:
  Querier()
      : session_arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::modules::bapel_compiler_comp::inherents::CompQuerier::mk(&session_arena_->region, finder_.inner())) {}
  explicit Querier(ModuleFinder finder)
      : finder_(std::move(finder)),
        session_arena_(std::make_shared<bapel::ArenaRegion>()),
        inner_(::modules::bapel_compiler_comp::inherents::CompQuerier::mk(&session_arena_->region, finder_.inner())) {}

  bapel::Region* session_region() const { return &session_arena_->region; }
  CompQuerier* comp_querier() const { return &inner_; }

 private:
  ModuleFinder finder_;
  mutable std::shared_ptr<bapel::ArenaRegion> session_arena_;
  mutable CompQuerier inner_;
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

inline bool typecheck_module_from_file(const Querier& querier, TypecheckOptions options, const std::string& base_filename, IrTypedModule& out_typed, std::string& err) {
  bapel::RegionScope session_scope(querier.session_region());
  ::modules::bapel_compiler_comp::TypecheckOptions bpl_opts{
      options.skip_default_context,
      options.skip_term_typechecker,
      options.skip_undefined_term_checks,
  };
  auto res = comp_typecheck_module_from_file(querier.comp_querier(), bpl_opts, std::string_view(base_filename));
  if (::modules::bapel_core::inherents::Result<IrTypedModule, bapel::RegionString>::is_err(&res)) {
    err = std::string(std::get<1>(res).view());
    return false;
  }
  out_typed = std::move(std::get<0>(res));
  return true;
}

inline bool normalize_module(const Querier& querier, const std::string& base_filename, IrModule& out_module, std::string& err) {
  bapel::RegionScope session_scope(querier.session_region());
  auto res = comp_normalize_module(querier.comp_querier(), std::string_view(base_filename));
  if (::modules::bapel_core::inherents::Result<IrModule, bapel::RegionString>::is_err(&res)) {
    err = std::string(std::get<1>(res).view());
    return false;
  }
  out_module = std::move(std::get<0>(res));
  return true;
}

}  // namespace comp

namespace codegen {

using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_codegen_cpp;

inline bool print_module_to_file(bapel::Region* reg, IrTypedModule& mod, PrinterMode mode, const std::string& filename) {
  std::ofstream f(filename);
  if (!f.is_open()) return false;
  f << std::string_view(print_module_to_string(reg, &mod, mode));
  f.close();
  std::string cmd = "clang-format -i " + filename + " 2>/dev/null";
  std::system(cmd.c_str());
  return true;
}

inline int64_t compile_module(comp::Session* session, const std::string& base_file, const std::string& output_base) {
  comp::TypecheckOptions options;
  IrTypedModule mod;
  std::string err;
  if (!comp::typecheck_module_from_file(session->querier, options, base_file, mod, err)) {
    std::cerr << "Typecheck error in " << base_file << ":\n" << err << "\n";
    return 1;
  }
  auto* r = session->querier.session_region();
  mod = record_anonymous_types_from_module(r, &mod);
  std::string base = output_base;
  auto dot = base.rfind('.');
  if (dot != std::string::npos) base = base.substr(0, dot);
  if (!print_module_to_file(r, mod, PrinterMode::mk_mode_public_header(), base + ".h")) return 1;
  if (!print_module_to_file(r, mod, PrinterMode::mk_mode_private_header(), base + "_private.h")) return 1;
  if (!print_module_to_file(r, mod, PrinterMode::mk_mode_source(), base + ".cc")) return 1;
  return 0;
}

}  // namespace codegen
