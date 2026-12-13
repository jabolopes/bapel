#pragma once

#include "ir_type.h"

namespace ir {

using IrTermData = ::IrTermData<::IrTerm>;
using MatchArm = ::MatchArm<::IrTerm>;
using LabelValue = ::LabelValue<::IrTerm>;

inline bool is_wildcard_arm(const MatchArm& arm) {
  return arm.tag.view() == "_";
}

inline std::pair<IrTerm, std::vector<IrType>> term_app_types(const IrTerm& term) {
  auto res = ::inherents::IrTerm::app_types(const_cast<IrTerm*>(&term), bapel::global_ctx().region);
  auto& v = std::get<1>(res);
  std::vector<IrType> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.push_back(v.at(i));
  return {std::move(std::get<0>(res)), std::move(out)};
}

inline std::tuple<IrTerm, std::vector<IrType>, IrTerm> term_app_args(const IrTerm& term) {
  auto res = ::inherents::IrTerm::app_args(const_cast<IrTerm*>(&term), bapel::global_ctx().region);
  auto& v = std::get<1>(res);
  std::vector<IrType> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.push_back(v.at(i));
  return {std::move(std::get<0>(res)), std::move(out), std::move(std::get<2>(res))};
}

inline std::tuple<std::vector<TypeParam>, std::vector<FunctionArg>, IrTerm> term_to_function(const IrTerm& term) {
  auto res = ::inherents::IrTerm::to_function(const_cast<IrTerm*>(&term), bapel::global_ctx().region);
  auto& tps = std::get<0>(res);
  auto& args = std::get<1>(res);
  std::vector<TypeParam> out_tps;
  out_tps.reserve(static_cast<size_t>(tps.size()));
  for (int64_t i = 0; i < tps.size(); ++i) out_tps.push_back(tps.at(i));
  std::vector<FunctionArg> out_args;
  out_args.reserve(static_cast<size_t>(args.size()));
  for (int64_t i = 0; i < args.size(); ++i) out_args.push_back(args.at(i));
  return {std::move(out_tps), std::move(out_args), std::move(std::get<2>(res))};
}

inline std::string term_to_string(const IrTerm& term) {
  return ::inherents::IrTerm::to_bpl_string(const_cast<IrTerm*>(&term));
}

inline IrTerm new_var_term(const std::string& id) {
  return ::inherents::IrTerm::new_var(bapel::global_ctx().region->copy_string(id));
}

inline IrTerm new_const_term(IrLiteral literal) {
  return ::inherents::IrTerm::new_const(std::move(literal));
}

inline IrTerm new_let_term(std::string var, std::optional<IrType> var_type, IrTerm value) {
  auto* r = bapel::global_ctx().region;
  return ::inherents::IrTerm::new_let(r, r->copy_string(var), std::move(var_type), std::move(value), std::nullopt, Pos{});
}

inline IrTerm new_assign_term(IrTerm ret, IrTerm arg) {
  return ::inherents::IrTerm::new_assign(bapel::global_ctx().region, std::move(arg), std::move(ret), std::nullopt, Pos{});
}

inline IrTerm new_block_term(std::vector<IrTerm> terms) {
  bapel::Vec<IrTerm> v(bapel::global_ctx().region);
  for (auto& t : terms) v.push(std::move(t));
  return ::inherents::IrTerm::new_block(v, std::nullopt, Pos{});
}

inline IrTerm new_return_term(IrTerm expr) {
  return ::inherents::IrTerm::new_return(bapel::global_ctx().region, std::move(expr), std::nullopt, Pos{});
}

inline IrTerm new_tuple_term(std::vector<IrTerm> elems) {
  if (elems.size() == 1) {
    return elems[0];
  }
  bapel::Vec<IrTerm> v(bapel::global_ctx().region);
  for (auto& e : elems) v.push(std::move(e));
  return ::inherents::IrTerm::new_tuple(v);
}

inline IrTerm new_struct_term(std::vector<LabelValue> values) {
  bapel::Vec<LabelValue> v(bapel::global_ctx().region);
  for (auto& lv : values) v.push(std::move(lv));
  return ::inherents::IrTerm::new_struct(v, std::nullopt, Pos{});
}

inline IrTerm new_injection_term(IrType vtype, std::string tag, IrTerm value, std::optional<int64_t> tag_idx = std::nullopt) {
  auto* r = bapel::global_ctx().region;
  return ::inherents::IrTerm::new_injection(r, std::move(vtype), r->copy_string(tag), std::move(value), tag_idx, std::nullopt, Pos{});
}

inline IrTerm new_app_term(IrTerm fun, IrTerm arg) {
  return ::inherents::IrTerm::new_app_term(bapel::global_ctx().region, std::move(fun), std::move(arg), std::nullopt, Pos{});
}

inline IrTerm new_app_type_term(IrTerm fun, IrType arg) {
  return ::inherents::IrTerm::new_app_type(bapel::global_ctx().region, std::move(fun), std::move(arg), std::nullopt, Pos{});
}

inline IrTerm new_projection_term(IrTerm term, std::string label) {
  auto* r = bapel::global_ctx().region;
  return ::inherents::IrTerm::new_projection(r, std::move(term), r->copy_string(label), std::nullopt, std::nullopt, Pos{});
}

inline IrTerm new_lambda_term(FunctionArg arg, IrTerm body) {
  return ::inherents::IrTerm::new_lambda(bapel::global_ctx().region, std::move(arg), std::move(body), std::nullopt, Pos{});
}

inline IrTerm new_match_term(IrTerm term, std::vector<MatchArm> arms) {
  bapel::Vec<MatchArm> v(bapel::global_ctx().region);
  for (auto& a : arms) v.push(std::move(a));
  return ::inherents::IrTerm::new_match(bapel::global_ctx().region, std::move(term), v, std::nullopt, Pos{});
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
  auto* r = bapel::global_ctx().region;
  return ::inherents::IrTerm::new_region(r, r->copy_string(name), r->copy_string(parent), std::move(body), std::nullopt, Pos{});
}

} // namespace ir
