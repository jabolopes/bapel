#pragma once

#include "bapel/compiler/ir.h"
#include "ir_type.h"

namespace ir {

inline IrType substitute_type(const IrType& t, const IrType& source, const IrType& target) {
  return ::ir_substitute_type(bapel::global_ctx().region, 
      const_cast<::IrType*>(&t),
      const_cast<::IrType*>(&source),
      const_cast<::IrType*>(&target));
}

} // namespace ir
