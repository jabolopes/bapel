#pragma once

#include "bapel/compiler/comp.h"
#include "bin/ir_decl.h"
#include "bin/ir_module.h"

#include <string>
#include <vector>

namespace comp {

inline bool rewrite_self_recursive_decls(std::vector<ir::IrDecl>& decls, std::string& err) {
  auto res = ::rewrite_self_recursive_decls(bapel::global_ctx().region, &decls);
  if (std::get<0>(res).has_value()) {
    err = *std::get<0>(res);
    return false;
  }
  decls = std::move(std::get<1>(res));
  return true;
}

inline bool rewrite_self_recursive_module(ir::IrModule& mod, std::string& err) {
  auto res = ::rewrite_self_recursive_module(bapel::global_ctx().region, &mod);
  if (std::get<0>(res).has_value()) {
    err = *std::get<0>(res);
    return false;
  }
  mod = std::move(std::get<1>(res));
  return true;
}

} // namespace comp
