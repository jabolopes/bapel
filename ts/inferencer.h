#pragma once

#include "bapel/compiler/ts.h"
#include "bin/ir_base.h"
#include "bin/ir_decl.h"
#include "bin/ir_function.h"
#include "bin/ir_term.h"
#include "bin/ir_type.h"
#include "ts/bind.h"
#include "ts/context.h"
#include "ts/list.h"
#include "ts/predicative.h"
#include "ts/returns.h"
#include "ts/solver.h"
#include "ts/unify.h"

#include <optional>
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

class Inferencer {
 public:
  explicit Inferencer(Context context) : context_(std::move(context)) {}

  const Context& context() const { return context_; }
  const std::string& error() const { return err_; }

  bool infer_function(ir::IrFunction* function, Context& out_context) {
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
    auto res = ::infer_function(&bctx, function);
    if (std::get<0>(res).has_value()) {
      err_ = *std::get<0>(res);
      context_ = orig_context;
      return false;
    }

    *function = std::move(std::get<1>(res));
    context_ = out_context;
    return true;
  }

  bool infer(ir::IrTerm* term, ir::IrTerm* parent_term, const ir::IrType* expect_type) {
    if (!term) return true;
    ::Context bctx = to_bapel_context(context_);
    ::UnificationState state = ::inherents::UnificationState::mk();
    std::vector<ir::IrType> expect_returns;
    bool parent_is_app_type = parent_term && parent_term->data.is(ir::IrTermData::Tag::app_type);
    std::optional<ir::IrType> opt_expect = expect_type ? std::make_optional(*expect_type) : std::nullopt;

    auto res = ::infer_term(&bctx, &state, &expect_returns, term, parent_is_app_type, &opt_expect);
    if (std::get<0>(res).has_value()) {
      err_ = *std::get<0>(res);
      return false;
    }
    *term = ::solve_term(&bctx, &state, &std::get<1>(res));
    return true;
  }

 private:
  Context context_;
  std::string err_;
};

} // namespace ts
