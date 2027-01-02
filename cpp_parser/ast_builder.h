#pragma once

#include "antlr4-runtime.h"
#include "bapel/compiler/ast.h"
#include "generated/bapelBaseVisitor.h"
#include "generated/bapelLexer.h"
#include "generated/bapelParser.h"
#include <cinttypes>
#include <climits>
#include <cstdio>
#include <sstream>
#include <string>
#include <vector>

namespace ast {
using namespace ::modules::bapel_core;
using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_ast;


struct ID {
  std::string value;
  Pos pos;
};

struct SourceFileHeader {
  AstSourceFileCase case_val = ::modules::bapel_compiler_ast::inherents::AstSourceFileCase::ast_base_file();
  ModuleID module_id;
  bool is_pub = false;
};

struct Imports {
  std::vector<ModuleID> ids;
  Pos pos;
};

struct Impls {
  std::vector<Filename> filenames;
  Pos pos;
};

struct Flags {
  std::vector<Filename> filenames;
  Pos pos;
};

template <typename T>
inline bapel::Vec<T> to_bpl_vec(bapel::Region* reg, const std::vector<T>& v) {
  bapel::Vec<T> out(reg);
  for (const auto& x : v) out.push(x);
  return out;
}

inline ID new_id(std::string value, Pos pos) {
  return ID{std::move(value), std::move(pos)};
}

inline Pos pos_from_token(::modules::bapel_core::String filename, antlr4::Token* token) {
  if (token == nullptr) return Pos{filename, 0, 0};
  int64_t line = static_cast<int64_t>(token->getLine());
  return Pos{filename, line, line};
}

inline Pos pos_from_context(::modules::bapel_core::String filename, antlr4::ParserRuleContext* ctx) {
  if (ctx == nullptr || ctx->getStart() == nullptr) return Pos{filename, 0, 0};
  int64_t start_line = static_cast<int64_t>(ctx->getStart()->getLine());
  int64_t stop_line = ctx->getStop() != nullptr ? static_cast<int64_t>(ctx->getStop()->getLine()) : start_line;
  return Pos{filename, start_line, stop_line};
}

inline Pos make_pos(const Pos& p1, const Pos& p2) {
  ::modules::bapel_core::String fn = !p1.filename.empty() ? p1.filename : p2.filename;
  int64_t start = p1.begin_line > 0 ? p1.begin_line : p2.begin_line;
  int64_t stop = p2.end_line > 0 ? p2.end_line : p1.end_line;
  return Pos{fn, start, stop};
}

inline int64_t parse_number(const std::string& arg) {
  int64_t val = 0;
  if (arg.rfind("0x", 0) == 0 || arg.rfind("0X", 0) == 0) {
    sscanf(arg.c_str(), "0x%" SCNx64, &val);
  } else {
    sscanf(arg.c_str(), "%" SCNd64, &val);
  }
  return val;
}

inline bool parse_float(const std::string& arg, int64_t& integer, int64_t& decimal) {
  size_t dot = arg.find('.');
  if (dot == std::string::npos) return false;
  integer = parse_number(arg.substr(0, dot));
  decimal = parse_number(arg.substr(dot + 1));
  return true;
}

inline IrLiteral new_number_literal(const Pos& pos, const std::string& text) {
  if (text.find('.') != std::string::npos) {
    int64_t integer = 0, decimal = 0;
    parse_float(text, integer, decimal);
    return IrLiteral::mk_float_lit(FloatLit{integer, decimal});
  }
  int64_t val = parse_number(text);
  return IrLiteral::mk_int_lit(val);
}

inline IrLiteral parse_rune_literal(bapel::Region* reg, const Pos& pos, std::string text) {
  if (text.size() >= 2 && text.front() == '\'' && text.back() == '\'') {
    text = text.substr(1, text.size() - 2);
  }
  return IrLiteral::mk_rune_lit(reg->copy_string(text));
}

inline IrLiteral parse_string_literal(bapel::Region* reg, const Pos& pos, std::string text) {
  if (text.size() >= 2 && text.front() == '"' && text.back() == '"') {
    text = text.substr(1, text.size() - 2);
  } else if (text.size() >= 2 && text.front() == '`' && text.back() == '`') {
    text = text.substr(1, text.size() - 2);
  }
  return IrLiteral::mk_str_lit(reg->copy_string(text));
}

inline AstExpr call(bapel::Region* reg, Pos pos, AstExpr id, const std::vector<IrType>& types, std::vector<AstExpr> args) {
  AstExpr expr = std::move(id);
  for (const auto& typ : types) {
    expr = ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_type(reg, std::move(expr), typ, pos);
  }
  if (args.empty()) {
    return expr;
  }
  if (args.size() == 1) {
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_term(reg, std::move(expr), std::move(args[0]), pos);
  }
  return ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_term(reg, std::move(expr), ::modules::bapel_compiler_ast::inherents::AstExpr::new_tuple(to_bpl_vec(reg, args), pos), pos);
}

struct LambdaArgOpt {
  String id;
  ::modules::bapel_core::Optional<IrType> typ;
};

inline AstExpr lambda_dsl_opt(bapel::Region* reg, Pos pos, const std::vector<TypeParam<IrType>>& tvars, const std::vector<Capture>& captures, const std::vector<LambdaArgOpt>& args, AstExpr body, size_t tvar_idx = 0, size_t arg_idx = 0) {
  if (tvar_idx < tvars.size()) {
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_type_abs(reg, tvars[tvar_idx], lambda_dsl_opt(reg, pos, tvars, captures, args, std::move(body), tvar_idx + 1, arg_idx), pos);
  }
  if (arg_idx < args.size()) {
    auto caps_vec = (arg_idx == 0) ? to_bpl_vec(reg, captures) : ::modules::bapel_collections::Vec<Capture>(reg);
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_lambda(reg, args[arg_idx].id, args[arg_idx].typ, lambda_dsl_opt(reg, pos, tvars, captures, args, std::move(body), tvar_idx, arg_idx + 1), std::move(caps_vec), arg_idx > 0, pos);
  }
  return body;
}

inline AstExpr lambda_dsl(bapel::Region* reg, Pos pos, const std::vector<TypeParam<IrType>>& tvars, const std::vector<Capture>& captures, const std::vector<FunctionArg>& args, AstExpr body, size_t tvar_idx = 0, size_t arg_idx = 0) {
  if (tvar_idx < tvars.size()) {
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_type_abs(reg, tvars[tvar_idx], lambda_dsl(reg, pos, tvars, captures, args, std::move(body), tvar_idx + 1, arg_idx), pos);
  }
  if (arg_idx < args.size()) {
    auto caps_vec = (arg_idx == 0) ? to_bpl_vec(reg, captures) : ::modules::bapel_collections::Vec<Capture>(reg);
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_lambda(reg, args[arg_idx].id, ::modules::bapel_core::Optional<IrType>(std::in_place_index<1>, args[arg_idx].typ), lambda_dsl(reg, pos, tvars, captures, args, std::move(body), tvar_idx, arg_idx + 1), std::move(caps_vec), arg_idx > 0, pos);
  }
  return body;
}

inline AstExpr new_bin_op_expr(bapel::Region* reg, AstExpr op_expr, const std::vector<IrType>& type_args, AstExpr t1, AstExpr t2) {
  Pos pos = make_pos(t1.pos, t2.pos);
  std::vector<AstExpr> args;
  args.push_back(std::move(t1));
  args.push_back(std::move(t2));
  return call(reg, pos, std::move(op_expr), type_args, std::move(args));
}

inline AstExpr new_unary_op_expr(bapel::Region* reg, AstExpr op_expr, const std::vector<IrType>& type_args, AstExpr operand) {
  Pos pos = make_pos(op_expr.pos, operand.pos);
  if (op_expr.data.index() == 14 && std::get<14>(op_expr.data).view() == "-") {
    std::vector<AstExpr> args;
    args.push_back(::modules::bapel_compiler_ast::inherents::AstExpr::new_const(IrLiteral::mk_int_lit(0), pos));
    args.push_back(std::move(operand));
    return call(reg, pos, std::move(op_expr), type_args, std::move(args));
  }
  std::vector<AstExpr> args;
  args.push_back(std::move(operand));
  return call(reg, pos, std::move(op_expr), type_args, std::move(args));
}

class AstBuilder : public bapelBaseVisitor {
public:
  explicit AstBuilder(std::string filename, bapel::Region* reg = bapel::global_ctx().region)
      : filename_(reg->copy_string(filename)), reg_(reg) {}

  AstSourceFile make_source_file(SourceFileHeader header,
                                   bapelParser::ImportsSectionContext* imp_ctx,
                                   bapelParser::ImplsSectionContext* impl_ctx,
                                   bapelParser::FlagsSectionContext* flag_ctx,
                                   bapelParser::SourcesContext* src_ctx) {
    Imports imp;
    if (imp_ctx) imp = imp_ctx->accept(this).as<Imports>();
    Impls im;
    if (impl_ctx) im = impl_ctx->accept(this).as<Impls>();
    Flags fl;
    if (flag_ctx) fl = flag_ctx->accept(this).as<Flags>();
    std::vector<AstSource> body;
    if (src_ctx) body = src_ctx->accept(this).as<std::vector<AstSource>>();
    return AstSourceFile{
        .case_val = header.case_val,
        .is_pub = header.is_pub,
        .module_id = std::move(header.module_id),
        .filename = Filename{::modules::bapel_core::String(""), Pos{}},
        .file_imports = to_bpl_vec(reg_, imp.ids),
        .imports_pos = imp.pos,
        .file_impls = to_bpl_vec(reg_, im.filenames),
        .impls_pos = im.pos,
        .file_flags = to_bpl_vec(reg_, fl.filenames),
        .flags_pos = fl.pos,
        .body = to_bpl_vec(reg_, body),
    };
  }

  antlrcpp::Any visitBaseSourceFile(bapelParser::BaseSourceFileContext *ctx) override {
    auto header = ctx->moduleHeader()->accept(this).as<SourceFileHeader>();
    return make_source_file(std::move(header), ctx->importsSection(), ctx->implsSection(), ctx->flagsSection(), ctx->sources());
  }

  antlrcpp::Any visitImplSourceFile(bapelParser::ImplSourceFileContext *ctx) override {
    auto header = ctx->implementsHeader()->accept(this).as<SourceFileHeader>();
    return make_source_file(std::move(header), ctx->importsSection(), ctx->implsSection(), ctx->flagsSection(), ctx->sources());
  }

  antlrcpp::Any visitModuleHeader(bapelParser::ModuleHeaderContext *ctx) override {
    ModuleID mid = ctx->moduleID()->accept(this).as<ModuleID>();
    return SourceFileHeader{
        ::modules::bapel_compiler_ast::inherents::AstSourceFileCase::ast_base_file(),
        std::move(mid),
        ctx->PUB() != nullptr,
    };
  }

  antlrcpp::Any visitImplementsHeader(bapelParser::ImplementsHeaderContext *ctx) override {
    ModuleID mid = ctx->moduleID()->accept(this).as<ModuleID>();
    return SourceFileHeader{
        ::modules::bapel_compiler_ast::inherents::AstSourceFileCase::ast_impl_file(),
        std::move(mid),
        false,
    };
  }

  antlrcpp::Any visitImportsSection(bapelParser::ImportsSectionContext *ctx) override {
    std::vector<ModuleID> ids;
    for (auto* mid : ctx->moduleID()) {
      ids.push_back(mid->accept(this).as<ModuleID>());
    }
    Imports imp;
    imp.ids = std::move(ids);
    imp.pos = pos_from_context(filename_, ctx);
    return imp;
  }

  antlrcpp::Any visitImplsSection(bapelParser::ImplsSectionContext *ctx) override {
    std::vector<Filename> fns;
    for (auto* fn : ctx->filename()) {
      fns.push_back(fn->accept(this).as<Filename>());
    }
    Impls im;
    im.filenames = std::move(fns);
    im.pos = pos_from_context(filename_, ctx);
    return im;
  }

  antlrcpp::Any visitFlagsSection(bapelParser::FlagsSectionContext *ctx) override {
    std::vector<Filename> fns;
    for (auto* fn : ctx->filename()) {
      fns.push_back(fn->accept(this).as<Filename>());
    }
    Flags fl;
    fl.filenames = std::move(fns);
    fl.pos = pos_from_context(filename_, ctx);
    return fl;
  }

  antlrcpp::Any visitModuleID(bapelParser::ModuleIDContext *ctx) override {
    std::string name;
    bool first = true;
    for (auto* child : ctx->children) {
      std::string text = child->getText();
      if (text == ".") continue;
      if (!first) name += ".";
      first = false;
      name += text;
    }
    return ModuleID{reg_->copy_string(name), pos_from_context(filename_, ctx)};
  }

  antlrcpp::Any visitFilename(bapelParser::FilenameContext *ctx) override {
    std::string text = ctx->STRING_LITERAL()->getText();
    if (text.size() >= 2 && text.front() == '"' && text.back() == '"') {
      text = text.substr(1, text.size() - 2);
    }
    return Filename{reg_->copy_string(text), pos_from_context(filename_, ctx)};
  }

  void collect_sources(const std::vector<bapelParser::SourceContext*>& src_ctxs,
                       std::vector<AstSource>& out) {
    for (auto* src : src_ctxs) {
      if (src->scopeBlock()) {
        auto* sb = src->scopeBlock();
        std::vector<TypeParam<IrType>> scope_tvars = sb->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
        std::vector<FunctionArg> scope_args;
        if (sb->functionArgs()) {
          scope_args = sb->functionArgs()->accept(this).as<std::vector<FunctionArg>>();
        }
        std::vector<AstSource> inner;
        collect_sources(sb->source(), inner);
        for (auto& item : inner) {
          if (item.index() == 0) {
            auto& decl = std::get<0>(item);
            if (decl.data.index() == 1) {
              // alias_decl: prepend scope_tvars to kind and lambda-wrap typ
              auto& ad = std::get<1>(decl.data);
              for (int i = static_cast<int>(scope_tvars.size()) - 1; i >= 0; --i) {
                ad.kind = ::modules::bapel_compiler_ir::inherents::IrKind::new_arrow(
                    reg_, scope_tvars[i].kind, std::move(ad.kind));
              }
              auto tv = to_bpl_vec(reg_, scope_tvars);
              ad.typ = ::modules::bapel_compiler_ir::inherents::IrType::mk_lambda_vars(
                  reg_, &tv, std::move(ad.typ));
            } else if (decl.data.index() == 2) {
              // name_decl: prepend scope_tvars to kind
              auto& nd = std::get<2>(decl.data);
              for (int i = static_cast<int>(scope_tvars.size()) - 1; i >= 0; --i) {
                nd.kind = ::modules::bapel_compiler_ir::inherents::IrKind::new_arrow(
                    reg_, scope_tvars[i].kind, std::move(nd.kind));
              }
            }
          } else if (item.index() == 1) {
            auto& fn = std::get<1>(item);
            bapel::Vec<TypeParam<IrType>> tps = to_bpl_vec(reg_, scope_tvars);
            for (int64_t i = 0; i < fn.type_params.size(); ++i) tps.push(fn.type_params.at(i));
            fn.type_params = tps;
            if (!scope_args.empty()) {
              bapel::Vec<FunctionArg> args = to_bpl_vec(reg_, scope_args);
              for (int64_t i = 0; i < fn.args.size(); ++i) args.push(fn.args.at(i));
              fn.args = args;
            }
          } else if (item.index() == 3) {
            auto& impl = std::get<3>(item);
            bapel::Vec<TypeParam<IrType>> tps = to_bpl_vec(reg_, scope_tvars);
            for (int64_t i = 0; i < impl.type_params.size(); ++i) tps.push(impl.type_params.at(i));
            impl.type_params = tps;
            if (!scope_args.empty()) {
              for (int64_t mi = 0; mi < impl.methods.size(); ++mi) {
                auto& m = impl.methods.at(mi);
                bapel::Vec<FunctionArg> args = to_bpl_vec(reg_, scope_args);
                for (int64_t i = 0; i < m.args.size(); ++i) args.push(m.args.at(i));
                m.args = args;
              }
            }
          }
          out.push_back(std::move(item));
        }
      } else if (src->externBlock()) {
        auto* eb = src->externBlock();
        for (auto* item : eb->externItem()) {
          if (item->declNoExport()) {
            AstSource s = item->declNoExport()->accept(this).as<AstSource>();
            if (s.index() == 0) {
              std::get<0>(s).is_extern = true;
            }
            out.push_back(std::move(s));
          } else if (item->FN()) {
            std::string id = item->id()->getText();
            std::vector<TypeParam<IrType>> tvars;
            if (item->typeAbstraction()) {
              tvars = item->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
            }
            std::vector<FunctionArg> args = item->functionArgs()->accept(this).as<std::vector<FunctionArg>>();
            IrType ret_type = item->type_()->accept(this).as<IrType>();
            IrType arg_type;
            if (args.empty()) {
              arg_type = ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(bapel::Vec<IrType>(reg_));
            } else if (args.size() == 1) {
              arg_type = args[0].typ;
            } else {
              bapel::Vec<IrType> elems(reg_);
              for (const auto& a : args) elems.push(a.typ);
              arg_type = ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(elems);
            }
            IrType fn_type = ::modules::bapel_compiler_ir::inherents::IrType::new_fun(reg_, arg_type, ret_type);
            if (!tvars.empty()) {
              bapel::Vec<TypeParam<IrType>> tps = to_bpl_vec(reg_, tvars);
              fn_type = ::modules::bapel_compiler_ir::inherents::IrType::mk_forall_vars(reg_, &tps, fn_type);
            }
            bool is_pub = (item->PUB() != nullptr);
            IrDecl decl = ::modules::bapel_compiler_ir::inherents::IrDecl::new_term(
                reg_->copy_string(id), fn_type, is_pub, pos_from_context(filename_, item));
            decl.is_extern = true;
            out.push_back(::modules::bapel_compiler_ast::inherents::AstSource::ast_decl_source(std::move(decl)));
          } else if (item->traitDecl()) {
            AstTrait trait = item->traitDecl()->accept(this).as<AstTrait>();
            trait.export_flag = (item->PUB() != nullptr);
            trait.is_extern = true;
            out.push_back(::modules::bapel_compiler_ast::inherents::AstSource::ast_trait_source(std::move(trait)));
          } else if (item->externImplBlock()) {
            out.push_back(item->externImplBlock()->accept(this).as<AstSource>());
          }
        }
      } else {
        out.push_back(src->accept(this).as<AstSource>());
      }
    }
  }

  antlrcpp::Any visitSources(bapelParser::SourcesContext *ctx) override {
    std::vector<AstSource> sources;
    collect_sources(ctx->source(), sources);
    return sources;
  }

  antlrcpp::Any visitSource(bapelParser::SourceContext *ctx) override {
    if (ctx->declNoExport()) {
      return ctx->declNoExport()->accept(this).as<AstSource>();
    }
    if (ctx->functionNoExport()) {
      AstSource fn_src = ctx->functionNoExport()->accept(this).as<AstSource>();
      if (ctx->getStart()->getText() == "pub" && fn_src.index() == 1) {
        std::get<1>(fn_src).export_flag = true;
      }
      return fn_src;
    }
    if (ctx->traitDecl()) {
      AstTrait trait = ctx->traitDecl()->accept(this).as<AstTrait>();
      if (ctx->getStart()->getText() == "pub") {
        trait.export_flag = true;
      }
      return ::modules::bapel_compiler_ast::inherents::AstSource::ast_trait_source(std::move(trait));
    }
    if (ctx->implBlock()) {
      return ctx->implBlock()->accept(this).as<AstSource>();
    }
    return ::modules::bapel_compiler_ast::inherents::AstSource::ast_decl_source(IrDecl{});
  }

  antlrcpp::Any visitDeclNoExport(bapelParser::DeclNoExportContext *ctx) override {
    IrDecl decl;
    if (ctx->declNoTerm()) {
      decl = ctx->declNoTerm()->accept(this).as<IrDecl>();
    } else {
      decl = ctx->termDecl()->accept(this).as<IrDecl>();
      if (ctx->getStart()->getText() == "pub") {
        decl.export_flag = true;
      }
    }
    return ::modules::bapel_compiler_ast::inherents::AstSource::ast_decl_source(std::move(decl));
  }

  antlrcpp::Any visitFunctionNoExport(bapelParser::FunctionNoExportContext *ctx) override {
    ID id = ctx->id()->accept(this).as<ID>();
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    std::vector<FunctionArg> fun_args = ctx->functionArgs()->accept(this).as<std::vector<FunctionArg>>();
    IrType ret_type = ctx->type_()->accept(this).as<IrType>();
    AstExpr body = ctx->blockExpr()->accept(this).as<AstExpr>();

    AstFunction fn{
        .export_flag = false,
        .id = reg_->copy_string(id.value),
        .type_params = to_bpl_vec(reg_, tvars),
        .args = to_bpl_vec(reg_, fun_args),
        .ret_type = std::move(ret_type),
        .body = std::move(body),
        .pos = pos_from_context(filename_, ctx),
    };
    return ::modules::bapel_compiler_ast::inherents::AstSource::ast_fn_source(std::move(fn));
  }

  antlrcpp::Any visitFunctionArgs(bapelParser::FunctionArgsContext *ctx) override {
    std::vector<FunctionArg> args;
    for (auto* arg : ctx->arg()) {
      args.push_back(arg->accept(this).as<FunctionArg>());
    }
    return args;
  }

  antlrcpp::Any visitArg(bapelParser::ArgContext *ctx) override {
    std::string id_text = ctx->IDENTIFIER()->getText();
    IrType typ = ctx->type_()->accept(this).as<IrType>();
    return FunctionArg{reg_->copy_string(id_text), std::move(typ)};
  }

  antlrcpp::Any visitDecl(bapelParser::DeclContext *ctx) override {
    IrDecl decl = ctx->unexportedDecl()->accept(this).as<IrDecl>();
    if (ctx->getStart()->getText() == "pub") {
      decl.export_flag = true;
    }
    return decl;
  }

  antlrcpp::Any visitUnexportedDecl(bapelParser::UnexportedDeclContext *ctx) override {
    if (ctx->termDecl()) {
      return ctx->termDecl()->accept(this).as<IrDecl>();
    }
    return ctx->typeDecl()->accept(this).as<IrDecl>();
  }

  antlrcpp::Any visitDeclNoTerm(bapelParser::DeclNoTermContext *ctx) override {
    IrDecl decl = ctx->typeDecl()->accept(this).as<IrDecl>();
    if (ctx->getStart()->getText() == "pub") {
      decl.export_flag = true;
    }
    return decl;
  }

  antlrcpp::Any visitTermDecl(bapelParser::TermDeclContext *ctx) override {
    ID id = ctx->id()->accept(this).as<ID>();
    IrType typ = ctx->type_()->accept(this).as<IrType>();
    IrType qtyp = ::modules::bapel_compiler_ir::inherents::IrType::quantify(reg_, typ);
    qtyp.pos = typ.pos;
    IrDecl decl = ::modules::bapel_compiler_ir::inherents::IrDecl::new_term(reg_->copy_string(id.value), std::move(qtyp), false, Pos{});
    decl.pos = make_pos(id.pos, typ.pos);
    return decl;
  }

  antlrcpp::Any visitTypeDecl(bapelParser::TypeDeclContext *ctx) override {
    ID id = ctx->id()->accept(this).as<ID>();
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    IrKind kind = IrKind::mk_type_kind();
    for (int i = static_cast<int>(tvars.size()) - 1; i >= 0; --i) {
      kind = ::modules::bapel_compiler_ir::inherents::IrKind::new_arrow(reg_, tvars[i].kind, std::move(kind));
    }
    if (ctx->type_()) {
      IrType typ = ctx->type_()->accept(this).as<IrType>();
      auto tv = to_bpl_vec(reg_, tvars);
      IrDecl decl = ::modules::bapel_compiler_ir::inherents::IrDecl::new_alias(reg_->copy_string(id.value), kind, ::modules::bapel_compiler_ir::inherents::IrType::mk_lambda_vars(reg_, &tv, std::move(typ)), false);
      decl.pos = make_pos(id.pos, typ.pos);
      return decl;
    } else {
      IrDecl decl = ::modules::bapel_compiler_ir::inherents::IrDecl::new_name(reg_->copy_string(id.value), kind, false);
      decl.pos = id.pos;
      return decl;
    }
  }

  antlrcpp::Any visitTypeAbstraction(bapelParser::TypeAbstractionContext *ctx) override {
    std::vector<TypeParam<IrType>> tvars;
    for (auto* tvar : ctx->boundedTvar()) {
      tvars.push_back(tvar->accept(this).as<TypeParam<IrType>>());
    }
    return tvars;
  }

  antlrcpp::Any visitBoundedTvar(bapelParser::BoundedTvarContext *ctx) override {
    TypeParam<IrType> tvar = ctx->tvar()->accept(this).as<TypeParam<IrType>>();
    if (ctx->traitBound()) {
      auto raw_bounds = ctx->traitBound()->accept(this).as<std::vector<IrType>>();
      for (auto& b : raw_bounds) {
        auto b_str = ::modules::bapel_compiler_ir::inherents::IrType::to_string(&b, reg_).view();
        if (b_str == "Region") {
          tvar.kind = IrKind::mk_region_kind();
        } else if (b_str == "Region -> Type") {
          tvar.kind = ::modules::bapel_compiler_ir::inherents::IrKind::new_arrow(
              reg_, IrKind::mk_region_kind(), IrKind::mk_type_kind());
        } else {
          tvar.bounds.push(std::move(b));
        }
      }
    }
    return tvar;
  }

  antlrcpp::Any visitTraitBound(bapelParser::TraitBoundContext *ctx) override {
    std::vector<IrType> bounds;
    for (auto* typ : ctx->type_()) {
      bounds.push_back(typ->accept(this).as<IrType>());
    }
    return bounds;
  }

  antlrcpp::Any visitTvar(bapelParser::TvarContext *ctx) override {
    std::string id_text = ctx->IDENTIFIER()->getText();
    return TypeParam<IrType>{reg_->copy_string(id_text), IrKind::mk_type_kind(), bapel::Vec<IrType>(reg_)};
  }

  antlrcpp::Any visitType_(bapelParser::Type_Context *ctx) override {
    return ctx->forallType()->accept(this);
  }

  antlrcpp::Any visitForallType(bapelParser::ForallTypeContext *ctx) override {
    if (ctx->typeAbstraction()) {
      std::vector<TypeParam<IrType>> tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
      IrType sub_type = ctx->functionType()->accept(this).as<IrType>();
      auto tv = to_bpl_vec(reg_, tvars);
      IrType forall = ::modules::bapel_compiler_ir::inherents::IrType::mk_forall_vars(reg_, &tv, std::move(sub_type));
      forall.pos = pos_from_context(filename_, ctx);
      return forall;
    }
    return ctx->functionType()->accept(this);
  }

  antlrcpp::Any visitFunctionType(bapelParser::FunctionTypeContext *ctx) override {
    if (ctx->functionType()) {
      IrType arg = ctx->ptrType()->accept(this).as<IrType>();
      IrType ret = ctx->functionType()->accept(this).as<IrType>();
      Pos pos = make_pos(arg.pos, ret.pos);
      IrType typ = ::modules::bapel_compiler_ir::inherents::IrType::new_fun(reg_, std::move(arg), std::move(ret));
      typ.pos = pos;
      return typ;
    }
    return ctx->ptrType()->accept(this);
  }

  antlrcpp::Any visitAppType(bapelParser::AppTypeContext *ctx) override {
    if (ctx->appType()) {
      IrType fun = ctx->appType()->accept(this).as<IrType>();
      IrType arg = ctx->primaryType()->accept(this).as<IrType>();
      Pos pos = make_pos(fun.pos, arg.pos);
      IrType typ = ::modules::bapel_compiler_ir::inherents::IrType::new_app(reg_, std::move(fun), std::move(arg));
      typ.pos = pos;
      return typ;
    }
    return ctx->primaryType()->accept(this);
  }

  antlrcpp::Any visitPtrType(bapelParser::PtrTypeContext *ctx) override {
    if (ctx->AMP()) {
      ID id = new_id("Ptr", pos_from_token(filename_, ctx->AMP()->getSymbol()));
      IrType name_typ = ::modules::bapel_compiler_ir::inherents::IrType::new_name(reg_->copy_string(id.value));
      name_typ.pos = id.pos;
      IrType typ = ctx->ptrType()->accept(this).as<IrType>();
      Pos pos = make_pos(id.pos, typ.pos);
      IrType res = ::modules::bapel_compiler_ir::inherents::IrType::new_app(reg_, std::move(name_typ), std::move(typ));
      res.pos = pos;
      return res;
    }
    return ctx->appType()->accept(this);
  }

  antlrcpp::Any visitPrimaryType(bapelParser::PrimaryTypeContext *ctx) override {
    if (ctx->arrayType()) return ctx->arrayType()->accept(this);
    if (ctx->structType()) return ctx->structType()->accept(this);
    if (ctx->tupleType()) return ctx->tupleType()->accept(this);
    if (ctx->variantType()) return ctx->variantType()->accept(this);
    if (ctx->regionPtrType()) return ctx->regionPtrType()->accept(this);
    if (ctx->SINGLE_QUOTE()) {
      antlr4::Token* id_token = ctx->IDENTIFIER()->getSymbol();
      ID id = new_id(id_token->getText(), pos_from_token(filename_, id_token));
      IrType typ = ::modules::bapel_compiler_ir::inherents::IrType::new_var(reg_->copy_string(id.value));
      typ.pos = id.pos;
      return typ;
    }
    if (ctx->id()) {
      ID id = ctx->id()->accept(this).as<ID>();
      IrType typ = ::modules::bapel_compiler_ir::inherents::IrType::new_name(reg_->copy_string(id.value));
      typ.pos = id.pos;
      return typ;
    }
    return IrType{};
  }

  antlrcpp::Any visitRegionPtrType(bapelParser::RegionPtrTypeContext *ctx) override {
    Pos pos = pos_from_context(filename_, ctx);
    auto ids = ctx->IDENTIFIER();
    std::string reg_name = ids[0]->getText();
    std::string ptr_kind = ids[1]->getText();
    if (!ctx->SINGLE_QUOTE() && ptr_kind != "Ptr" && ptr_kind != "MutPtr") {
      IrType res = ::modules::bapel_compiler_ir::inherents::IrType::new_name(reg_->copy_string(reg_name + "." + ptr_kind));
      res.pos = pos;
      return res;
    }
    IrType reg_type = ctx->SINGLE_QUOTE() ? ::modules::bapel_compiler_ir::inherents::IrType::new_var(reg_->copy_string(reg_name)) : ::modules::bapel_compiler_ir::inherents::IrType::new_name(reg_->copy_string(reg_name));
    reg_type.pos = pos;
    std::string ctor_name = (ptr_kind == "MutPtr") ? "RegionMutPtr" : "RegionPtr";
    IrType ctor_type = ::modules::bapel_compiler_ir::inherents::IrType::new_name(reg_->copy_string(ctor_name));
    ctor_type.pos = pos;
    IrType res = ::modules::bapel_compiler_ir::inherents::IrType::new_app(reg_, std::move(ctor_type), std::move(reg_type));
    res.pos = pos;
    return res;
  }

  antlrcpp::Any visitArrayType(bapelParser::ArrayTypeContext *ctx) override {
    IrType elem_type = ctx->type_()->accept(this).as<IrType>();
    int64_t length = LLONG_MAX;
    if (ctx->INT_LITERAL()) {
      length = parse_number(ctx->INT_LITERAL()->getText());
      if (ctx->MINUS()) {
        length = -length;
      }
    }
    IrType typ = ::modules::bapel_compiler_ir::inherents::IrType::new_array(reg_, std::move(elem_type), length);
    typ.pos = pos_from_context(filename_, ctx);
    return typ;
  }

  antlrcpp::Any visitStructType(bapelParser::StructTypeContext *ctx) override {
    std::vector<NamedType<IrType>> fields;
    if (ctx->fields()) {
      fields = ctx->fields()->accept(this).as<std::vector<NamedType<IrType>>>();
    }
    IrType typ = ::modules::bapel_compiler_ir::inherents::IrType::new_struct(to_bpl_vec(reg_, fields));
    typ.pos = pos_from_context(filename_, ctx);
    return typ;
  }

  antlrcpp::Any visitFields(bapelParser::FieldsContext *ctx) override {
    std::vector<NamedType<IrType>> fields;
    for (auto* field : ctx->field()) {
      fields.push_back(field->accept(this).as<NamedType<IrType>>());
    }
    return fields;
  }

  antlrcpp::Any visitField(bapelParser::FieldContext *ctx) override {
    ID id = ctx->id()->accept(this).as<ID>();
    IrType typ = ctx->type_()->accept(this).as<IrType>();
    return NamedType<IrType>{reg_->copy_string(id.value), ::RegionHandle::alloc<IrType>(reg_, std::move(typ))};
  }

  antlrcpp::Any visitTupleType(bapelParser::TupleTypeContext *ctx) override {
    std::vector<IrType> elems;
    for (auto* typ : ctx->type_()) {
      elems.push_back(typ->accept(this).as<IrType>());
    }
    if (elems.size() == 1) {
      return std::move(elems[0]);
    }
    IrType typ = ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(to_bpl_vec(reg_, elems));
    typ.pos = pos_from_context(filename_, ctx);
    return typ;
  }

  antlrcpp::Any visitVariantType(bapelParser::VariantTypeContext *ctx) override {
    std::vector<NamedType<IrType>> tags;
    if (ctx->tags()) {
      tags = ctx->tags()->accept(this).as<std::vector<NamedType<IrType>>>();
    }
    IrType typ = ::modules::bapel_compiler_ir::inherents::IrType::new_variant(to_bpl_vec(reg_, tags));
    typ.pos = pos_from_context(filename_, ctx);
    return typ;
  }

  antlrcpp::Any visitTags(bapelParser::TagsContext *ctx) override {
    std::vector<NamedType<IrType>> tags;
    for (auto* tag : ctx->tag()) {
      tags.push_back(tag->accept(this).as<NamedType<IrType>>());
    }
    return tags;
  }

  antlrcpp::Any visitTag(bapelParser::TagContext *ctx) override {
    ID id = ctx->id()->accept(this).as<ID>();
    IrType typ = ctx->type_()
        ? ctx->type_()->accept(this).as<IrType>()
        : ::modules::bapel_compiler_ir::inherents::IrType::new_unit();
    return NamedType<IrType>{reg_->copy_string(id.value), ::RegionHandle::alloc<IrType>(reg_, std::move(typ))};
  }

  antlrcpp::Any visitExpression(bapelParser::ExpressionContext *ctx) override {
    if (ctx->expressionWithoutBlock()) {
      return ctx->expressionWithoutBlock()->accept(this);
    }
    return ctx->expressionWithBlock()->accept(this);
  }

  antlrcpp::Any visitExpressionWithoutBlock(bapelParser::ExpressionWithoutBlockContext *ctx) override {
    if (ctx->assignTerm()) return ctx->assignTerm()->accept(this);
    if (ctx->operatorExpr()) return ctx->operatorExpr()->accept(this);
    if (ctx->returnTerm()) return ctx->returnTerm()->accept(this);
    if (ctx->breakTerm()) return ctx->breakTerm()->accept(this);
    return ctx->continueTerm()->accept(this);
  }

  antlrcpp::Any visitExpressionWithBlock(bapelParser::ExpressionWithBlockContext *ctx) override {
    if (ctx->blockExpr()) return ctx->blockExpr()->accept(this);
    if (ctx->ifTerm()) return ctx->ifTerm()->accept(this);
    if (ctx->forTerm()) return ctx->forTerm()->accept(this);
    if (ctx->lambdaTerm()) return ctx->lambdaTerm()->accept(this);
    if (ctx->matchTerm()) return ctx->matchTerm()->accept(this);
    return ctx->regionTerm()->accept(this);
  }

  antlrcpp::Any visitAssignLhs(bapelParser::AssignLhsContext *ctx) override {
    if (ctx->tupleExpr()) {
      return ctx->tupleExpr()->accept(this);
    }
    Pos pos = pos_from_context(filename_, ctx);
    AstExpr base;
    if (ctx->id()) {
      ID id = ctx->id()->accept(this).as<ID>();
      base = ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string(id.value), id.pos);
    } else {
      AstExpr inner = ctx->primaryExpr()->accept(this).as<AstExpr>();
      base = ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_term(reg_, ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string("Ptr::get"), pos), std::move(inner), pos);
    }
    // Apply any `.field` / `.0` projections in source order.
    size_t child_count = ctx->children.size();
    for (size_t i = 0; i < child_count; ++i) {
      if (ctx->children[i]->getText() == "." && i + 1 < child_count) {
        std::string label = ctx->children[i + 1]->getText();
        base = ::modules::bapel_compiler_ast::inherents::AstExpr::new_projection(reg_, std::move(base), reg_->copy_string(label), pos);
        ++i;
      }
    }
    return base;
  }

  antlrcpp::Any visitAssignTerm(bapelParser::AssignTermContext *ctx) override {
    AstExpr ret = ctx->assignLhs()->accept(this).as<AstExpr>();
    AstExpr arg = ctx->expression()->accept(this).as<AstExpr>();
    Pos pos = make_pos(arg.pos, ret.pos);
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_assign(reg_, std::move(arg), std::move(ret), pos);
  }

  antlrcpp::Any visitReturnTerm(bapelParser::ReturnTermContext *ctx) override {
    AstExpr expr = ctx->expressionWithoutBlock()->accept(this).as<AstExpr>();
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_return(reg_, std::move(expr), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitBreakTerm(bapelParser::BreakTermContext *ctx) override {
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_break(pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitContinueTerm(bapelParser::ContinueTermContext *ctx) override {
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_continue(pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitIfTerm(bapelParser::IfTermContext *ctx) override {
    AstExpr condition = ctx->expressionWithoutBlock()->accept(this).as<AstExpr>();
    AstExpr then_branch = ctx->blockExpr(0)->accept(this).as<AstExpr>();
    Pos pos = pos_from_context(filename_, ctx);
    if (ctx->blockExpr().size() > 1) {
      AstExpr else_branch = ctx->blockExpr(1)->accept(this).as<AstExpr>();
      std::vector<AstExpr> args = {std::move(condition), std::move(then_branch), std::move(else_branch)};
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_term(reg_, ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string("ifelse"), pos), ::modules::bapel_compiler_ast::inherents::AstExpr::new_tuple(to_bpl_vec(reg_, args), pos), pos);
    } else if (ctx->ifTerm()) {
      AstExpr else_branch = ctx->ifTerm()->accept(this).as<AstExpr>();
      std::vector<AstExpr> args = {std::move(condition), std::move(then_branch), std::move(else_branch)};
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_term(reg_, ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string("ifelse"), pos), ::modules::bapel_compiler_ast::inherents::AstExpr::new_tuple(to_bpl_vec(reg_, args), pos), pos);
    }
    std::vector<AstExpr> unit_elems;
    std::vector<AstExpr> else_terms = {::modules::bapel_compiler_ast::inherents::AstExpr::new_tuple(to_bpl_vec(reg_, unit_elems), pos)};
    AstExpr else_branch = ::modules::bapel_compiler_ast::inherents::AstExpr::new_block(to_bpl_vec(reg_, else_terms), pos);
    std::vector<AstExpr> args = {std::move(condition), std::move(then_branch), std::move(else_branch)};
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_term(reg_, ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string("ifelse"), pos), ::modules::bapel_compiler_ast::inherents::AstExpr::new_tuple(to_bpl_vec(reg_, args), pos), pos);
  }

  antlrcpp::Any visitForCondTerm(bapelParser::ForCondTermContext *ctx) override {
    AstExpr body = ctx->blockExpr()->accept(this).as<AstExpr>();
    if (ctx->expressionWithoutBlock()) {
      AstExpr condition = ctx->expressionWithoutBlock()->accept(this).as<AstExpr>();
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_for(reg_, std::move(condition), std::move(body), pos_from_context(filename_, ctx));
    }
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_for_infinite(reg_, std::move(body), pos_from_context(filename_, ctx));
  }

  AstPattern build_pattern(bapelParser::PatternContext* pat) {
    if (pat->IDENTIFIER()) {
      return ::modules::bapel_compiler_ast::inherents::AstPattern::new_var(
          reg_->copy_string(pat->IDENTIFIER()->getText()), pat->AMP() != nullptr);
    }
    if (pat->LBRACE()) {
      std::vector<AstStructPatField<AstPattern>> fields;
      for (auto* sf : pat->structPatField()) {
        std::string fname = sf->IDENTIFIER()->getText();
        AstPattern fpat = sf->pattern()
            ? build_pattern(sf->pattern())
            : ::modules::bapel_compiler_ast::inherents::AstPattern::new_var(
                  reg_->copy_string(fname), sf->AMP() != nullptr);
        fields.push_back(AstStructPatField<AstPattern>{
            .field = reg_->copy_string(fname),
            .pat = std::move(fpat),
        });
      }
      return ::modules::bapel_compiler_ast::inherents::AstPattern::new_struct(
          to_bpl_vec(reg_, fields));
    }
    std::vector<AstPattern> elems;
    for (auto* sub : pat->pattern()) {
      elems.push_back(build_pattern(sub));
    }
    return ::modules::bapel_compiler_ast::inherents::AstPattern::new_tuple(
        to_bpl_vec(reg_, elems));
  }

  antlrcpp::Any visitForInTerm(bapelParser::ForInTermContext *ctx) override {
    AstPattern pat = build_pattern(ctx->pattern());
    AstExpr iter = ctx->expressionWithoutBlock()->accept(this).as<AstExpr>();
    AstExpr body = ctx->blockExpr()->accept(this).as<AstExpr>();
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_for_in(
        reg_, std::move(pat), std::move(iter), std::move(body), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitLambdaTerm(bapelParser::LambdaTermContext *ctx) override {
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    std::vector<Capture> captures;
    if (ctx->captureList()) {
      for (auto* item : ctx->captureList()->captureItem()) {
        Capture c;
        c.var = reg_->copy_string(item->IDENTIFIER()->getText());
        c.by_ref = (item->AMP() != nullptr);
        captures.push_back(std::move(c));
      }
    }
    std::vector<LambdaArgOpt> lam_args;
    for (auto* a : ctx->lambdaArgs()->lambdaArg()) {
      String id = reg_->copy_string(a->IDENTIFIER()->getText());
      ::modules::bapel_core::Optional<IrType> typ =
          a->type_()
              ? ::modules::bapel_core::inherents::Optional<IrType>::some(a->type_()->accept(this).as<IrType>())
              : ::modules::bapel_core::inherents::Optional<IrType>::none();
      lam_args.push_back(LambdaArgOpt{std::move(id), std::move(typ)});
    }
    if (lam_args.empty()) {
      lam_args.push_back(LambdaArgOpt{
          reg_->copy_string("_"),
          ::modules::bapel_core::inherents::Optional<IrType>::some(
              ::modules::bapel_compiler_ir::inherents::IrType::new_unit())});
    }
    AstExpr body = ctx->blockExpr()->accept(this).as<AstExpr>();
    return lambda_dsl_opt(reg_, pos_from_context(filename_, ctx), tvars, captures, lam_args, std::move(body));
  }

  antlrcpp::Any visitMatchExprTerm(bapelParser::MatchExprTermContext *ctx) override {
    AstExpr expr = ctx->expression()->accept(this).as<AstExpr>();
    std::vector<AstMatchArm<AstExpr>> arms = ctx->matchArms()->accept(this).as<std::vector<AstMatchArm<AstExpr>>>();
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_match(reg_, std::move(expr), to_bpl_vec(reg_, arms), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitMatchCondTerm(bapelParser::MatchCondTermContext *ctx) override {
    std::vector<AstCondMatchArm<AstExpr>> arms;
    for (auto* arm : ctx->condMatchArms()->condMatchArm()) {
      AstExpr cond = arm->expression(0)->accept(this).as<AstExpr>();
      AstExpr body = arm->expression(1)->accept(this).as<AstExpr>();
      arms.push_back(AstCondMatchArm<AstExpr>{
          .cond = ::RegionHandle::alloc<AstExpr>(reg_, std::move(cond)),
          .body = ::RegionHandle::alloc<AstExpr>(reg_, std::move(body)),
      });
    }
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_cond_match(
        to_bpl_vec(reg_, arms), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitMatchArms(bapelParser::MatchArmsContext *ctx) override {
    std::vector<AstMatchArm<AstExpr>> arms;
    for (auto* arm : ctx->matchArm()) {
      arms.push_back(arm->accept(this).as<AstMatchArm<AstExpr>>());
    }
    return arms;
  }

  antlrcpp::Any visitMatchArm(bapelParser::MatchArmContext *ctx) override {
    AstExpr body = ctx->expression()->accept(this).as<AstExpr>();
    ID tag = ctx->id()->accept(this).as<ID>();
    std::string tag_str = std::move(tag.value);
    AstPattern pat = ctx->pattern()
        ? build_pattern(ctx->pattern())
        : ::modules::bapel_compiler_ast::inherents::AstPattern::new_var(
              reg_->copy_string(tag_str == "_" ? "" : "_"), false);
    return AstMatchArm<AstExpr>{
        .tag = reg_->copy_string(tag_str),
        .pat = std::move(pat),
        .body = ::RegionHandle::alloc<AstExpr>(reg_, std::move(body)),
        .index = ::modules::bapel_core::inherents::Optional<int64_t>::none(),
    };
  }

  antlrcpp::Any visitLexicalRegionTerm(bapelParser::LexicalRegionTermContext *ctx) override {
    auto ids = ctx->IDENTIFIER();
    std::string name = ids[0]->getText();
    std::string parent = ids[1]->getText();
    AstExpr body = ctx->blockExpr()->accept(this).as<AstExpr>();
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_region(reg_, reg_->copy_string(name), reg_->copy_string(parent), std::move(body), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitSyncRegionTerm(bapelParser::SyncRegionTermContext *ctx) override {
    Pos pos = pos_from_context(filename_, ctx);
    auto ids = ctx->IDENTIFIER();
    std::string name = ids[0]->getText();
    std::string parent = ids[1]->getText();
    std::vector<Capture> captures;
    if (ctx->captureList()) {
      for (auto* item : ctx->captureList()->captureItem()) {
        Capture c;
        c.var = reg_->copy_string(item->IDENTIFIER()->getText());
        c.by_ref = (item->AMP() != nullptr);
        captures.push_back(std::move(c));
      }
    }
    AstExpr body = ctx->blockExpr()->accept(this).as<AstExpr>();

    // Desugar `sync region name : parent [caps] { body }` to:
    //   sync_region_mk (parent, fn ['name: Region] [caps] (name: RegionHandle 'name) { body })
    TypeParam<IrType> rtp{reg_->copy_string(name), IrKind::mk_region_kind(), bapel::Vec<IrType>(reg_)};
    std::vector<TypeParam<IrType>> tvars = {rtp};
    IrType reg_handle_ty = ::modules::bapel_compiler_ir::inherents::IrType::new_app(
        reg_,
        ::modules::bapel_compiler_ir::inherents::IrType::new_name(reg_->copy_string("RegionHandle")),
        ::modules::bapel_compiler_ir::inherents::IrType::new_var(reg_->copy_string(name)));
    FunctionArg arg{reg_->copy_string(name), reg_handle_ty};
    std::vector<FunctionArg> fun_args = {arg};
    AstExpr init_lam = lambda_dsl(reg_, pos, tvars, captures, fun_args, std::move(body));

    AstExpr mk_fn = ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(
        reg_->copy_string("SyncRegion::mk"), pos);
    AstExpr parent_expr = ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(
        reg_->copy_string(parent), pos);
    std::vector<AstExpr> call_args;
    call_args.push_back(std::move(parent_expr));
    call_args.push_back(std::move(init_lam));
    return call(reg_, pos, std::move(mk_fn), {}, std::move(call_args));
  }

  antlrcpp::Any visitBlockExpr(bapelParser::BlockExprContext *ctx) override {
    std::vector<AstExpr> exprs = ctx->blockStatements()->accept(this).as<std::vector<AstExpr>>();
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_block(to_bpl_vec(reg_, exprs), pos_from_context(filename_, ctx));
  }

  AstExpr build_format_expr(AstExpr writer, std::string_view fmt, Pos pos) {
    using FmtPart = ::modules::bapel_compiler_ast::AstFmtPart<AstExpr>;
    ::modules::bapel_collections::Vec<FmtPart> parts(reg_);
    std::string lit_buf;
    auto flush_lit = [&]() {
      if (!lit_buf.empty()) {
        parts.push(FmtPart::mk_fmt_lit(reg_->copy_string(lit_buf)));
        lit_buf.clear();
      }
    };
    size_t i = 0;
    size_t n = fmt.size();
    while (i < n) {
      if (fmt[i] == '{') {
        if (i + 1 < n && fmt[i + 1] == '{') {
          lit_buf.push_back('{');
          i += 2;
          continue;
        }
        flush_lit();
        size_t start = i + 1;
        size_t j = start;
        int depth = 1;
        int paren = 0;
        int bracket = 0;
        bool in_str = false;
        bool in_char = false;
        size_t colon_pos = std::string_view::npos;
        while (j < n && depth > 0) {
          char c = fmt[j];
          if (in_str) {
            if (c == '\\' && j + 1 < n) { j += 2; continue; }
            if (c == '"') in_str = false;
          } else if (in_char) {
            if (c == '\\' && j + 1 < n) { j += 2; continue; }
            if (c == '\'') in_char = false;
          } else {
            if (c == '"') in_str = true;
            else if (c == '\'') in_char = true;
            else if (c == '(') ++paren;
            else if (c == ')') --paren;
            else if (c == '[') ++bracket;
            else if (c == ']') --bracket;
            else if (c == '{') ++depth;
            else if (c == '}') {
              --depth;
              if (depth == 0) break;
            } else if (c == ':' && depth == 1 && paren == 0 && bracket == 0 &&
                       colon_pos == std::string_view::npos) {
              if (j + 1 < n && fmt[j + 1] == ':') {
                j += 2;
                continue;
              }
              colon_pos = j;
            }
          }
          ++j;
        }
        if (depth != 0) {
          throw std::runtime_error("unclosed '{' in format string");
        }
        std::string_view expr_sv = (colon_pos != std::string_view::npos)
            ? fmt.substr(start, colon_pos - start)
            : fmt.substr(start, j - start);
        std::string_view spec_sv = (colon_pos != std::string_view::npos)
            ? fmt.substr(colon_pos + 1, j - (colon_pos + 1))
            : std::string_view();
        std::string expr_str(expr_sv);
        antlr4::ANTLRInputStream input(expr_str);
        bapelLexer lexer(&input);
        antlr4::CommonTokenStream tokens(&lexer);
        bapelParser parser(&tokens);
        lexer.removeErrorListeners();
        parser.removeErrorListeners();
        auto* expr_ctx = parser.expression();
        AstBuilder sub_builder(std::string(filename_.sv), reg_);
        AstExpr sub_expr = expr_ctx->accept(&sub_builder).as<AstExpr>();
        using FmtExprPayload = std::decay_t<decltype(std::declval<FmtPart>().as_fmt_expr())>;
        FmtExprPayload payload{};
        payload.expr = reg_->try_alloc<AstExpr>(std::move(sub_expr));
        payload.spec = reg_->copy_string(spec_sv);
        parts.push(FmtPart::mk_fmt_expr(std::move(payload)));
        i = j + 1;
      } else if (fmt[i] == '}') {
        if (i + 1 < n && fmt[i + 1] == '}') {
          lit_buf.push_back('}');
          i += 2;
          continue;
        }
        throw std::runtime_error("unmatched '}' in format string");
      } else {
        lit_buf.push_back(fmt[i]);
        ++i;
      }
    }
    flush_lit();
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_fmt(
        reg_, std::move(writer), std::move(parts), pos);
  }

  AstExpr build_format_string_expr(AstExpr reg_expr, std::string_view fmt, Pos pos) {
    using AstE = ::modules::bapel_compiler_ast::inherents::AstExpr;
    using AstP = ::modules::bapel_compiler_ast::inherents::AstPattern;
    std::string sb_name = "$fmt_sb";
    // let $fmt_sb = StringBuilder::mk reg_expr
    AstExpr sb_mk = AstE::new_app_term(
        reg_, AstE::new_var(reg_->copy_string("StringBuilder::mk"), pos), std::move(reg_expr), pos);
    AstExpr let_sb = AstE::new_let(
        reg_, AstP::new_var(reg_->copy_string(sb_name), false),
        ::modules::bapel_core::inherents::Optional<IrType>::none(), std::move(sb_mk), pos);
    // format (Ptr::mk $fmt_sb, fmt)
    AstExpr sb_ptr1 = AstE::new_app_term(
        reg_, AstE::new_var(reg_->copy_string("Ptr::mk"), pos),
        AstE::new_var(reg_->copy_string(sb_name), pos), pos);
    AstExpr fmt_expr = build_format_expr(std::move(sb_ptr1), fmt, pos);
    // StringBuilder::freeze (Ptr::mk $fmt_sb)
    AstExpr sb_ptr2 = AstE::new_app_term(
        reg_, AstE::new_var(reg_->copy_string("Ptr::mk"), pos),
        AstE::new_var(reg_->copy_string(sb_name), pos), pos);
    AstExpr freeze_expr = AstE::new_app_term(
        reg_, AstE::new_var(reg_->copy_string("StringBuilder::freeze"), pos), std::move(sb_ptr2), pos);
    std::vector<AstExpr> stmts;
    stmts.push_back(std::move(let_sb));
    stmts.push_back(std::move(fmt_expr));
    stmts.push_back(std::move(freeze_expr));
    return AstE::new_block(to_bpl_vec(reg_, stmts), pos);
  }

  antlrcpp::Any visitBlockStatements(bapelParser::BlockStatementsContext *ctx) override {
    std::vector<AstExpr> exprs;
    if (ctx->statements()) {
      exprs = ctx->statements()->accept(this).as<std::vector<AstExpr>>();
      if (ctx->expressionWithoutBlock()) {
        exprs.push_back(ctx->expressionWithoutBlock()->accept(this).as<AstExpr>());
      } else if (!exprs.empty()) {
        auto stmts = ctx->statements()->statement();
        auto* last_stmt = stmts.back();
        bool ends_with_semi =
            last_stmt->letStatement() != nullptr ||
            (last_stmt->expressionStatement() != nullptr &&
             last_stmt->expressionStatement()->SEMI() != nullptr);
        using ExprData = decltype(exprs.back().data);
        auto last_tag = exprs.back().data.tag();
        bool diverges =
            last_tag == ExprData::Tag::ast_return ||
            last_tag == ExprData::Tag::ast_break ||
            last_tag == ExprData::Tag::ast_continue;
        if (ends_with_semi && !diverges) {
          Pos pos = exprs.back().pos;
          exprs.push_back(::modules::bapel_compiler_ast::inherents::AstExpr::new_tuple(
              ::modules::bapel_collections::Vec<AstExpr>(reg_), pos));
        }
      }
      return exprs;
    }
    exprs.push_back(ctx->expressionWithoutBlock()->accept(this).as<AstExpr>());
    return exprs;
  }

  antlrcpp::Any visitStatements(bapelParser::StatementsContext *ctx) override {
    std::vector<AstExpr> exprs;
    for (auto* stmt : ctx->statement()) {
      exprs.push_back(stmt->accept(this).as<AstExpr>());
    }
    return exprs;
  }

  antlrcpp::Any visitStatement(bapelParser::StatementContext *ctx) override {
    if (ctx->letStatement()) return ctx->letStatement()->accept(this);
    return ctx->expressionStatement()->accept(this);
  }

  antlrcpp::Any visitLetStatement(bapelParser::LetStatementContext *ctx) override {
    AstPattern pat = build_pattern(ctx->pattern());
    AstExpr value = ctx->expression()->accept(this).as<AstExpr>();
    Optional<IrType> var_type = ::modules::bapel_core::inherents::Optional<IrType>::none();
    if (ctx->type_()) {
      var_type = Optional<IrType>::mk_some(ctx->type_()->accept(this).as<IrType>());
    }
    Pos pat_pos = pos_from_context(filename_, ctx->pattern());
    Pos pos = make_pos(pat_pos, value.pos);
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_let(
        reg_, std::move(pat), std::move(var_type), std::move(value), pos);
  }

  antlrcpp::Any visitExpressionStatement(bapelParser::ExpressionStatementContext *ctx) override {
    if (ctx->expressionWithoutBlock()) return ctx->expressionWithoutBlock()->accept(this);
    return ctx->expressionWithBlock()->accept(this);
  }

  antlrcpp::Any visitOpApplicative(bapelParser::OpApplicativeContext *ctx) override {
    return ctx->applicativeExpr()->accept(this);
  }

  antlrcpp::Any visitOpUnary(bapelParser::OpUnaryContext *ctx) override {
    AstExpr operand = ctx->operatorExpr()->accept(this).as<AstExpr>();
    antlr4::Token* op_tok = ctx->op;
    AstExpr op_expr = ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string(op_tok->getText()), pos_from_token(filename_, op_tok));
    std::vector<IrType> type_args;
    if (ctx->typeApplicativeArgs()) {
      type_args = ctx->typeApplicativeArgs()->accept(this).as<std::vector<IrType>>();
    }
    return new_unary_op_expr(reg_, std::move(op_expr), type_args, std::move(operand));
  }

  antlrcpp::Any visitOpIs(bapelParser::OpIsContext *ctx) override {
    AstExpr expr = ctx->operatorExpr()->accept(this).as<AstExpr>();
    std::string tag = ctx->id()->getText();
    AstPattern pat = ctx->pattern()
        ? build_pattern(ctx->pattern())
        : ::modules::bapel_compiler_ast::inherents::AstPattern::new_var(
              reg_->copy_string("_"), false);
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_is(
        reg_, std::move(expr), reg_->copy_string(tag), std::move(pat),
        pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitOpBinary(bapelParser::OpBinaryContext *ctx) override {
    AstExpr left = ctx->operatorExpr(0)->accept(this).as<AstExpr>();
    AstExpr right = ctx->operatorExpr(1)->accept(this).as<AstExpr>();
    antlr4::Token* op_tok = ctx->op;
    AstExpr op_expr = ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string(op_tok->getText()), pos_from_token(filename_, op_tok));
    std::vector<IrType> type_args;
    if (ctx->typeApplicativeArgs()) {
      type_args = ctx->typeApplicativeArgs()->accept(this).as<std::vector<IrType>>();
    }
    return new_bin_op_expr(reg_, std::move(op_expr), type_args, std::move(left), std::move(right));
  }

  antlrcpp::Any visitApplicativeExpr(bapelParser::ApplicativeExprContext *ctx) override {
    if (ctx->applicativeExpr()) {
      AstExpr fun = ctx->applicativeExpr()->accept(this).as<AstExpr>();
      if (ctx->QUESTION()) {
        Pos pos = fun.pos;
        return ::modules::bapel_compiler_ast::inherents::AstExpr::new_try(reg_, std::move(fun), pos);
      }
      AstExpr arg = ctx->basePrimaryExpr()->accept(this).as<AstExpr>();
      Pos pos = make_pos(fun.pos, arg.pos);
      using ExprData = decltype(fun.data);
      if (fun.data.tag() == ExprData::Tag::ast_var &&
          (fun.data.as_ast_var().sv == "format" || fun.data.as_ast_var().sv == "format_string") &&
          arg.data.tag() == ExprData::Tag::ast_tuple) {
        auto& elems = arg.data.as_ast_tuple();
        if (elems.size() == 2 && elems.at(1).data.tag() == ExprData::Tag::ast_const &&
            elems.at(1).data.as_ast_const().tag() == IrLiteral::Tag::str_lit) {
          if (fun.data.as_ast_var().sv == "format_string") {
            return build_format_string_expr(elems.at(0), elems.at(1).data.as_ast_const().as_str_lit().sv, pos);
          }
          return build_format_expr(elems.at(0), elems.at(1).data.as_ast_const().as_str_lit().sv, pos);
        }
      }
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_term(reg_, std::move(fun), std::move(arg), pos);
    }
    return ctx->typeApplicativeExpr()->accept(this);
  }

  antlrcpp::Any visitTypeApplicativeExpr(bapelParser::TypeApplicativeExprContext *ctx) override {
    AstExpr primary = ctx->primaryExpr()->accept(this).as<AstExpr>();
    if (ctx->typeApplicativeArgs()) {
      std::vector<IrType> type_args = ctx->typeApplicativeArgs()->accept(this).as<std::vector<IrType>>();
      Pos pos = primary.pos;
      for (auto& typ : type_args) {
        primary = ::modules::bapel_compiler_ast::inherents::AstExpr::new_app_type(reg_, std::move(primary), std::move(typ), pos);
      }
    }
    return primary;
  }

  antlrcpp::Any visitTypeApplicativeArgs(bapelParser::TypeApplicativeArgsContext *ctx) override {
    std::vector<IrType> elems;
    for (auto* typ : ctx->type_()) {
      elems.push_back(typ->accept(this).as<IrType>());
    }
    return elems;
  }

  antlrcpp::Any visitPrimaryExpr(bapelParser::PrimaryExprContext *ctx) override {
    if (ctx->MUL()) {
      Pos mul_pos = pos_from_token(filename_, ctx->MUL()->getSymbol());
      AstExpr id = ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string("Ptr::get"), mul_pos);
      AstExpr expr = ctx->primaryExpr()->accept(this).as<AstExpr>();
      Pos pos = make_pos(id.pos, expr.pos);
      std::vector<AstExpr> args;
      args.push_back(std::move(expr));
      return call(reg_, pos, std::move(id), {}, std::move(args));
    }
    if (ctx->basePrimaryExpr()) {
      return ctx->basePrimaryExpr()->accept(this);
    }
    return AstExpr{};
  }

  antlrcpp::Any visitBasePrimaryExpr(bapelParser::BasePrimaryExprContext *ctx) override {
    if (ctx->AMP()) {
      Pos amp_pos = pos_from_token(filename_, ctx->AMP()->getSymbol());
      AstExpr id = ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string("Ptr::mk"), amp_pos);
      AstExpr target = ctx->projectionExpr()->accept(this).as<AstExpr>();
      Pos pos = make_pos(id.pos, target.pos);
      std::vector<AstExpr> args;
      args.push_back(std::move(target));
      return call(reg_, pos, std::move(id), {}, std::move(args));
    }
    if (ctx->projectionExpr()) {
      return ctx->projectionExpr()->accept(this);
    }
    if (ctx->INT_LITERAL()) {
      antlr4::Token* tok = ctx->INT_LITERAL()->getSymbol();
      Pos pos = pos_from_token(filename_, tok);
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_const(new_number_literal(pos, tok->getText()), pos);
    }
    if (ctx->FLOAT_LITERAL()) {
      antlr4::Token* tok = ctx->FLOAT_LITERAL()->getSymbol();
      Pos pos = pos_from_token(filename_, tok);
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_const(new_number_literal(pos, tok->getText()), pos);
    }
    return AstExpr{};
  }

  antlrcpp::Any visitProjectionExpr(bapelParser::ProjectionExprContext *ctx) override {
    if (ctx->projectionExpr()) {
      AstExpr expr = ctx->projectionExpr()->accept(this).as<AstExpr>();
      std::string label;
      Pos label_pos;
      if (ctx->INT_LITERAL()) {
        antlr4::Token* tok = ctx->INT_LITERAL()->getSymbol();
        label = tok->getText();
        label_pos = pos_from_token(filename_, tok);
      } else {
        antlr4::Token* tok = ctx->IDENTIFIER()->getSymbol();
        label = tok->getText();
        label_pos = pos_from_token(filename_, tok);
      }
      Pos pos = make_pos(expr.pos, label_pos);
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_projection(reg_, std::move(expr), reg_->copy_string(label), pos);
    }
    return ctx->derefExpr()->accept(this);
  }

  antlrcpp::Any visitDerefExpr(bapelParser::DerefExprContext *ctx) override {
    if (ctx->injectionExpr()) return ctx->injectionExpr()->accept(this);
    if (ctx->RUNE_LITERAL()) {
      antlr4::Token* tok = ctx->RUNE_LITERAL()->getSymbol();
      Pos pos = pos_from_token(filename_, tok);
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_const(parse_rune_literal(reg_, pos, tok->getText()), pos);
    }
    if (ctx->STRING_LITERAL()) {
      antlr4::Token* tok = ctx->STRING_LITERAL()->getSymbol();
      Pos pos = pos_from_token(filename_, tok);
      return ::modules::bapel_compiler_ast::inherents::AstExpr::new_const(parse_string_literal(reg_, pos, tok->getText()), pos);
    }
    if (ctx->structExpr()) return ctx->structExpr()->accept(this);
    if (ctx->parenExpr()) return ctx->parenExpr()->accept(this);
    if (ctx->varExpr()) return ctx->varExpr()->accept(this);
    return AstExpr{};
  }

  antlrcpp::Any visitParenExpr(bapelParser::ParenExprContext *ctx) override {
    auto exprs = ctx->expression();
    if (exprs.size() == 1) {
      return exprs[0]->accept(this);
    }
    std::vector<AstExpr> elems;
    elems.reserve(exprs.size());
    for (auto* expr : exprs) {
      elems.push_back(expr->accept(this).as<AstExpr>());
    }
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_tuple(to_bpl_vec(reg_, elems), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitInjectionExpr(bapelParser::InjectionExprContext *ctx) override {
    IrType variant_type = ctx->type_()->accept(this).as<IrType>();
    AstLabelValue<AstExpr> lv = ctx->labelValue()->accept(this).as<AstLabelValue<AstExpr>>();
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_injection(reg_, std::move(variant_type), lv.label, *lv.value, pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitStructExpr(bapelParser::StructExprContext *ctx) override {
    ::modules::bapel_core::Optional<IrType> type_name =
        ctx->type_()
            ? ::modules::bapel_core::inherents::Optional<IrType>::some(ctx->type_()->accept(this).as<IrType>())
            : ::modules::bapel_core::inherents::Optional<IrType>::none();
    std::vector<AstLabelValue<AstExpr>> values;
    if (ctx->labelValues()) {
      values = ctx->labelValues()->accept(this).as<std::vector<AstLabelValue<AstExpr>>>();
    }
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_named_struct(std::move(type_name), to_bpl_vec(reg_, values), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitLabelValues(bapelParser::LabelValuesContext *ctx) override {
    std::vector<AstLabelValue<AstExpr>> values;
    for (auto* lv : ctx->labelValue()) {
      values.push_back(lv->accept(this).as<AstLabelValue<AstExpr>>());
    }
    return values;
  }

  antlrcpp::Any visitLabelValue(bapelParser::LabelValueContext *ctx) override {
    AstExpr value = ctx->expression()->accept(this).as<AstExpr>();
    std::string label_str;
    if (ctx->id()) {
      ID id = ctx->id()->accept(this).as<ID>();
      label_str = std::move(id.value);
    } else {
      label_str = ctx->INT_LITERAL()->getText();
    }
    return AstLabelValue<AstExpr>{
        .label = reg_->copy_string(label_str),
        .value = ::RegionHandle::alloc<AstExpr>(reg_, std::move(value)),
    };
  }

  antlrcpp::Any visitTupleExpr(bapelParser::TupleExprContext *ctx) override {
    std::vector<AstExpr> elems;
    if (ctx->tupleExprArgs()) {
      elems = ctx->tupleExprArgs()->accept(this).as<std::vector<AstExpr>>();
    }
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_tuple(to_bpl_vec(reg_, elems), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitTupleExprArgs(bapelParser::TupleExprArgsContext *ctx) override {
    std::vector<AstExpr> elems;
    for (auto* expr : ctx->expression()) {
      elems.push_back(expr->accept(this).as<AstExpr>());
    }
    return elems;
  }

  antlrcpp::Any visitVarExpr(bapelParser::VarExprContext *ctx) override {
    ID id = ctx->id()->accept(this).as<ID>();
    return ::modules::bapel_compiler_ast::inherents::AstExpr::new_var(reg_->copy_string(id.value), id.pos);
  }

  antlrcpp::Any visitId(bapelParser::IdContext *ctx) override {
    if (ctx->idTokens()) {
      return ctx->idTokens()->accept(this);
    }
    auto* op_node = dynamic_cast<antlr4::tree::TerminalNode*>(ctx->children[1]);
    antlr4::Token* op_tok = op_node ? op_node->getSymbol() : ctx->getStart();
    return new_id(op_tok->getText(), pos_from_token(filename_, op_tok));
  }

  antlrcpp::Any visitIdTokens(bapelParser::IdTokensContext *ctx) override {
    return new_id(ctx->getText(), pos_from_context(filename_, ctx));
  }

  antlrcpp::Any visitTraitDecl(bapelParser::TraitDeclContext *ctx) override {
    ID id = ctx->id()->accept(this).as<ID>();
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    std::vector<AstSignature> methods;
    for (auto* m : ctx->traitMethod()) {
      methods.push_back(m->accept(this).as<AstSignature>());
    }
    return AstTrait{
        .export_flag = false,
        .is_extern = false,
        .id = reg_->copy_string(id.value),
        .type_params = to_bpl_vec(reg_, tvars),
        .methods = to_bpl_vec(reg_, methods),
        .pos = pos_from_context(filename_, ctx),
    };
  }

  antlrcpp::Any visitTraitMethod(bapelParser::TraitMethodContext *ctx) override {
    ID id = ctx->id()->accept(this).as<ID>();
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    std::vector<FunctionArg> fun_args = ctx->functionArgs()->accept(this).as<std::vector<FunctionArg>>();
    IrType ret_type = ctx->type_()->accept(this).as<IrType>();
    return AstSignature{
        .id = reg_->copy_string(id.value),
        .type_params = to_bpl_vec(reg_, tvars),
        .args = to_bpl_vec(reg_, fun_args),
        .ret_type = std::move(ret_type),
        .pos = pos_from_context(filename_, ctx),
    };
  }

  antlrcpp::Any visitTraitImpl(bapelParser::TraitImplContext *ctx) override {
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    IrType trait_type = ctx->type_(0)->accept(this).as<IrType>();
    IrType target_type = ctx->type_(1)->accept(this).as<IrType>();
    std::vector<AstFunction> methods;
    for (auto* fn_ctx : ctx->functionNoExport()) {
      AstSource fn_src = fn_ctx->accept(this).as<AstSource>();
      if (fn_src.index() == 1) {
        methods.push_back(std::get<1>(fn_src));
      }
    }
    AstImpl impl{
        .case_val = ::modules::bapel_compiler_ir::inherents::ImplCase::trait_impl(),
        .type_params = to_bpl_vec(reg_, tvars),
        .trait_type = std::move(trait_type),
        .type_name = std::move(target_type),
        .methods = to_bpl_vec(reg_, methods),
        .is_extern = false,
        .pos = pos_from_context(filename_, ctx),
    };
    return ::modules::bapel_compiler_ast::inherents::AstSource::ast_impl_source(std::move(impl));
  }

  antlrcpp::Any visitInherentImpl(bapelParser::InherentImplContext *ctx) override {
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    IrType target_type = ctx->type_()->accept(this).as<IrType>();
    std::vector<AstFunction> methods;
    for (auto* fn_ctx : ctx->functionNoExport()) {
      AstSource fn_src = fn_ctx->accept(this).as<AstSource>();
      if (fn_src.index() == 1) {
        methods.push_back(std::get<1>(fn_src));
      }
    }
    AstImpl impl{
        .case_val = ::modules::bapel_compiler_ir::inherents::ImplCase::inherent_impl(),
        .type_params = to_bpl_vec(reg_, tvars),
        .trait_type = IrType{},
        .type_name = std::move(target_type),
        .methods = to_bpl_vec(reg_, methods),
        .is_extern = false,
        .pos = pos_from_context(filename_, ctx),
    };
    return ::modules::bapel_compiler_ast::inherents::AstSource::ast_impl_source(std::move(impl));
  }

  antlrcpp::Any visitExternMethod(bapelParser::ExternMethodContext *ctx) override {
    std::string id = ctx->id()->getText();
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    std::vector<FunctionArg> args = ctx->functionArgs()->accept(this).as<std::vector<FunctionArg>>();
    IrType ret_type = ctx->type_()->accept(this).as<IrType>();
    Pos pos = pos_from_context(filename_, ctx);
    AstExpr empty_body{};
    AstFunction fn{
        .export_flag = false,
        .id = reg_->copy_string(id),
        .type_params = to_bpl_vec(reg_, tvars),
        .args = to_bpl_vec(reg_, args),
        .ret_type = std::move(ret_type),
        .body = std::move(empty_body),
        .pos = pos,
    };
    return fn;
  }

  antlrcpp::Any visitExternTraitImpl(bapelParser::ExternTraitImplContext *ctx) override {
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    IrType trait_type = ctx->type_(0)->accept(this).as<IrType>();
    IrType target_type = ctx->type_(1)->accept(this).as<IrType>();
    std::vector<AstFunction> methods;
    for (auto* m_ctx : ctx->externMethod()) {
      methods.push_back(m_ctx->accept(this).as<AstFunction>());
    }
    AstImpl impl{
        .case_val = ::modules::bapel_compiler_ir::inherents::ImplCase::trait_impl(),
        .type_params = to_bpl_vec(reg_, tvars),
        .trait_type = std::move(trait_type),
        .type_name = std::move(target_type),
        .methods = to_bpl_vec(reg_, methods),
        .is_extern = true,
        .pos = pos_from_context(filename_, ctx),
    };
    return ::modules::bapel_compiler_ast::inherents::AstSource::ast_impl_source(std::move(impl));
  }

  antlrcpp::Any visitExternInherentImpl(bapelParser::ExternInherentImplContext *ctx) override {
    std::vector<TypeParam<IrType>> tvars;
    if (ctx->typeAbstraction()) {
      tvars = ctx->typeAbstraction()->accept(this).as<std::vector<TypeParam<IrType>>>();
    }
    IrType target_type = ctx->type_()->accept(this).as<IrType>();
    std::vector<AstFunction> methods;
    for (auto* m_ctx : ctx->externMethod()) {
      methods.push_back(m_ctx->accept(this).as<AstFunction>());
    }
    AstImpl impl{
        .case_val = ::modules::bapel_compiler_ir::inherents::ImplCase::inherent_impl(),
        .type_params = to_bpl_vec(reg_, tvars),
        .trait_type = IrType{},
        .type_name = std::move(target_type),
        .methods = to_bpl_vec(reg_, methods),
        .is_extern = true,
        .pos = pos_from_context(filename_, ctx),
    };
    return ::modules::bapel_compiler_ast::inherents::AstSource::ast_impl_source(std::move(impl));
  }

private:
  ::modules::bapel_core::String filename_;
  bapel::Region* reg_;
};

} // namespace ast
