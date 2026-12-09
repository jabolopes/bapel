#pragma once

#include "bapel/compiler/comp.h"
#include "bin/ir_typed_module.h"
#include "comp/normalizer.h"
#include "comp/querier.h"

#include <string>

namespace comp {

struct TypecheckOptions {
  bool skip_default_context = false;
  bool skip_term_typechecker = false;
  bool skip_undefined_term_checks = false;
};

inline bool typecheck_module(TypecheckOptions options, ir::IrModule* mod, ir::IrTypedModule& out_typed, std::string& err) {
  ::TypecheckOptions bpl_opts{
      options.skip_default_context,
      options.skip_term_typechecker,
      options.skip_undefined_term_checks,
  };
  auto [opt_err, typed] = ::typecheck_module(bapel::global_ctx().region, bpl_opts, mod);
  if (opt_err.has_value()) {
    err = *opt_err;
    return false;
  }
  out_typed = std::move(typed);
  return true;
}

inline bool typecheck_module_from_file(const Querier& querier, TypecheckOptions options, const std::string& base_filename, ir::IrTypedModule& out_typed, std::string& err) {
  ir::IrModule mod;
  if (!normalize_module(querier, base_filename, mod, err)) {
    return false;
  }
  return typecheck_module(options, &mod, out_typed, err);
}

} // namespace comp
