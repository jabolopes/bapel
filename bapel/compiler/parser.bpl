module bapel.compiler.parser

imports {
  bapel.collections
  bapel.compiler.ast
  bapel.compiler.ir
  bapel.core
  bapel.region
}

impls {
  "../../cpp_parser/ast_builder.h"
  "../../cpp_parser/error_listener.h"
  "../../cpp_parser/parser.h"
  "../../cpp_parser/parser_ffi.h"
  "../../cpp_parser/generated/bapelBaseVisitor.cpp"
  "../../cpp_parser/generated/bapelBaseVisitor.h"
  "../../cpp_parser/generated/bapelLexer.cpp"
  "../../cpp_parser/generated/bapelLexer.h"
  "../../cpp_parser/generated/bapelParser.cpp"
  "../../cpp_parser/generated/bapelParser.h"
  "../../cpp_parser/generated/bapelVisitor.cpp"
  "../../cpp_parser/generated/bapelVisitor.h"
}

extern {
  pub bapel_parser::run: forall ['r: Region, 'a: Region] (RegionHandle 'r, Ptr (Vec 'a (String 'a))) -> (i64, String 'r)
  pub parser_ffi::parse_ast_file: forall ['m: Region, 's: Region] (RegionHandle 'm, String 's) -> Result (AstSourceFile 'm) (String 'm)
  pub parser_ffi::parse_file: forall ['m: Region, 's: Region] (RegionHandle 'm, String 's) -> Result (ParsedFile 'm) (String 'm)
  pub parser_ffi::parse_total_ns: () -> i64
}
