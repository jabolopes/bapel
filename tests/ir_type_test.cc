#include "tests/test_util.h"
#include "bapel/compiler/ir.h"

using namespace ::modules::bapel_core;
using namespace ::modules::bapel_compiler_ir;
using namespace ::modules::bapel_compiler_ast;

static bapel::Region* reg() { return bapel::global_ctx().region; }
static ::String rstr(const char* s) { return reg()->copy_string(s); }

template <typename T>
static bapel::Vec<T> mk_vec(std::initializer_list<T> items) {
  bapel::Vec<T> v(reg());
  for (const auto& x : items) v.push(x);
  return v;
}

TEST(IrTypeTest, ForallVars) {
  // Empty params
  {
    auto tps = mk_vec<TypeParam<IrType>>({});
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::mk_forall_vars(reg(), &tps, ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i8")));
    auto want = ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i8"));
    EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&t, &want));
  }

  // Single param
  {
    auto tps = mk_vec<TypeParam<IrType>>({TypeParam<IrType>{rstr("a"), IrKind::mk_type_kind(), {}}});
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::mk_forall_vars(reg(), &tps, ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")));
    auto want = ::modules::bapel_compiler_ir::inherents::IrType::new_forall(
        reg(), TypeParam<IrType>{rstr("a"), IrKind::mk_type_kind(), {}},
        ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")));
    EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&t, &want));
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&t, reg()).view(), "forall ['a] 'a");
  }

  // Multiple params
  {
    auto tps = mk_vec<TypeParam<IrType>>({
        TypeParam<IrType>{rstr("a"), IrKind::mk_type_kind(), {}},
        TypeParam<IrType>{rstr("b"), IrKind::mk_type_kind(), {}}});
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::mk_forall_vars(reg(), &tps,
        ::modules::bapel_compiler_ir::inherents::IrType::new_fun(reg(), ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")), ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("b"))));
    auto want = ::modules::bapel_compiler_ir::inherents::IrType::new_forall(
        reg(), TypeParam<IrType>{rstr("a"), IrKind::mk_type_kind(), {}},
        ::modules::bapel_compiler_ir::inherents::IrType::new_forall(
            reg(), TypeParam<IrType>{rstr("b"), IrKind::mk_type_kind(), {}},
            ::modules::bapel_compiler_ir::inherents::IrType::new_fun(reg(), ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")), ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("b")))));
    EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&t, &want));
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&t, reg()).view(), "forall ['a, 'b] 'a -> 'b");
  }
}

TEST(IrTypeTest, Formatting) {
  // Primitive types
  auto i32_t = ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i32"));
  auto a_t = ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a"));
  auto qa_t = ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("'a"));
  EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&i32_t, reg()).view(), "i32");
  EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&a_t, reg()).view(), "'a");
  EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&qa_t, reg()).view(), "'a");

  // Tuple types
  auto unit_t = ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({}));
  auto pair_t = ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
      ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i8")),
      ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i16"))}));
  EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&unit_t, reg()).view(), "()");
  EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&pair_t, reg()).view(), "(i8, i16)");

  // Struct types
  {
    auto st = ::modules::bapel_compiler_ir::inherents::IrType::new_struct(mk_vec<NamedType<IrType>>({
        {rstr("x"), ::modules::bapel_region::global_alloc<IrType>(::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i32")))},
        {rstr("y"), ::modules::bapel_region::global_alloc<IrType>(::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i32")))}}));
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&st, reg()).view(), "struct{x: i32, y: i32}");
  }

  // Variant types
  {
    auto vt = ::modules::bapel_compiler_ir::inherents::IrType::new_variant(mk_vec<NamedType<IrType>>({
        {rstr("none"), ::modules::bapel_region::global_alloc<IrType>(::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({})))},
        {rstr("some"), ::modules::bapel_region::global_alloc<IrType>(::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i64")))}}));
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&vt, reg()).view(), "variant{none (), some i64}");
  }

  // Mu types
  {
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
        reg(), rstr("self"), IrKind::mk_type_kind(),
        ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
            ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i64")),
            ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("self"))})));
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&t, reg()).view(), "mu 'self. (i64, 'self)");
  }
}

TEST(IrTypeTest, SubstituteType) {
  auto va = ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a"));
  auto vb = ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("b"));
  auto i32_t = ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i32"));
  auto i64_t = ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i64"));

  // Simple substitution
  {
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a"));
    auto res = ir_substitute_type(reg(), &t, &va, &i32_t);
    EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&res, &i32_t));
  }

  // Shadowing in ForallType
  {
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::new_forall(
        reg(), TypeParam<IrType>{rstr("a"), IrKind::mk_type_kind(), {}},
        ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")));
    auto res = ir_substitute_type(reg(), &t, &va, &i32_t);
    EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&res, &t));
  }

  // Capture avoidance in ForallType: forall ['b] 'a -> ('a, 'b) substituted with ['a -> 'b]
  {
    auto inner = ::modules::bapel_compiler_ir::inherents::IrType::new_forall(
        reg(), TypeParam<IrType>{rstr("b"), IrKind::mk_type_kind(), {}},
        ::modules::bapel_compiler_ir::inherents::IrType::new_fun(
            reg(), ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")),
            ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
                ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")),
                ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("b"))}))));
    auto res = ir_substitute_type(reg(), &inner, &va, &vb);
    // 'b' in the inner quantifier should be alpha-renamed to 'c' to prevent capturing 'b'
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&res, reg()).view(), "forall ['c] 'b -> ('b, 'c)");
  }

  // Shadowing in LambdaType
  {
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::new_lambda(reg(), rstr("a"), IrKind::mk_type_kind(), ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")));
    auto res = ir_substitute_type(reg(), &t, &va, &i32_t);
    EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&res, &t));
  }

  // Capture avoidance in LambdaType
  {
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::new_lambda(reg(), rstr("b"), IrKind::mk_type_kind(), ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")));
    auto res = ir_substitute_type(reg(), &t, &va, &vb);
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&res, reg()).view(), "fun (c) ('b)");
  }

  // Capture avoidance in IrType::substitute_var for LambdaType and MuType
  {
    auto body = ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
        ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")),
        ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("b"))}));
    auto lam = ::modules::bapel_compiler_ir::inherents::IrType::new_lambda(
        reg(), rstr("b"), IrKind::mk_type_kind(), body);
    auto lam_res = ::modules::bapel_compiler_ir::inherents::IrType::substitute_var(
        &lam, reg(), rstr("a"), &vb);
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&lam_res, reg()).view(),
              "fun (b_) (('b, 'b_))");

    auto mu = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
        reg(), rstr("b"), IrKind::mk_type_kind(), body);
    auto mu_res = ::modules::bapel_compiler_ir::inherents::IrType::substitute_var(
        &mu, reg(), rstr("a"), &vb);
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&mu_res, reg()).view(),
              "mu 'b_. ('b, 'b_)");
  }

  // Free variable substitution in MuType
  {
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
        reg(), rstr("self"), IrKind::mk_type_kind(),
        ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
            ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")),
            ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("self"))})));
    auto res = ir_substitute_type(reg(), &t, &va, &i64_t);
    auto want = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
        reg(), rstr("self"), IrKind::mk_type_kind(),
        ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
            ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i64")),
            ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("self"))})));
    EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&res, &want));
  }

  // Shadowing in MuType
  {
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(reg(), rstr("a"), IrKind::mk_type_kind(), ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")));
    auto res = ir_substitute_type(reg(), &t, &va, &i32_t);
    EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&res, &t));
  }

  // Capture avoidance in MuType: mu 'b. ('a, 'b) substituted with ['a -> 'b]
  {
    auto t = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
        reg(), rstr("b"), IrKind::mk_type_kind(),
        ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
            ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("a")),
            ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("b"))})));
    auto res = ir_substitute_type(reg(), &t, &va, &vb);
    EXPECT_EQ(::modules::bapel_compiler_ir::inherents::IrType::to_string(&res, reg()).view(), "mu 'c. ('b, 'c)");
  }
}

TEST(IrTypeTest, MuTypeEquality) {
  auto t1 = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
      reg(), rstr("self"), IrKind::mk_type_kind(),
      ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
          ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i64")),
          ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("self"))})));
  auto t2 = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
      reg(), rstr("self"), IrKind::mk_type_kind(),
      ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
          ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i64")),
          ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("self"))})));
  auto t3 = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
      reg(), rstr("other"), IrKind::mk_type_kind(),
      ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
          ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i64")),
          ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("other"))})));
  auto t4 = ::modules::bapel_compiler_ir::inherents::IrType::new_mu(
      reg(), rstr("self"), IrKind::mk_type_kind(),
      ::modules::bapel_compiler_ir::inherents::IrType::new_tuple(mk_vec<IrType>({
          ::modules::bapel_compiler_ir::inherents::IrType::new_name(rstr("i32")),
          ::modules::bapel_compiler_ir::inherents::IrType::new_var(rstr("self"))})));

  EXPECT_TRUE(::modules::bapel_compiler_ir::inherents::IrType::equals(&t1, &t2));
  EXPECT_FALSE(::modules::bapel_compiler_ir::inherents::IrType::equals(&t1, &t3));
  EXPECT_FALSE(::modules::bapel_compiler_ir::inherents::IrType::equals(&t1, &t4));
}
