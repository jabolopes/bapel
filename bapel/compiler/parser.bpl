module bapel.compiler.parser

imports {
  bapel.core
  bapel.region
  bapel.compiler.ir
}

impls {
  "../../cpp_parser/ir_base.h"
  "../../cpp_parser/ir_decl.h"
  "../../cpp_parser/ir_function.h"
  "../../cpp_parser/ir_module.h"
  "../../cpp_parser/ir_substitute_type.h"
  "../../cpp_parser/ir_term.h"
  "../../cpp_parser/ir_type.h"
  "../../cpp_parser/ir_typed_module.h"
  "../../ast/ast.h"
  "../../ast/ast_decl.h"
  "../../ast/ast_expr.h"
  "../../ast/ast_pos.h"
  "../../ast/ast_source_file.h"
  "../../cpp_parser/desugar_expr.h"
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
