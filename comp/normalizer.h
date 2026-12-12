#pragma once

#include "comp/session.h"

#include <string>

namespace comp {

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
