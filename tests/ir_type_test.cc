#include "tests/test_util.h"
#include "bapel/compiler/ir.h"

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
    auto tps = mk_vec<::TypeParam<::IrType>>({});
    auto t = ::inherents::IrType::mk_forall_vars(reg(), &tps, ::inherents::IrType::new_name(rstr("i8")));
    auto want = ::inherents::IrType::new_name(rstr("i8"));
    EXPECT_TRUE(::inherents::IrType::equals(&t, &want));
  }

  // Single param
  {
    auto tps = mk_vec<::TypeParam<::IrType>>({::TypeParam<::IrType>{rstr("a"), ::IrKind::mk_type_kind(), {}}});
    auto t = ::inherents::IrType::mk_forall_vars(reg(), &tps, ::inherents::IrType::new_var(rstr("a")));
    auto want = ::inherents::IrType::new_forall(
        reg(), ::TypeParam<::IrType>{rstr("a"), ::IrKind::mk_type_kind(), {}},
        ::inherents::IrType::new_var(rstr("a")));
    EXPECT_TRUE(::inherents::IrType::equals(&t, &want));
    EXPECT_EQ(::inherents::IrType::to_string(&t, reg()).view(), "forall ['a] 'a");
  }

  // Multiple params
  {
    auto tps = mk_vec<::TypeParam<::IrType>>({
        ::TypeParam<::IrType>{rstr("a"), ::IrKind::mk_type_kind(), {}},
        ::TypeParam<::IrType>{rstr("b"), ::IrKind::mk_type_kind(), {}}});
    auto t = ::inherents::IrType::mk_forall_vars(reg(), &tps,
        ::inherents::IrType::new_fun(reg(), ::inherents::IrType::new_var(rstr("a")), ::inherents::IrType::new_var(rstr("b"))));
    auto want = ::inherents::IrType::new_forall(
        reg(), ::TypeParam<::IrType>{rstr("a"), ::IrKind::mk_type_kind(), {}},
        ::inherents::IrType::new_forall(
            reg(), ::TypeParam<::IrType>{rstr("b"), ::IrKind::mk_type_kind(), {}},
            ::inherents::IrType::new_fun(reg(), ::inherents::IrType::new_var(rstr("a")), ::inherents::IrType::new_var(rstr("b")))));
    EXPECT_TRUE(::inherents::IrType::equals(&t, &want));
    EXPECT_EQ(::inherents::IrType::to_string(&t, reg()).view(), "forall ['a, 'b] 'a -> 'b");
  }
}

TEST(IrTypeTest, Formatting) {
  // Primitive types
  auto i32_t = ::inherents::IrType::new_name(rstr("i32"));
  auto a_t = ::inherents::IrType::new_var(rstr("a"));
  auto qa_t = ::inherents::IrType::new_var(rstr("'a"));
  EXPECT_EQ(::inherents::IrType::to_string(&i32_t, reg()).view(), "i32");
  EXPECT_EQ(::inherents::IrType::to_string(&a_t, reg()).view(), "'a");
  EXPECT_EQ(::inherents::IrType::to_string(&qa_t, reg()).view(), "'a");

  // Tuple types
  auto unit_t = ::inherents::IrType::new_tuple(mk_vec<::IrType>({}));
  auto pair_t = ::inherents::IrType::new_tuple(mk_vec<::IrType>({
      ::inherents::IrType::new_name(rstr("i8")),
      ::inherents::IrType::new_name(rstr("i16"))}));
  EXPECT_EQ(::inherents::IrType::to_string(&unit_t, reg()).view(), "()");
  EXPECT_EQ(::inherents::IrType::to_string(&pair_t, reg()).view(), "(i8, i16)");

  // Struct types
  {
    auto st = ::inherents::IrType::new_struct(mk_vec<::NamedType<::IrType>>({
        {rstr("x"), Global::alloc<::IrType>(::inherents::IrType::new_name(rstr("i32")))},
        {rstr("y"), Global::alloc<::IrType>(::inherents::IrType::new_name(rstr("i32")))}}));
    EXPECT_EQ(::inherents::IrType::to_string(&st, reg()).view(), "struct{x: i32, y: i32}");
  }

  // Variant types
  {
    auto vt = ::inherents::IrType::new_variant(mk_vec<::NamedType<::IrType>>({
        {rstr("none"), Global::alloc<::IrType>(::inherents::IrType::new_tuple(mk_vec<::IrType>({})))},
        {rstr("some"), Global::alloc<::IrType>(::inherents::IrType::new_name(rstr("i64")))}}));
    EXPECT_EQ(::inherents::IrType::to_string(&vt, reg()).view(), "variant{none (), some i64}");
  }

  // Mu types
  {
    auto t = ::inherents::IrType::new_mu(
        reg(), rstr("self"), ::IrKind::mk_type_kind(),
        ::inherents::IrType::new_tuple(mk_vec<::IrType>({
            ::inherents::IrType::new_name(rstr("i64")),
            ::inherents::IrType::new_var(rstr("self"))})));
    EXPECT_EQ(::inherents::IrType::to_string(&t, reg()).view(), "mu 'self. (i64, 'self)");
  }
}

TEST(IrTypeTest, SubstituteType) {
  auto va = ::inherents::IrType::new_var(rstr("a"));
  auto vb = ::inherents::IrType::new_var(rstr("b"));
  auto i32_t = ::inherents::IrType::new_name(rstr("i32"));
  auto i64_t = ::inherents::IrType::new_name(rstr("i64"));

  // Simple substitution
  {
    auto t = ::inherents::IrType::new_var(rstr("a"));
    auto res = ::ir_substitute_type(reg(), &t, &va, &i32_t);
    EXPECT_TRUE(::inherents::IrType::equals(&res, &i32_t));
  }

  // Shadowing in ForallType
  {
    auto t = ::inherents::IrType::new_forall(
        reg(), ::TypeParam<::IrType>{rstr("a"), ::IrKind::mk_type_kind(), {}},
        ::inherents::IrType::new_var(rstr("a")));
    auto res = ::ir_substitute_type(reg(), &t, &va, &i32_t);
    EXPECT_TRUE(::inherents::IrType::equals(&res, &t));
  }

  // Capture avoidance in ForallType: forall ['b] 'a -> ('a, 'b) substituted with ['a -> 'b]
  {
    auto inner = ::inherents::IrType::new_forall(
        reg(), ::TypeParam<::IrType>{rstr("b"), ::IrKind::mk_type_kind(), {}},
        ::inherents::IrType::new_fun(
            reg(), ::inherents::IrType::new_var(rstr("a")),
            ::inherents::IrType::new_tuple(mk_vec<::IrType>({
                ::inherents::IrType::new_var(rstr("a")),
                ::inherents::IrType::new_var(rstr("b"))}))));
    auto res = ::ir_substitute_type(reg(), &inner, &va, &vb);
    // 'b' in the inner quantifier should be alpha-renamed to 'c' to prevent capturing 'b'
    EXPECT_EQ(::inherents::IrType::to_string(&res, reg()).view(), "forall ['c] 'b -> ('b, 'c)");
  }

  // Shadowing in LambdaType
  {
    auto t = ::inherents::IrType::new_lambda(reg(), rstr("a"), ::IrKind::mk_type_kind(), ::inherents::IrType::new_var(rstr("a")));
    auto res = ::ir_substitute_type(reg(), &t, &va, &i32_t);
    EXPECT_TRUE(::inherents::IrType::equals(&res, &t));
  }

  // Capture avoidance in LambdaType
  {
    auto t = ::inherents::IrType::new_lambda(reg(), rstr("b"), ::IrKind::mk_type_kind(), ::inherents::IrType::new_var(rstr("a")));
    auto res = ::ir_substitute_type(reg(), &t, &va, &vb);
    EXPECT_EQ(::inherents::IrType::to_string(&res, reg()).view(), "fun (c) ('b)");
  }

  // Free variable substitution in MuType
  {
    auto t = ::inherents::IrType::new_mu(
        reg(), rstr("self"), ::IrKind::mk_type_kind(),
        ::inherents::IrType::new_tuple(mk_vec<::IrType>({
            ::inherents::IrType::new_var(rstr("a")),
            ::inherents::IrType::new_var(rstr("self"))})));
    auto res = ::ir_substitute_type(reg(), &t, &va, &i64_t);
    auto want = ::inherents::IrType::new_mu(
        reg(), rstr("self"), ::IrKind::mk_type_kind(),
        ::inherents::IrType::new_tuple(mk_vec<::IrType>({
            ::inherents::IrType::new_name(rstr("i64")),
            ::inherents::IrType::new_var(rstr("self"))})));
    EXPECT_TRUE(::inherents::IrType::equals(&res, &want));
  }

  // Shadowing in MuType
  {
    auto t = ::inherents::IrType::new_mu(reg(), rstr("a"), ::IrKind::mk_type_kind(), ::inherents::IrType::new_var(rstr("a")));
    auto res = ::ir_substitute_type(reg(), &t, &va, &i32_t);
    EXPECT_TRUE(::inherents::IrType::equals(&res, &t));
  }

  // Capture avoidance in MuType: mu 'b. ('a, 'b) substituted with ['a -> 'b]
  {
    auto t = ::inherents::IrType::new_mu(
        reg(), rstr("b"), ::IrKind::mk_type_kind(),
        ::inherents::IrType::new_tuple(mk_vec<::IrType>({
            ::inherents::IrType::new_var(rstr("a")),
            ::inherents::IrType::new_var(rstr("b"))})));
    auto res = ::ir_substitute_type(reg(), &t, &va, &vb);
    EXPECT_EQ(::inherents::IrType::to_string(&res, reg()).view(), "mu 'c. ('b, 'c)");
  }
}

TEST(IrTypeTest, MuTypeEquality) {
  auto t1 = ::inherents::IrType::new_mu(
      reg(), rstr("self"), ::IrKind::mk_type_kind(),
      ::inherents::IrType::new_tuple(mk_vec<::IrType>({
          ::inherents::IrType::new_name(rstr("i64")),
          ::inherents::IrType::new_var(rstr("self"))})));
  auto t2 = ::inherents::IrType::new_mu(
      reg(), rstr("self"), ::IrKind::mk_type_kind(),
      ::inherents::IrType::new_tuple(mk_vec<::IrType>({
          ::inherents::IrType::new_name(rstr("i64")),
          ::inherents::IrType::new_var(rstr("self"))})));
  auto t3 = ::inherents::IrType::new_mu(
      reg(), rstr("other"), ::IrKind::mk_type_kind(),
      ::inherents::IrType::new_tuple(mk_vec<::IrType>({
          ::inherents::IrType::new_name(rstr("i64")),
          ::inherents::IrType::new_var(rstr("other"))})));
  auto t4 = ::inherents::IrType::new_mu(
      reg(), rstr("self"), ::IrKind::mk_type_kind(),
      ::inherents::IrType::new_tuple(mk_vec<::IrType>({
          ::inherents::IrType::new_name(rstr("i32")),
          ::inherents::IrType::new_var(rstr("self"))})));

  EXPECT_TRUE(::inherents::IrType::equals(&t1, &t2));
  EXPECT_FALSE(::inherents::IrType::equals(&t1, &t3));
  EXPECT_FALSE(::inherents::IrType::equals(&t1, &t4));
}
