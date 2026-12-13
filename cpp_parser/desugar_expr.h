#pragma once

#include "ast/ast_decl.h"
#include "ast/ast_expr.h"
#include "ast/ast_source_file.h"
#include "cpp_parser/ir_base.h"
#include "cpp_parser/ir_type.h"

#include <memory>
#include <string>
#include <vector>

namespace comp {

using ast::Expr;
using ast::ExprCase;
using ast::Function;
using ast::Impl;
using ast::ImplCase;
using ast::SourceCase;
using ast::SourceFile;
using ast::SourceFileCase;

inline ::IrTerm desugar_expr(const Expr& expr) {
  auto* r = bapel::global_ctx().region;
  using IT = ::inherents::IrTerm;
  ::IrTerm res;

  switch (expr.case_val) {
    case ExprCase::AppTermExpr:
      if (expr.app_term_data) {
        ::IrTerm fun = expr.app_term_data->fun ? desugar_expr(*expr.app_term_data->fun) : ::IrTerm{};
        ::IrTerm arg = expr.app_term_data->arg ? desugar_expr(*expr.app_term_data->arg) : ::IrTerm{};
        res = IT::new_app_term(r, std::move(fun), std::move(arg), std::nullopt, expr.pos);
      }
      break;

    case ExprCase::AppTypeExpr:
      if (expr.app_type_data) {
        ::IrTerm fun = expr.app_type_data->fun ? desugar_expr(*expr.app_type_data->fun) : ::IrTerm{};
        res = IT::new_app_type(r, std::move(fun), expr.app_type_data->arg, std::nullopt, expr.pos);
      }
      break;

    case ExprCase::AssignExpr:
      if (expr.assign_data) {
        ::IrTerm ret = expr.assign_data->ret ? desugar_expr(*expr.assign_data->ret) : ::IrTerm{};
        ::IrTerm arg = expr.assign_data->arg ? desugar_expr(*expr.assign_data->arg) : ::IrTerm{};
        res = IT::new_assign(r, std::move(arg), std::move(ret), std::nullopt, expr.pos);
      }
      break;

    case ExprCase::BlockExpr:
      if (expr.block_data) {
        bapel::Vec<::IrTerm> terms(r);
        for (const auto& e : expr.block_data->exprs) terms.push(desugar_expr(e));
        res = IT::new_block(terms, std::nullopt, expr.pos);
      }
      break;

    case ExprCase::ConstExpr:
      if (expr.const_data) {
        res = IT::new_const(expr.const_data->literal);
      }
      break;

    case ExprCase::ForExpr:
      if (expr.for_data) {
        ::IrTerm body = expr.for_data->body ? desugar_expr(*expr.for_data->body) : ::IrTerm{};
        if (expr.for_data->condition) {
          ::IrTerm cond = desugar_expr(*expr.for_data->condition);
          bapel::Vec<::IrTerm> brk_v(r);
          brk_v.push(IT::new_break(std::nullopt, expr.pos));
          ::IrTerm break_block = IT::new_block(brk_v, std::nullopt, expr.pos);
          ::IrTerm ifelse_var = IT::new_var(r->copy_string("ifelse"));
          ifelse_var.pos = expr.pos;
          bapel::Vec<::IrTerm> arg_v(r);
          arg_v.push(std::move(cond));
          arg_v.push(std::move(body));
          arg_v.push(std::move(break_block));
          ::IrTerm args = IT::new_tuple(arg_v);
          args.pos = expr.pos;
          ::IrTerm ifelse_term = IT::new_app_term(r, std::move(ifelse_var), std::move(args), std::nullopt, expr.pos);
          bapel::Vec<::IrTerm> loop_v(r);
          loop_v.push(std::move(ifelse_term));
          ::IrTerm loop_body = IT::new_block(loop_v, std::nullopt, expr.pos);
          res = IT::new_loop(r, std::move(loop_body), std::nullopt, expr.pos);
        } else {
          res = IT::new_loop(r, std::move(body), std::nullopt, expr.pos);
        }
      }
      break;

    case ExprCase::BreakExpr:
      res = IT::new_break(std::nullopt, expr.pos);
      break;

    case ExprCase::ContinueExpr:
      res = IT::new_continue(std::nullopt, expr.pos);
      break;

    case ExprCase::TryExpr:
      if (expr.try_data) {
        ::IrTerm inner = expr.try_data->expr ? desugar_expr(*expr.try_data->expr) : ::IrTerm{};
        res = IT::new_try(r, std::move(inner), std::nullopt, expr.pos);
      }
      break;

    case ExprCase::RegionExpr:
      if (expr.region_data) {
        ::IrTerm body = expr.region_data->body ? desugar_expr(*expr.region_data->body) : ::IrTerm{};
        res = IT::new_region(r, r->copy_string(expr.region_data->name), r->copy_string(expr.region_data->parent), std::move(body), std::nullopt, expr.pos);
      }
      break;

    case ExprCase::InjectionExpr:
      if (expr.injection_data) {
        ::IrTerm val = expr.injection_data->expr ? desugar_expr(*expr.injection_data->expr) : ::IrTerm{};
        res = IT::new_injection(r, expr.injection_data->variant_type, r->copy_string(expr.injection_data->tag), std::move(val), std::nullopt, std::nullopt, expr.pos);
      }
      break;

    case ExprCase::LambdaExpr:
      if (expr.lambda_data) {
        ::IrTerm body = expr.lambda_data->body ? desugar_expr(*expr.lambda_data->body) : ::IrTerm{};
        res = IT::new_lambda(r, expr.lambda_data->arg, std::move(body), std::nullopt, expr.pos);
      }
      break;

    case ExprCase::LetExpr:
      if (expr.let_data) {
        ::IrTerm val = expr.let_data->expr ? desugar_expr(*expr.let_data->expr) : ::IrTerm{};
        res = IT::new_let(r, r->copy_string(expr.let_data->var), expr.let_data->var_type, std::move(val), std::nullopt, expr.pos);
      }
      break;

    case ExprCase::MatchExpr:
      if (expr.match_data) {
        ::IrTerm term = expr.match_data->expr ? desugar_expr(*expr.match_data->expr) : ::IrTerm{};
        bapel::Vec<::MatchArm<::IrTerm>> arms(r);
        for (const auto& arm : expr.match_data->arms) {
          ::MatchArm<::IrTerm> ir_arm;
          ir_arm.tag = r->copy_string(arm.tag);
          ir_arm.arg = r->copy_string(arm.arg);
          ir_arm.index = arm.index;
          ir_arm.body = Global::alloc<::IrTerm>(arm.body ? desugar_expr(*arm.body) : ::IrTerm{});
          arms.push(std::move(ir_arm));
        }
        res = IT::new_match(r, std::move(term), arms, std::nullopt, expr.pos);
      }
      break;

    case ExprCase::ProjectionExpr:
      if (expr.projection_data) {
        ::IrTerm term = expr.projection_data->expr ? desugar_expr(*expr.projection_data->expr) : ::IrTerm{};
        res = IT::new_projection(r, std::move(term), r->copy_string(expr.projection_data->label), std::nullopt, std::nullopt, expr.pos);
      }
      break;

    case ExprCase::ReturnExpr:
      if (expr.return_data) {
        ::IrTerm val = expr.return_data->expr ? desugar_expr(*expr.return_data->expr) : ::IrTerm{};
        res = IT::new_return(r, std::move(val), std::nullopt, expr.pos);
      }
      break;

    case ExprCase::StructExpr:
      if (expr.struct_data) {
        bapel::Vec<::LabelValue<::IrTerm>> values(r);
        for (const auto& lv : expr.struct_data->values) {
          ::LabelValue<::IrTerm> ir_lv;
          ir_lv.label = r->copy_string(lv.label);
          ir_lv.value = Global::alloc<::IrTerm>(lv.value ? desugar_expr(*lv.value) : ::IrTerm{});
          values.push(std::move(ir_lv));
        }
        res = IT::new_struct(values, std::nullopt, expr.pos);
      }
      break;

    case ExprCase::TupleExpr:
      if (expr.tuple_data) {
        if (expr.tuple_data->elems.size() == 1) {
          res = desugar_expr(expr.tuple_data->elems[0]);
        } else {
          bapel::Vec<::IrTerm> elems(r);
          for (const auto& elem : expr.tuple_data->elems) elems.push(desugar_expr(elem));
          res = IT::new_tuple(elems);
        }
      }
      break;

    case ExprCase::TypeAbsExpr:
      if (expr.type_abs_data) {
        ::IrTerm body = expr.type_abs_data->body ? desugar_expr(*expr.type_abs_data->body) : ::IrTerm{};
        res = IT::new_type_abs(r, expr.type_abs_data->arg, std::move(body), std::nullopt, expr.pos);
      }
      break;

    case ExprCase::VarExpr:
      if (expr.var_data) {
        res = IT::new_var(r->copy_string(expr.var_data->id));
      }
      break;
  }

  res.pos = expr.pos;
  return res;
}

inline ::IrFunction desugar_function(const Function& fn) {
  auto* r = bapel::global_ctx().region;
  ::IrTerm body = desugar_expr(fn.body);
  bapel::Vec<ir::TypeParam> tpv(r);
  for (const auto& tp : fn.type_params) tpv.push(tp);
  bapel::Vec<ir::FunctionArg> av(r);
  for (const auto& a : fn.args) av.push(a);
  ::IrFunction f = ::inherents::IrFunction::new_fn(
      fn.export_flag, r->copy_string(fn.id), tpv, av, fn.ret_type, std::move(body));
  f.pos = fn.pos;
  return f;
}

}  // namespace comp
