#pragma once

#include "ir_type.h"

namespace ir {

using IrTermData = ::IrTermData<::IrTerm>;
using MatchArm = ::MatchArm<::IrTerm>;
using LabelValue = ::LabelValue<::IrTerm>;

inline bool is_wildcard_arm(const MatchArm& arm) {
  return arm.tag == "_";
}

inline std::pair<IrTerm, std::vector<IrType>> term_app_types(const IrTerm& term) {
  auto res = ::inherents::IrTerm::app_types(const_cast<IrTerm*>(&term));
  return {std::move(std::get<0>(res)), std::move(std::get<1>(res))};
}

inline std::tuple<IrTerm, std::vector<IrType>, IrTerm> term_app_args(const IrTerm& term) {
  return ::inherents::IrTerm::app_args(const_cast<IrTerm*>(&term));
}

inline std::tuple<std::vector<TypeParam>, std::vector<FunctionArg>, IrTerm> term_to_function(const IrTerm& term) {
  return ::inherents::IrTerm::to_function(const_cast<IrTerm*>(&term));
}

inline std::string term_to_string(const IrTerm& term) {
  return ::inherents::IrTerm::to_bpl_string(const_cast<IrTerm*>(&term));
}

inline IrTerm new_var_term(const std::string& id) {
  return ::inherents::IrTerm::new_var(id);
}

inline IrTerm new_const_term(IrLiteral literal) {
  return ::inherents::IrTerm::new_const(std::move(literal));
}

inline IrTerm new_let_term(std::string var, std::optional<IrType> var_type, IrTerm value) {
  return ::inherents::IrTerm::new_let(bapel::global_ctx().region, std::move(var), std::move(var_type), std::move(value), std::nullopt, Pos{});
}

inline IrTerm new_assign_term(IrTerm ret, IrTerm arg) {
  return ::inherents::IrTerm::new_assign(bapel::global_ctx().region, std::move(arg), std::move(ret), std::nullopt, Pos{});
}

inline IrTerm new_block_term(std::vector<IrTerm> terms) {
  return ::inherents::IrTerm::new_block(std::move(terms), std::nullopt, Pos{});
}

inline IrTerm new_return_term(IrTerm expr) {
  return ::inherents::IrTerm::new_return(bapel::global_ctx().region, std::move(expr), std::nullopt, Pos{});
}

inline IrTerm new_tuple_term(std::vector<IrTerm> elems) {
  if (elems.size() == 1) {
    return elems[0];
  }
  return ::inherents::IrTerm::new_tuple(std::move(elems));
}

inline IrTerm new_struct_term(std::vector<LabelValue> values) {
  return ::inherents::IrTerm::new_struct(std::move(values), std::nullopt, Pos{});
}

inline IrTerm new_injection_term(IrType vtype, std::string tag, IrTerm value, std::optional<int64_t> tag_idx = std::nullopt) {
  return ::inherents::IrTerm::new_injection(bapel::global_ctx().region, std::move(vtype), std::move(tag), std::move(value), tag_idx, std::nullopt, Pos{});
}

inline IrTerm new_app_term(IrTerm fun, IrTerm arg) {
  return ::inherents::IrTerm::new_app_term(bapel::global_ctx().region, std::move(fun), std::move(arg), std::nullopt, Pos{});
}

inline IrTerm new_app_type_term(IrTerm fun, IrType arg) {
  return ::inherents::IrTerm::new_app_type(bapel::global_ctx().region, std::move(fun), std::move(arg), std::nullopt, Pos{});
}

inline IrTerm new_projection_term(IrTerm term, std::string label) {
  return ::inherents::IrTerm::new_projection(bapel::global_ctx().region, std::move(term), std::move(label), std::nullopt, std::nullopt, Pos{});
}

inline IrTerm new_lambda_term(FunctionArg arg, IrTerm body) {
  return ::inherents::IrTerm::new_lambda(bapel::global_ctx().region, std::move(arg), std::move(body), std::nullopt, Pos{});
}

inline IrTerm new_match_term(IrTerm term, std::vector<MatchArm> arms) {
  return ::inherents::IrTerm::new_match(bapel::global_ctx().region, std::move(term), std::move(arms), std::nullopt, Pos{});
}

inline IrTerm new_type_abs_term(TypeParam tp, IrTerm body) {
  return ::inherents::IrTerm::new_type_abs(bapel::global_ctx().region, std::move(tp), std::move(body), std::nullopt, Pos{});
}

inline IrTerm new_loop_term(IrTerm body) {
  return ::inherents::IrTerm::new_loop(bapel::global_ctx().region, std::move(body), std::nullopt, Pos{});
}

inline IrTerm new_break_term() {
  return ::inherents::IrTerm::new_break(std::nullopt, Pos{});
}

inline IrTerm new_continue_term() {
  return ::inherents::IrTerm::new_continue(std::nullopt, Pos{});
}

inline IrTerm new_try_term(IrTerm expr) {
  return ::inherents::IrTerm::new_try(bapel::global_ctx().region, std::move(expr), std::nullopt, Pos{});
}

inline IrTerm new_region_term(std::string name, std::string parent, IrTerm body) {
  return ::inherents::IrTerm::new_region(bapel::global_ctx().region, std::move(name), std::move(parent), std::move(body), std::nullopt, Pos{});
}

} // namespace ir
