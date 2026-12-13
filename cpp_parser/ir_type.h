#pragma once

#include "bapel/compiler/ir.h"
#include <string>
#include <vector>

namespace ir {

using ::IrDecl;
using ::IrFunction;
using ::IrSignature;
using ::IrTraitImpl;
using IrTypeData = ::IrTypeData<::IrType>;
using StructField = ::NamedType<::IrType>;
using VariantTag = ::NamedType<::IrType>;
using ::FunctionArg;

inline std::string function_arg_to_string(const FunctionArg& a) {
  return ::ir_function_arg_to_string(const_cast<FunctionArg*>(&a));
}

inline std::string type_param_to_string(const ::TypeParam<::IrType>& tp) {
  return ::ir_type_param_to_string(const_cast<::TypeParam<::IrType>*>(&tp));
}

inline std::string type_to_string(const ::IrType& typ) {
  return ::ir_type_to_string(const_cast<::IrType*>(&typ));
}

inline ::IrType new_name_type(const std::string& name) {
  return ::inherents::IrType::new_name(bapel::global_ctx().region->copy_string(name));
}

inline ::IrType new_var_type(const std::string& var) {
  return ::inherents::IrType::new_var(bapel::global_ctx().region->copy_string(var));
}

inline ::IrType new_app_type(::IrType fun, ::IrType arg) {
  return ::inherents::IrType::new_app(bapel::global_ctx().region, std::move(fun), std::move(arg));
}

inline ::IrType new_array_type(::IrType elem, int64_t size) {
  return ::inherents::IrType::new_array(bapel::global_ctx().region, std::move(elem), size);
}

inline ::IrType new_function_type(::IrType arg, ::IrType ret) {
  return ::inherents::IrType::new_fun(bapel::global_ctx().region, std::move(arg), std::move(ret));
}

inline ::IrType new_tuple_type(std::vector<::IrType> elems) {
  if (elems.size() == 1) {
    return elems[0];
  }
  bapel::Vec<::IrType> v(bapel::global_ctx().region);
  for (auto& e : elems) v.push(std::move(e));
  return ::inherents::IrType::new_tuple(v);
}

inline ::IrType new_struct_type(std::vector<StructField> fields) {
  bapel::Vec<StructField> v(bapel::global_ctx().region);
  for (auto& f : fields) v.push(std::move(f));
  return ::inherents::IrType::new_struct(v);
}

inline ::IrType new_variant_type(std::vector<VariantTag> tags) {
  bapel::Vec<VariantTag> v(bapel::global_ctx().region);
  for (auto& t : tags) v.push(std::move(t));
  return ::inherents::IrType::new_variant(v);
}

inline ::IrType new_forall_type(::TypeParam<::IrType> tp, ::IrType body) {
  return ::inherents::IrType::new_forall(bapel::global_ctx().region, std::move(tp), std::move(body));
}

inline ::IrType new_lambda_type(std::string var, ::IrKind kind, ::IrType body) {
  auto* r = bapel::global_ctx().region;
  return ::inherents::IrType::new_lambda(r, r->copy_string(var), std::move(kind), std::move(body));
}

inline ::IrType new_mu_type(std::string var, ::IrKind kind, ::IrType body) {
  auto* r = bapel::global_ctx().region;
  return ::inherents::IrType::new_mu(r, r->copy_string(var), std::move(kind), std::move(body));
}

inline ::IrType forall_vars(const std::vector<::TypeParam<::IrType>>& params, ::IrType body) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<::TypeParam<::IrType>> v(r);
  for (const auto& p : params) v.push(p);
  return ::ir_forall_vars(r, &v, std::move(body));
}

inline ::IrType quantify_type(::IrType typ) {
  return ::ir_quantify_type(bapel::global_ctx().region, std::move(typ));
}

inline ::IrType lambda_vars(const std::vector<::TypeParam<::IrType>>& params, ::IrType body) {
  auto* r = bapel::global_ctx().region;
  bapel::Vec<::TypeParam<::IrType>> v(r);
  for (const auto& p : params) v.push(p);
  return ::ir_lambda_vars(r, &v, std::move(body));
}

inline bool equals_type(const ::IrType& t1, const ::IrType& t2) {
  return ::ir_type_equals(const_cast<::IrType*>(&t1), const_cast<::IrType*>(&t2));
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

