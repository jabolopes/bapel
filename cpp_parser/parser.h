#pragma once

#include "antlr4-runtime.h"
#include "bapel/compiler/ast.h"
#include "cpp_parser/ast_builder.h"
#include "cpp_parser/error_listener.h"
#include "cpp_parser/generated/bapelLexer.h"
#include "cpp_parser/generated/bapelParser.h"

#include <fstream>
#include <sstream>
#include <string>
#include <utility>
#include <vector>

namespace parser {
using namespace ::modules::bapel_core;
using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_ast;


template <typename T>
struct ParseResult {
  bool ok = false;
  T value{};
  std::vector<std::string> errors;

  std::string error() const {
    return errors.empty() ? "" : errors.front();
  }

  explicit operator bool() const { return ok; }
};

inline ParseResult<AstSourceFile> parse_source_file(
    const std::string& input_code,
    const std::string& filename = "<inline>",
    bapel::Region* reg = bapel::global_ctx().region) {
  ParseResult<AstSourceFile> result;
  antlr4::ANTLRInputStream stream(input_code);
  bapelLexer lexer(&stream);
  ast::BapelErrorListener error_listener(filename);
  lexer.removeErrorListeners();
  lexer.addErrorListener(&error_listener);

  antlr4::CommonTokenStream tokens(&lexer);
  bapelParser parser(&tokens);
  parser.removeErrorListeners();
  parser.addErrorListener(&error_listener);

  auto* tree = parser.sourceFile();
  if (error_listener.has_errors()) {
    result.ok = false;
    result.errors = error_listener.errors();
    return result;
  }

  ast::AstBuilder builder(filename, reg);
  AstSourceFile sf = tree->accept(&builder).as<AstSourceFile>();
  sf.filename = Filename{reg->copy_string(filename), Pos{}};

  auto val_err = ::modules::bapel_compiler_ast::inherents::AstSourceFile::validate(::modules::bapel_core::inherents::Ptr<AstSourceFile>::mk(sf), reg);
  if (val_err.index() == 1) {
    result.ok = false;
    result.errors.push_back(std::string(std::get<1>(val_err).view()));
    return result;
  }

  result.ok = true;
  result.value = std::move(sf);
  return result;
}

inline ParseResult<AstSourceFile> parse_source_file_from_file(
    const std::string& filepath,
    bapel::Region* reg = bapel::global_ctx().region) {
  std::ifstream file(filepath);
  if (!file.is_open()) {
    ParseResult<AstSourceFile> result;
    result.ok = false;
    result.errors = {"failed to open file: " + filepath};
    return result;
  }
  std::stringstream buffer;
  buffer << file.rdbuf();
  return parse_source_file(buffer.str(), filepath, reg);
}

inline ParseResult<IrDecl> parse_decl(
    const std::string& input_code,
    const std::string& filename = "<inline>",
    bapel::Region* reg = bapel::global_ctx().region) {
  ParseResult<IrDecl> result;
  antlr4::ANTLRInputStream stream(input_code);
  bapelLexer lexer(&stream);
  ast::BapelErrorListener error_listener(filename);
  lexer.removeErrorListeners();
  lexer.addErrorListener(&error_listener);

  antlr4::CommonTokenStream tokens(&lexer);
  bapelParser parser(&tokens);
  parser.removeErrorListeners();
  parser.addErrorListener(&error_listener);

  auto* tree = parser.decl();
  if (error_listener.has_errors()) {
    result.ok = false;
    result.errors = error_listener.errors();
    return result;
  }

  ast::AstBuilder builder(filename, reg);
  IrDecl decl = tree->accept(&builder).as<IrDecl>();

  result.ok = true;
  result.value = std::move(decl);
  return result;
}

} // namespace parser

namespace bapel_parser {

inline std::tuple<int64_t, std::string> run_impl(const std::vector<std::string>& args) {
  std::string symbol = "SourceFile";
  std::string format = "bpl";
  bool with_pos = false;
  std::string filename;
  std::string input_path;

  for (size_t i = 0; i < args.size(); ++i) {
    const std::string& arg = args[i];
    if (arg == "--with-pos" || arg == "-with-pos") {
      with_pos = true;
    } else if (arg.rfind("--symbol=", 0) == 0) {
      symbol = arg.substr(9);
    } else if (arg.rfind("-symbol=", 0) == 0) {
      symbol = arg.substr(8);
    } else if (arg == "--symbol" || arg == "-symbol") {
      if (i + 1 < args.size()) symbol = args[++i];
    } else if (arg.rfind("--format=", 0) == 0) {
      format = arg.substr(9);
    } else if (arg.rfind("-format=", 0) == 0) {
      format = arg.substr(8);
    } else if (arg == "--format" || arg == "-format") {
      if (i + 1 < args.size()) format = args[++i];
    } else if (arg.rfind("--filename=", 0) == 0) {
      filename = arg.substr(11);
    } else if (arg.rfind("-filename=", 0) == 0) {
      filename = arg.substr(10);
    } else if (arg == "--filename" || arg == "-filename") {
      if (i + 1 < args.size()) filename = args[++i];
    } else if (arg.rfind("-", 0) != 0) {
      if (input_path.empty()) {
        input_path = arg;
      } else {
        return {1, "Expected at most one argument\n"};
      }
    }
  }

  std::string input_code;
  if (!input_path.empty()) {
    std::ifstream file(input_path);
    if (file.is_open()) {
      std::stringstream buffer;
      buffer << file.rdbuf();
      input_code = buffer.str();
      if (filename.empty()) {
        filename = input_path;
      }
    } else {
      input_code = input_path;
      if (filename.empty()) {
        filename = "<inline>";
      }
    }
  } else {
    filename = "<inline>";
  }

  std::stringstream out;
  if (symbol == "SourceFile") {
    auto res = parser::parse_source_file(input_code, filename);
    if (!res.ok) {
      std::string err_out;
      for (const auto& err : res.errors) {
        err_out += err + "\n";
      }
      return {1, err_out};
    }
    auto& sf = res.value;
    bapel::ArenaRegion tmp_reg;
    out << ::modules::bapel_compiler_ast::inherents::AstSourceFile::to_string(::modules::bapel_core::inherents::Ptr<::modules::bapel_compiler_ast::AstSourceFile>::mk(sf), &tmp_reg.region, with_pos).view() << "\n";
    return {0, out.str()};
  } else if (symbol == "Decl") {
    auto res = parser::parse_decl(input_code, filename);
    if (!res.ok) {
      std::string err_out;
      for (const auto& err : res.errors) {
        err_out += err + "\n";
      }
      return {1, err_out};
    }
    bapel::ArenaRegion tmp_reg;
    out << ::modules::bapel_compiler_ir::inherents::IrDecl::to_bpl_string(const_cast<::modules::bapel_compiler_ir::IrDecl*>(&res.value), &tmp_reg.region, false).view() << "\n";
    return {0, out.str()};
  }

  return {1, "Unsupported symbol \"" + symbol + "\"\n"};
}

// @bpl: pub bapel_parser::run: forall ['r: Region, 'a: Region] (RegionHandle 'r, Ptr (Vec 'a (String 'a))) -> (i64, String 'r)
template <typename Reg>
inline std::tuple<int64_t, ::modules::bapel_core::String> run(Reg* reg, ::modules::bapel_collections::Vec<::modules::bapel_core::String>* args) {
  std::vector<std::string> v;
  int64_t n = args->size();
  v.reserve(n);
  for (int64_t i = 0; i < n; ++i) {
    v.emplace_back(args->at(i).view());
  }
  auto [rc, out] = run_impl(v);
  return {rc, reg->copy_string(out)};
}

} // namespace bapel_parser

namespace modules::bapel_compiler_parser::bapel_parser {
using ::bapel_parser::run;
} // namespace modules::bapel_compiler_parser::bapel_parser
