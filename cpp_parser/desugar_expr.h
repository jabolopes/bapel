#pragma once

#include "ast/ast_decl.h"
#include "ast/ast_expr.h"
#include "ast/ast_source_file.h"
#include "cpp_parser/ir_base.h"
#include "cpp_parser/ir_decl.h"
#include "cpp_parser/ir_term.h"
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

inline ir::IrTerm desugar_expr(const Expr& expr);

inline ir::IrTerm desugar_expr(const Expr& expr) {
  ir::IrTerm res;
  res.pos = expr.pos;

  switch (expr.case_val) {
    case ExprCase::AppTermExpr:
      if (expr.app_term_data) {
        ir::IrTerm fun = expr.app_term_data->fun ? desugar_expr(*expr.app_term_data->fun) : ir::IrTerm{};
        ir::IrTerm arg = expr.app_term_data->arg ? desugar_expr(*expr.app_term_data->arg) : ir::IrTerm{};
        res = ir::new_app_term(std::move(fun), std::move(arg));
      }
      break;

    case ExprCase::AppTypeExpr:
      if (expr.app_type_data) {
        ir::IrTerm fun = expr.app_type_data->fun ? desugar_expr(*expr.app_type_data->fun) : ir::IrTerm{};
        res = ir::new_app_type_term(std::move(fun), expr.app_type_data->arg);
      }
      break;

    case ExprCase::AssignExpr:
      if (expr.assign_data) {
        ir::IrTerm ret = expr.assign_data->ret ? desugar_expr(*expr.assign_data->ret) : ir::IrTerm{};
        ir::IrTerm arg = expr.assign_data->arg ? desugar_expr(*expr.assign_data->arg) : ir::IrTerm{};
        res = ir::new_assign_term(std::move(ret), std::move(arg));
      }
      break;

    case ExprCase::BlockExpr:
      if (expr.block_data) {
        std::vector<ir::IrTerm> terms;
        terms.reserve(expr.block_data->exprs.size());
        for (const auto& e : expr.block_data->exprs) {
          terms.push_back(desugar_expr(e));
        }
        res = ir::new_block_term(std::move(terms));
      }
      break;

    case ExprCase::ConstExpr:
      if (expr.const_data) {
        res = ir::new_const_term(expr.const_data->literal);
      }
      break;

    case ExprCase::ForExpr:
      if (expr.for_data) {
        ir::IrTerm body = expr.for_data->body ? desugar_expr(*expr.for_data->body) : ir::IrTerm{};
        if (expr.for_data->condition) {
          ir::IrTerm cond = desugar_expr(*expr.for_data->condition);
          ir::IrTerm break_block = ir::new_block_term({ir::new_break_term()});
          break_block.pos = expr.pos;
          ir::IrTerm ifelse_var = ir::new_var_term("ifelse");
          ifelse_var.pos = expr.pos;
          ir::IrTerm args = ir::new_tuple_term({std::move(cond), std::move(body), std::move(break_block)});
          args.pos = expr.pos;
          ir::IrTerm ifelse_term = ir::new_app_term(std::move(ifelse_var), std::move(args));
          ifelse_term.pos = expr.pos;
          ir::IrTerm loop_body = ir::new_block_term({std::move(ifelse_term)});
          loop_body.pos = expr.pos;
          res = ir::new_loop_term(std::move(loop_body));
        } else {
          res = ir::new_loop_term(std::move(body));
        }
      }
      break;

    case ExprCase::BreakExpr:
      res = ir::new_break_term();
      break;

    case ExprCase::ContinueExpr:
      res = ir::new_continue_term();
      break;

    case ExprCase::TryExpr:
      if (expr.try_data) {
        ir::IrTerm inner = expr.try_data->expr ? desugar_expr(*expr.try_data->expr) : ir::IrTerm{};
        res = ir::new_try_term(std::move(inner));
      }
      break;

    case ExprCase::RegionExpr:
      if (expr.region_data) {
        ir::IrTerm body = expr.region_data->body ? desugar_expr(*expr.region_data->body) : ir::IrTerm{};
        res = ir::new_region_term(expr.region_data->name, expr.region_data->parent, std::move(body));
      }
      break;

    case ExprCase::InjectionExpr:
      if (expr.injection_data) {
        ir::IrTerm val = expr.injection_data->expr ? desugar_expr(*expr.injection_data->expr) : ir::IrTerm{};
        res = ir::new_injection_term(expr.injection_data->variant_type, expr.injection_data->tag, std::move(val));
      }
      break;

    case ExprCase::LambdaExpr:
      if (expr.lambda_data) {
        ir::IrTerm body = expr.lambda_data->body ? desugar_expr(*expr.lambda_data->body) : ir::IrTerm{};
        res = ir::new_lambda_term(expr.lambda_data->arg, std::move(body));
      }
      break;

    case ExprCase::LetExpr:
      if (expr.let_data) {
        ir::IrTerm val = expr.let_data->expr ? desugar_expr(*expr.let_data->expr) : ir::IrTerm{};
        res = ir::new_let_term(expr.let_data->var, expr.let_data->var_type, std::move(val));
      }
      break;

    case ExprCase::MatchExpr:
      if (expr.match_data) {
        ir::IrTerm term = expr.match_data->expr ? desugar_expr(*expr.match_data->expr) : ir::IrTerm{};
        std::vector<ir::MatchArm> arms;
        for (const auto& arm : expr.match_data->arms) {
          ir::MatchArm ir_arm;
          ir_arm.tag = bapel::global_ctx().region->copy_string(arm.tag);
          ir_arm.arg = bapel::global_ctx().region->copy_string(arm.arg);
          ir_arm.index = arm.index;
          ir_arm.body = Global::alloc<ir::IrTerm>(arm.body ? desugar_expr(*arm.body) : ir::IrTerm{});
          arms.push_back(std::move(ir_arm));
        }
        res = ir::new_match_term(std::move(term), std::move(arms));
      }
      break;

    case ExprCase::ProjectionExpr:
      if (expr.projection_data) {
        ir::IrTerm term = expr.projection_data->expr ? desugar_expr(*expr.projection_data->expr) : ir::IrTerm{};
        res = ir::new_projection_term(std::move(term), expr.projection_data->label);
      }
      break;

    case ExprCase::ReturnExpr:
      if (expr.return_data) {
        ir::IrTerm val = expr.return_data->expr ? desugar_expr(*expr.return_data->expr) : ir::IrTerm{};
        res = ir::new_return_term(std::move(val));
      }
      break;

    case ExprCase::StructExpr:
      if (expr.struct_data) {
        std::vector<ir::LabelValue> values;
        for (const auto& lv : expr.struct_data->values) {
          ir::LabelValue ir_lv;
          ir_lv.label = bapel::global_ctx().region->copy_string(lv.label);
          ir_lv.value = Global::alloc<ir::IrTerm>(lv.value ? desugar_expr(*lv.value) : ir::IrTerm{});
          values.push_back(std::move(ir_lv));
        }
        res = ir::new_struct_term(std::move(values));
      }
      break;

    case ExprCase::TupleExpr:
      if (expr.tuple_data) {
        std::vector<ir::IrTerm> elems;
        elems.reserve(expr.tuple_data->elems.size());
        for (const auto& elem : expr.tuple_data->elems) {
          elems.push_back(desugar_expr(elem));
        }
        res = ir::new_tuple_term(std::move(elems));
      }
      break;

    case ExprCase::TypeAbsExpr:
      if (expr.type_abs_data) {
        ir::IrTerm body = expr.type_abs_data->body ? desugar_expr(*expr.type_abs_data->body) : ir::IrTerm{};
        res = ir::new_type_abs_term(expr.type_abs_data->arg, std::move(body));
      }
      break;

    case ExprCase::VarExpr:
      if (expr.var_data) {
        res = ir::new_var_term(expr.var_data->id);
      }
      break;
  }

  res.pos = expr.pos;
  return res;
}

inline ::IrFunction desugar_function(const Function& fn) {
  auto* r = bapel::global_ctx().region;
  ir::IrTerm body = desugar_expr(fn.body);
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
