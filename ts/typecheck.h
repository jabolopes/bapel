#pragma once

#include "bapel/compiler/ts.h"
#include "bin/ir_base.h"
#include "bin/ir_decl.h"
#include "bin/ir_function.h"
#include "bin/ir_term.h"
#include "bin/ir_type.h"
#include "ts/bind.h"
#include "ts/context.h"
#include "ts/infer_kind.h"
#include "ts/inferencer.h"
#include "ts/predicative.h"
#include "ts/returns.h"
#include "ts/subtype.h"
#include "ts/wellformed.h"

#include <string>
#include <vector>

namespace ts {

inline ::Context to_bapel_context(const Context& ctx) {
  auto binds = ctx.list().collect();
  ::Context bctx = ::inherents::Context::empty();
  // binds is oldest-first; iterate in order so newest bindings are at the head of bctx.
  for (const Binding& b : binds) {
    switch (b.case_val) {
      case BindCase::AliasBind:
        if (b.alias) {
          bctx = ::inherents::Context::add_bind_unchecked(
              &bctx, ::inherents::Binding::new_alias(b.alias->name, b.alias->type));
        }
        break;
      case BindCase::ConstBind:
        if (b.const_data) {
          bctx = ::inherents::Context::add_bind_unchecked(
              &bctx, ::inherents::Binding::new_const(b.const_data->name, b.const_data->kind));
        }
        break;
      case BindCase::ScopeBind:
        if (b.scope) {
          bctx = ::inherents::Context::add_bind_unchecked(
              &bctx, ::inherents::Binding::new_scope(b.scope->level));
        }
        break;
      case BindCase::TermDeclBind:
        if (b.term_decl) {
          bctx = ::inherents::Context::add_bind_unchecked(
              &bctx, ::inherents::Binding::new_term_decl(b.term_decl->name, b.term_decl->type));
        }
        break;
      case BindCase::TermDefBind:
        if (b.term_def) {
          bctx = ::inherents::Context::add_bind_unchecked(
              &bctx, ::inherents::Binding::new_term_def(b.term_def->name, b.term_def->type));
        }
        break;
      case BindCase::TypeParamBind:
        if (b.type_param) {
          bctx = ::inherents::Context::add_bind_unchecked(
              &bctx, ::inherents::Binding::new_type_param(
                  b.type_param->name, b.type_param->kind, b.type_param->bounds));
        }
        break;
      case BindCase::TraitBind:
        if (b.trait) {
          bctx = ::inherents::Context::add_bind_unchecked(
              &bctx, ::inherents::Binding::new_trait(
                  b.trait->name, b.trait->type_params, b.trait->methods));
        }
        break;
      case BindCase::TraitImplBind:
        if (b.trait_impl) {
          bctx = ::inherents::Context::add_bind_unchecked(
              &bctx, ::inherents::Binding::new_trait_impl(
                  b.trait_impl->type_params, b.trait_impl->trait_type,
                  b.trait_impl->type_name, b.trait_impl->methods));
        }
        break;
    }
  }
  return bctx;
}

class Typechecker {
 public:
  explicit Typechecker(Context context) : context_(std::move(context)) {}

  bool subtype(const ir::IrType& left, const ir::IrType& right) {
    ::Context bctx = to_bapel_context(context_);
    ir::IrType l = left;
    ir::IrType r = right;
    auto err = ::subtype(&bctx, &l, &r);
    if (err.has_value()) {
      err_ = *err;
      return false;
    }
    return true;
  }

  bool infer_function(ir::IrFunction* function, Context& out_context) {
    Inferencer inferencer(context_);
    bool ok = inferencer.infer_function(function, out_context);
    if (!ok) {
      err_ = ir::pos_to_string(function->pos) + ":\n" + inferencer.error();
    }
    return ok;
  }

  bool typecheck_function(ir::IrFunction* function, Context& out_context) {
    Context orig_context = context_;
    ir::IrDecl decl = ir::function_decl(*function);
    try {
      const auto& td = decl.data.as_term_decl();
      out_context = context_.add_bind(new_term_def_bind(td.id, td.typ));
    } catch (const std::exception& e) {
      err_ = e.what();
      return false;
    }

    ::Context bctx = to_bapel_context(context_);
    auto res = ::typecheck_function(&bctx, function);
    if (std::get<0>(res).has_value()) {
      err_ = *std::get<0>(res);
      context_ = orig_context;
      return false;
    }

    context_ = out_context;
    return true;
  }

  bool typecheck_term(ir::IrTerm* term) {
    if (!term) return true;
    ::Context bctx = to_bapel_context(context_);
    std::vector<ir::IrType> expect_returns;
    auto res = ::typecheck_term(&bctx, &expect_returns, term);
    if (std::get<0>(res).has_value()) {
      err_ = *std::get<0>(res);
      return false;
    }
    return true;
  }

  const Context& context() const { return context_; }
  const std::string& error() const { return err_; }

 private:
  Context context_;
  std::string err_;
};

} // namespace ts
