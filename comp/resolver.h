#pragma once

#include "comp/querier.h"

#include <string>

namespace comp {

inline bool resolve_module(const Querier& querier, ir::IrModule& mod, std::string& err) {
  bapel::RegionScope session_scope(querier.session_region());
  auto res = ::comp_resolve_module(querier.comp_querier(), &mod);
  if (::inherents::Result<::IrModule, bapel::RegionString>::is_err(&res)) {
    err = std::string(std::get<1>(res).view());
    return false;
  }
  mod = std::move(std::get<0>(res));
  return true;
}

}  // namespace comp
