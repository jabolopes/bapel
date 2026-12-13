#pragma once

#include "ir_module.h"

namespace ir {

using ::IrTypedModule;

inline std::string typed_module_to_bpl_string(const IrTypedModule& m, bool with_pos = true) {
  return ::inherents::IrTypedModule::to_bpl_string(const_cast<IrTypedModule*>(&m), with_pos);
}

} // namespace ir
