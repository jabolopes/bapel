#pragma once

#include "ir_base.h"

namespace ir {

using IrTypeData = ::IrTypeData<::IrType>;
using StructField = ::NamedType<::IrType>;
using VariantTag = ::NamedType<::IrType>;
using ::FunctionArg;

inline IrType type_app_fun(const IrType& typ) {
  return ::inherents::IrType::app_fun(const_cast<IrType*>(&typ));
}

inline std::vector<IrType> type_app_args(const IrType& typ) {
  auto v = ::inherents::IrType::app_args(const_cast<IrType*>(&typ), bapel::global_ctx().region);
  std::vector<IrType> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.push_back(v.at(i));
  return out;
}

inline std::vector<StructField> type_fields(const IrType& typ) {
  auto v = ::ir_type_fields(const_cast<IrType*>(&typ));
  std::vector<StructField> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.push_back(v.at(i));
  return out;
}

inline std::vector<IrType> type_elems(const IrType& typ) {
  auto v = ::ir_type_elems(const_cast<IrType*>(&typ));
  std::vector<IrType> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.push_back(v.at(i));
  return out;
}

inline std::vector<VariantTag> type_tags(const IrType& typ) {
  auto v = ::ir_type_tags(const_cast<IrType*>(&typ));
  std::vector<VariantTag> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.push_back(v.at(i));
  return out;
}

inline std::vector<std::string> type_field_ids(const IrType& typ) {
  auto v = ::ir_type_field_ids(bapel::global_ctx().region, const_cast<IrType*>(&typ));
  std::vector<std::string> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.emplace_back(v.at(i).view());
  return out;
}

inline std::vector<std::string> type_tag_ids(const IrType& typ) {
  auto v = ::ir_type_tag_ids(bapel::global_ctx().region, const_cast<IrType*>(&typ));
  std::vector<std::string> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.emplace_back(v.at(i).view());
  return out;
}

inline std::vector<std::string> type_lambda_vars(const IrType& typ) {
  auto v = ::inherents::IrType::lambda_vars(const_cast<IrType*>(&typ), bapel::global_ctx().region);
  std::vector<std::string> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.emplace_back(v.at(i).view());
  return out;
}

inline IrType type_lambda_body(const IrType& typ) {
  return ::inherents::IrType::lambda_body(const_cast<IrType*>(&typ));
}

inline std::vector<TypeParam> type_forall_type_params(const IrType& typ) {
  auto v = ::inherents::IrType::forall_type_params(const_cast<IrType*>(&typ), bapel::global_ctx().region);
  std::vector<TypeParam> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.push_back(v.at(i));
  return out;
}

inline std::vector<std::string> type_forall_vars(const IrType& typ) {
  auto v = ::inherents::IrType::forall_vars(const_cast<IrType*>(&typ), bapel::global_ctx().region);
  std::vector<std::string> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.emplace_back(v.at(i).view());
  return out;
}

inline IrType type_forall_body(const IrType& typ) {
  return ::inherents::IrType::forall_body(const_cast<IrType*>(&typ));
}

inline std::string type_trait_name(const IrType& typ) {
  return std::string(::inherents::IrType::base_name(const_cast<IrType*>(&typ)));
}

inline std::string struct_field_to_string(const StructField& f) {
  return ::ir_struct_field_to_string(const_cast<StructField*>(&f));
}

inline std::string variant_tag_to_string(const VariantTag& t) {
  return ::ir_variant_tag_to_string(const_cast<VariantTag*>(&t));
}

inline std::string function_arg_to_string(const FunctionArg& a) {
  return ::ir_function_arg_to_string(const_cast<FunctionArg*>(&a));
}

inline std::string type_param_to_string(const TypeParam& tp) {
  return ::ir_type_param_to_string(const_cast<TypeParam*>(&tp));
}

inline std::string type_to_string(const IrType& typ) {
  return ::ir_type_to_string(const_cast<IrType*>(&typ));
}

inline IrType new_name_type(const std::string& name) {
  return ::inherents::IrType::new_name(bapel::global_ctx().region->copy_string(name));
}

inline IrType new_var_type(const std::string& var) {
  return ::inherents::IrType::new_var(bapel::global_ctx().region->copy_string(var));
}

inline IrType new_exist_var_type(int64_t evar) {
  return ::inherents::IrType::new_exist_var(evar);
}

inline IrType new_app_type(IrType fun, IrType arg) {
  return ::inherents::IrType::new_app(bapel::global_ctx().region, std::move(fun), std::move(arg));
}

inline IrType new_array_type(IrType elem, int64_t size) {
  return ::inherents::IrType::new_array(bapel::global_ctx().region, std::move(elem), size);
}

inline IrType new_function_type(IrType arg, IrType ret) {
  return ::inherents::IrType::new_fun(bapel::global_ctx().region, std::move(arg), std::move(ret));
}

inline IrType new_tuple_type(std::vector<IrType> elems) {
  if (elems.size() == 1) {
    return elems[0];
  }
  bapel::Vec<IrType> v(bapel::global_ctx().region);
  for (auto& e : elems) v.push(std::move(e));
  return ::inherents::IrType::new_tuple(v);
}

inline IrType new_struct_type(std::vector<StructField> fields) {
  bapel::Vec<StructField> v(bapel::global_ctx().region);
  for (auto& f : fields) v.push(std::move(f));
  return ::inherents::IrType::new_struct(v);
}

inline IrType new_variant_type(std::vector<VariantTag> tags) {
  bapel::Vec<VariantTag> v(bapel::global_ctx().region);
  for (auto& t : tags) v.push(std::move(t));
  return ::inherents::IrType::new_variant(v);
}

inline IrType new_forall_type(TypeParam tp, IrType body) {
  return ::inherents::IrType::new_forall(bapel::global_ctx().region, std::move(tp), std::move(body));
}

inline IrType new_lambda_type(std::string var, IrKind kind, IrType body) {
  auto* r = bapel::global_ctx().region;
  return ::inherents::IrType::new_lambda(r, r->copy_string(var), std::move(kind), std::move(body));
}

inline IrType new_mu_type(std::string var, IrKind kind, IrType body) {
  auto* r = bapel::global_ctx().region;
  return ::inherents::IrType::new_mu(r, r->copy_string(var), std::move(kind), std::move(body));
}

inline IrType apply_types(IrType fun, const std::vector<IrType>& args) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<IrType> v(r);
  for (const auto& a : args) v.push(a);
  return ::ir_apply_types(r, std::move(fun), &v);
}

inline IrType forall_vars(const std::vector<TypeParam>& params, IrType body) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<TypeParam> v(r);
  for (const auto& p : params) v.push(p);
  return ::ir_forall_vars(r, &v, std::move(body));
}

inline std::vector<TypeParam> get_free_type_vars(const IrType& typ) {
  auto v = ::ir_get_free_type_vars(bapel::global_ctx().region, const_cast<IrType*>(&typ));
  std::vector<TypeParam> out;
  out.reserve(static_cast<size_t>(v.size()));
  for (int64_t i = 0; i < v.size(); ++i) out.push_back(v.at(i));
  return out;
}

inline IrType quantify_type(IrType typ) {
  return ::ir_quantify_type(bapel::global_ctx().region, std::move(typ));
}

inline IrType lambda_vars(const std::vector<TypeParam>& params, IrType body) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<TypeParam> v(r);
  for (const auto& p : params) v.push(p);
  return ::ir_lambda_vars(r, &v, std::move(body));
}

inline bool equals_type(const IrType& t1, const IrType& t2) {
  return ::ir_type_equals(const_cast<IrType*>(&t1), const_cast<IrType*>(&t2));
}

inline bool equals_named_type(const StructField& f1, const StructField& f2) {
  return ::ir_named_type_equals(const_cast<StructField*>(&f1), const_cast<StructField*>(&f2));
}

inline IrType operator_type(const std::string& id) {
  return ::ir_operator_type(bapel::global_ctx().region, std::string_view(id));
}

} // namespace ir

inline bool operator==(const ::IrType& t1, const ::IrType& t2) {
  return ::ir_type_equals(const_cast<::IrType*>(&t1), const_cast<::IrType*>(&t2));
}

inline bool operator!=(const ::IrType& t1, const ::IrType& t2) {
  return !(t1 == t2);
}

inline bool operator==(const ::NamedType<::IrType>& f1, const ::NamedType<::IrType>& f2) {
  return ::ir_named_type_equals(const_cast<::NamedType<::IrType>*>(&f1), const_cast<::NamedType<::IrType>*>(&f2));
}

inline bool operator!=(const ::NamedType<::IrType>& f1, const ::NamedType<::IrType>& f2) {
  return !(f1 == f2);
}

inline bool operator==(const ::TypeParam<::IrType>& tp1, const ::TypeParam<::IrType>& tp2) {
  return ::ir_type_param_equals(const_cast<::TypeParam<::IrType>*>(&tp1), const_cast<::TypeParam<::IrType>*>(&tp2));
}

inline bool operator!=(const ::TypeParam<::IrType>& tp1, const ::TypeParam<::IrType>& tp2) {
  return !(tp1 == tp2);
}

#include "ir_substitute_type.h"
