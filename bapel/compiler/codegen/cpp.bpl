module bapel.compiler.codegen.cpp

imports {
  bapel.compiler.ir
  bapel.core
  bapel.format
}

impls {
  "fnv1a.h"
  "cpp/util.bpl"
  "cpp/anonymous_types.bpl"
  "cpp/printer.bpl"
  "cpp/type.bpl"
  "cpp/hoist.bpl"
  "cpp/term.bpl"
  "cpp/decl.bpl"
}

extern {
  pub fnv1a_hash_str: forall ['r: Region, 's: Region] (RegionHandle 'r, String 's) -> String 'r
}
