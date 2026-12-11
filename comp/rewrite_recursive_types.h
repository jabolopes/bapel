#pragma once

#include "bapel/compiler/comp.h"
#include "bin/ir_decl.h"
#include "bin/ir_module.h"

#include <string>
#include <vector>

namespace comp {

inline bool rewrite_self_recursive_decls(std::vector<ir::IrDecl>& decls, std::string& err) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<ir::IrDecl> v(r);
  for (auto& d : decls) v.push(std::move(d));
  auto res = ::rewrite_self_recursive_decls(r, &v);
  if (std::get<0>(res).has_value()) {
    err = *std::get<0>(res);
    return false;
  }
  auto& out = std::get<1>(res);
  decls.clear();
  decls.reserve(static_cast<size_t>(out.size()));
  for (int64_t i = 0; i < out.size(); ++i) decls.push_back(out.at(i));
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
