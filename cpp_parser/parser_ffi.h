#pragma once

#include "bapel/compiler/ast.h"
#include "bapel/compiler/ir.h"
#include "bapel/core.h"
#include "bapel/region.h"
#include "cpp_parser/parser.h"

#include <string>
#include <string_view>

namespace parser_ffi {
using namespace ::modules::bapel_core;
using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_ast;


inline Result<ParsedFile, bapel::RegionString> parse_file(
    bapel::Region* reg, std::string_view filepath) {
  auto res = parser::parse_source_file_from_file(std::string(filepath), reg);
  if (!res.ok) {
    std::string msg = res.error().empty()
                          ? ("failed to parse source file: " + std::string(filepath))
                          : res.error();
    return ::modules::bapel_core::inherents::Result<ParsedFile, bapel::RegionString>::err(
        reg->copy_string(msg));
  }
  ParsedFile pf = ast_desugar_source_file(reg, ::modules::bapel_core::inherents::Ptr<AstSourceFile>::mk(res.value));
  return ::modules::bapel_core::inherents::Result<ParsedFile, bapel::RegionString>::ok(std::move(pf));
}

}  // namespace parser_ffi

namespace modules::bapel_compiler_parser::parser_ffi {
using ::parser_ffi::parse_file;
}  // namespace modules::bapel_compiler_parser::parser_ffi
