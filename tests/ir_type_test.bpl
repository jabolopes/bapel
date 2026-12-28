module tests.ir_type_test

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
  tests.test_util
}

fn mk_tp ['r: Region](reg: RegionHandle 'r, name: String Static) -> TypeParam 'r (IrType 'r) {
  let bounds: Vec 'r (IrType 'r) = Vec.mk reg;
  struct TypeParam { var = name.clone_into reg, kind = IrKind.type_kind (), bounds = bounds }
}

fn mk_pair ['r: Region](reg: RegionHandle 'r, a: IrType 'r, b: IrType 'r) -> IrType 'r {
  let v: Vec 'r (IrType 'r) = Vec.mk reg;
  v.push a;
  v.push b;
  IrType.new_tuple v
}

fn test_forall_vars (fails: &i32) -> () {
  region reg : Global {
    // Empty params
    let tps0: Vec reg (TypeParam reg (IrType reg)) = Vec.mk reg;
    let t0 = IrType.mk_forall_vars (reg, &tps0, IrType.new_name ("i8".clone_into reg));
    let w0 = IrType.new_name ("i8".clone_into reg);
    expect_true (t0.equals &w0, "FAIL: ForallVars empty params", fails);

    // Single param
    let tps1: Vec reg (TypeParam reg (IrType reg)) = Vec.mk reg;
    tps1.push (mk_tp (reg, "a"));
    let t1 = IrType.mk_forall_vars (reg, &tps1, IrType.new_var ("a".clone_into reg));
    let w1 = IrType.new_forall (reg, mk_tp (reg, "a"), IrType.new_var ("a".clone_into reg));
    expect_true (t1.equals &w1, "FAIL: ForallVars single param equals", fails);
    expect_eq_str (t1.to_string reg, "forall ['a] 'a", "ForallVars single param", fails);

    // Multiple params
    let tps2: Vec reg (TypeParam reg (IrType reg)) = Vec.mk reg;
    tps2.push (mk_tp (reg, "a"));
    tps2.push (mk_tp (reg, "b"));
    let body2 = IrType.new_fun (reg, IrType.new_var ("a".clone_into reg), IrType.new_var ("b".clone_into reg));
    let t2 = IrType.mk_forall_vars (reg, &tps2, body2);
    let w2 = IrType.new_forall (
      reg,
      mk_tp (reg, "a"),
      IrType.new_forall (
        reg,
        mk_tp (reg, "b"),
        IrType.new_fun (reg, IrType.new_var ("a".clone_into reg), IrType.new_var ("b".clone_into reg))
      )
    );
    expect_true (t2.equals &w2, "FAIL: ForallVars multiple params equals", fails);
    expect_eq_str (t2.to_string reg, "forall ['a, 'b] 'a -> 'b", "ForallVars multiple params", fails);
  };
}

fn test_formatting (fails: &i32) -> () {
  region reg : Global {
    // Primitive types
    let i32_t = IrType.new_name ("i32".clone_into reg);
    let a_t = IrType.new_var ("a".clone_into reg);
    let qa_t = IrType.new_var ("'a".clone_into reg);
    expect_eq_str (i32_t.to_string reg, "i32", "Formatting i32", fails);
    expect_eq_str (a_t.to_string reg, "'a", "Formatting 'a", fails);
    expect_eq_str (qa_t.to_string reg, "'a", "Formatting ''a", fails);

    // Tuple types
    let empty_v: Vec reg (IrType reg) = Vec.mk reg;
    let unit_t = IrType.new_tuple empty_v;
    let pair_t = mk_pair (reg, IrType.new_name ("i8".clone_into reg), IrType.new_name ("i16".clone_into reg));
    expect_eq_str (unit_t.to_string reg, "()", "Formatting unit", fails);
    expect_eq_str (pair_t.to_string reg, "(i8, i16)", "Formatting pair", fails);

    // Struct types
    let fields: Vec reg (NamedType reg (IrType reg)) = Vec.mk reg;
    fields.push (struct NamedType { id = "x".clone_into reg, typ = reg.alloc (IrType.new_name ("i32".clone_into reg)) });
    fields.push (struct NamedType { id = "y".clone_into reg, typ = reg.alloc (IrType.new_name ("i32".clone_into reg)) });
    let st = IrType.new_struct fields;
    expect_eq_str (st.to_string reg, "struct{x: i32, y: i32}", "Formatting struct", fails);

    // Variant types
    let tags: Vec reg (NamedType reg (IrType reg)) = Vec.mk reg;
    let empty_u: Vec reg (IrType reg) = Vec.mk reg;
    tags.push (struct NamedType { id = "none".clone_into reg, typ = reg.alloc (IrType.new_tuple empty_u) });
    tags.push (struct NamedType { id = "some".clone_into reg, typ = reg.alloc (IrType.new_name ("i64".clone_into reg)) });
    let vt = IrType.new_variant tags;
    expect_eq_str (vt.to_string reg, "variant{none (), some i64}", "Formatting variant", fails);

    // Mu types
    let mu_t = IrType.new_mu (
      reg,
      "self".clone_into reg,
      IrKind.type_kind (),
      mk_pair (reg, IrType.new_name ("i64".clone_into reg), IrType.new_var ("self".clone_into reg))
    );
    expect_eq_str (mu_t.to_string reg, "mu 'self. (i64, 'self)", "Formatting mu", fails);
  };
}

fn test_substitute_type (fails: &i32) -> () {
  region reg : Global {
    let va = IrType.new_var ("a".clone_into reg);
    let vb = IrType.new_var ("b".clone_into reg);
    let i32_t = IrType.new_name ("i32".clone_into reg);
    let i64_t = IrType.new_name ("i64".clone_into reg);

    // Simple substitution
    let t_simple = IrType.new_var ("a".clone_into reg);
    let res_simple = ir_substitute_type (reg, &t_simple, &va, &i32_t);
    expect_true (res_simple.equals &i32_t, "FAIL: SubstituteType simple", fails);

    // Shadowing in ForallType
    let t_fshad = IrType.new_forall (reg, mk_tp (reg, "a"), IrType.new_var ("a".clone_into reg));
    let res_fshad = ir_substitute_type (reg, &t_fshad, &va, &i32_t);
    expect_true (res_fshad.equals &t_fshad, "FAIL: SubstituteType ForallType shadowing", fails);

    // Capture avoidance in ForallType: forall ['b] 'a -> ('a, 'b) with ['a -> 'b]
    let t_fcap = IrType.new_forall (
      reg,
      mk_tp (reg, "b"),
      IrType.new_fun (
        reg,
        IrType.new_var ("a".clone_into reg),
        mk_pair (reg, IrType.new_var ("a".clone_into reg), IrType.new_var ("b".clone_into reg))
      )
    );
    let res_fcap = ir_substitute_type (reg, &t_fcap, &va, &vb);
    expect_eq_str (res_fcap.to_string reg, "forall ['c] 'b -> ('b, 'c)", "SubstituteType ForallType capture avoidance", fails);

    // Shadowing in LambdaType
    let t_lshad = IrType.new_lambda (reg, "a".clone_into reg, IrKind.type_kind (), IrType.new_var ("a".clone_into reg));
    let res_lshad = ir_substitute_type (reg, &t_lshad, &va, &i32_t);
    expect_true (res_lshad.equals &t_lshad, "FAIL: SubstituteType LambdaType shadowing", fails);

    // Capture avoidance in LambdaType
    let t_lcap = IrType.new_lambda (reg, "b".clone_into reg, IrKind.type_kind (), IrType.new_var ("a".clone_into reg));
    let res_lcap = ir_substitute_type (reg, &t_lcap, &va, &vb);
    expect_eq_str (res_lcap.to_string reg, "fun (c) ('b)", "SubstituteType LambdaType capture avoidance", fails);

    // Capture avoidance in IrType.substitute_var for LambdaType and MuType
    let body_ab = mk_pair (reg, IrType.new_var ("a".clone_into reg), IrType.new_var ("b".clone_into reg));
    let lam = IrType.new_lambda (reg, "b".clone_into reg, IrKind.type_kind (), body_ab);
    let lam_res = lam.substitute_var (reg, "a".clone_into reg, &vb);
    expect_eq_str (lam_res.to_string reg, "fun (b_) (('b, 'b_))", "substitute_var LambdaType capture avoidance", fails);

    let body_ab2 = mk_pair (reg, IrType.new_var ("a".clone_into reg), IrType.new_var ("b".clone_into reg));
    let mu = IrType.new_mu (reg, "b".clone_into reg, IrKind.type_kind (), body_ab2);
    let mu_res = mu.substitute_var (reg, "a".clone_into reg, &vb);
    expect_eq_str (mu_res.to_string reg, "mu 'b_. ('b, 'b_)", "substitute_var MuType capture avoidance", fails);

    // Free variable substitution in MuType
    let t_mfree = IrType.new_mu (
      reg,
      "self".clone_into reg,
      IrKind.type_kind (),
      mk_pair (reg, IrType.new_var ("a".clone_into reg), IrType.new_var ("self".clone_into reg))
    );
    let res_mfree = ir_substitute_type (reg, &t_mfree, &va, &i64_t);
    let want_mfree = IrType.new_mu (
      reg,
      "self".clone_into reg,
      IrKind.type_kind (),
      mk_pair (reg, IrType.new_name ("i64".clone_into reg), IrType.new_var ("self".clone_into reg))
    );
    expect_true (res_mfree.equals &want_mfree, "FAIL: SubstituteType MuType free var", fails);

    // Shadowing in MuType
    let t_mshad = IrType.new_mu (reg, "a".clone_into reg, IrKind.type_kind (), IrType.new_var ("a".clone_into reg));
    let res_mshad = ir_substitute_type (reg, &t_mshad, &va, &i32_t);
    expect_true (res_mshad.equals &t_mshad, "FAIL: SubstituteType MuType shadowing", fails);

    // Capture avoidance in MuType: mu 'b. ('a, 'b) with ['a -> 'b]
    let t_mcap = IrType.new_mu (
      reg,
      "b".clone_into reg,
      IrKind.type_kind (),
      mk_pair (reg, IrType.new_var ("a".clone_into reg), IrType.new_var ("b".clone_into reg))
    );
    let res_mcap = ir_substitute_type (reg, &t_mcap, &va, &vb);
    expect_eq_str (res_mcap.to_string reg, "mu 'c. ('b, 'c)", "SubstituteType MuType capture avoidance", fails);
  };
}

fn test_mu_type_equality (fails: &i32) -> () {
  region reg : Global {
    let t1 = IrType.new_mu (
      reg,
      "self".clone_into reg,
      IrKind.type_kind (),
      mk_pair (reg, IrType.new_name ("i64".clone_into reg), IrType.new_var ("self".clone_into reg))
    );
    let t2 = IrType.new_mu (
      reg,
      "self".clone_into reg,
      IrKind.type_kind (),
      mk_pair (reg, IrType.new_name ("i64".clone_into reg), IrType.new_var ("self".clone_into reg))
    );
    let t3 = IrType.new_mu (
      reg,
      "other".clone_into reg,
      IrKind.type_kind (),
      mk_pair (reg, IrType.new_name ("i64".clone_into reg), IrType.new_var ("other".clone_into reg))
    );
    let t4 = IrType.new_mu (
      reg,
      "self".clone_into reg,
      IrKind.type_kind (),
      mk_pair (reg, IrType.new_name ("i32".clone_into reg), IrType.new_var ("self".clone_into reg))
    );

    expect_true (t1.equals &t2, "FAIL: MuTypeEquality t1 == t2", fails);
    expect_true (!(t1.equals &t3), "FAIL: MuTypeEquality t1 != t3", fails);
    expect_true (!(t1.equals &t4), "FAIL: MuTypeEquality t1 != t4", fails);
  };
}

pub fn main () -> i32 {
  let fails: i32 = 0;
  test_forall_vars &fails;
  test_formatting &fails;
  test_substitute_type &fails;
  test_mu_type_equality &fails;
  if fails != 0 { 1 } else { 0 }
}
