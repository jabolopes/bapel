#pragma once

#include "ir_term.h"

namespace ir {

using ::IrFunction;

inline std::string function_to_string(const IrFunction& f, bool with_pos = false) {
  return ::inherents::IrFunction::to_bpl_string(const_cast<IrFunction*>(&f), with_pos);
}

inline IrFunction new_function(
    bool export_flag,
    std::string id,
    std::vector<TypeParam> type_params,
    std::vector<FunctionArg> args,
    IrType ret_type,
    IrTerm body) {
  return ::inherents::IrFunction::new_fn(
      export_flag, std::move(id), std::move(type_params), std::move(args), std::move(ret_type), std::move(body));
}

} // namespace ir
