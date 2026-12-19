module bapel.compiler.codegen.cpp

imports {
  bapel.compiler.ir
  bapel.core
  bapel.format
}

impls {
  "fnv1a.h"
  "cpp_util.bpl"
  "cpp_anonymous_types.bpl"
  "cpp_printer.bpl"
  "cpp_type.bpl"
  "cpp_hoist.bpl"
  "cpp_term.bpl"
  "cpp_decl.bpl"
}

extern {
  pub fnv1a_hash_str: forall ['r: Region, 's: Region] (RegionHandle 'r, String 's) -> String 'r
}
