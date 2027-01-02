implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}


scope ['m: Region] {
type Expect = variant {
  expect_none,
  expect_eq (IrType 'm),
  expect_sub (IrType 'm)
}

impl Expect 'm {
  fn target(self: &Self) -> Optional (IrType 'm) {
    match *self {
      expect_none => Optional.none (),
      expect_eq t => Optional.some t,
      expect_sub t => Optional.some t
    }
  }
}

fn wrap_ptr_get(mod_reg: RegionHandle 'm, cur_term: IrTerm 'm, inner: IrType 'm, pos: Pos 'm) -> IrTerm 'm {
  let a_var: IrType 'm = IrType.new_var "a";
  let ptr_a = IrType.new_app (mod_reg, IrType.new_name "Ptr", a_var);
  let tp_a = struct (TypeParam 'm (IrType 'm)) {
    var = "a",
    kind = IrKind.new_type ['m] (),
    bounds = Vec.mk mod_reg
  };
  let ptr_get_ty = IrType.new_forall (mod_reg, 
    tp_a,
    IrType.new_fun (mod_reg, ptr_a, IrType.new_var "a")
  );
  let ptr_inner = IrType.new_app (mod_reg, IrType.new_name "Ptr", inner);
  let inst_ty = IrType.new_fun (mod_reg, ptr_inner, inner);
  let var_term = struct IrTerm {
    data = variant { (IrTermData 'm (IrTerm 'm)) var_t = IrSymbol.mk "Ptr::get" },
    typ = Optional.some ptr_get_ty,
    pos = pos
  };
  let app_ty_term = IrTerm.new_app_type (mod_reg, var_term, inner, Optional.some inst_ty, pos);
  IrTerm.new_app_term (mod_reg, app_ty_term, cur_term, Optional.some inner, pos)
}

fn wrap_region_ptr_get(mod_reg: RegionHandle 'm, cur_term: IrTerm 'm, kind_id: i64, reg: IrType 'm, inner: IrType 'm, pos: Pos 'm) -> IrTerm 'm {
  let ctor_name = if kind_id == 1 { "RegionPtr" } else { "RegionMutPtr" };
  let fn_name = if kind_id == 1 { "RegionPtr::get" } else { "RegionMutPtr::get" };
  let r_var: IrType 'm = IrType.new_var "r";
  let a_var: IrType 'm = IrType.new_var "a";
  let rptr_ra = IrType.new_app (mod_reg, IrType.new_app (mod_reg, IrType.new_name (ctor_name.clone_into mod_reg), r_var), a_var);
  let tp_r = struct (TypeParam 'm (IrType 'm)) {
    var = "r",
    kind = IrKind.new_region ['m] (),
    bounds = Vec.mk mod_reg
  };
  let tp_a = struct (TypeParam 'm (IrType 'm)) {
    var = "a",
    kind = IrKind.new_type ['m] (),
    bounds = Vec.mk mod_reg
  };
  let fn_ty = IrType.new_forall (mod_reg, 
    tp_r,
    IrType.new_forall (mod_reg, tp_a, IrType.new_fun (mod_reg, rptr_ra, IrType.new_var "a"))
  );
  let rptr_reg_a = IrType.new_app (mod_reg, IrType.new_app (mod_reg, IrType.new_name (ctor_name.clone_into mod_reg), reg), IrType.new_var "a");
  let inst1_ty = IrType.new_forall (mod_reg, tp_a, IrType.new_fun (mod_reg, rptr_reg_a, IrType.new_var "a"));
  let rptr_reg_inner = IrType.new_app (mod_reg, IrType.new_app (mod_reg, IrType.new_name (ctor_name.clone_into mod_reg), reg), inner);
  let inst2_ty = IrType.new_fun (mod_reg, rptr_reg_inner, inner);
  let var_term = struct IrTerm {
    data = variant { (IrTermData 'm (IrTerm 'm)) var_t = IrSymbol.mk (fn_name.clone_into mod_reg) },
    typ = Optional.some fn_ty,
    pos = pos
  };
  let app1 = IrTerm.new_app_type (mod_reg, var_term, reg, Optional.some inst1_ty, pos);
  let app2 = IrTerm.new_app_type (mod_reg, app1, inner, Optional.some inst2_ty, pos);
  IrTerm.new_app_term (mod_reg, app2, cur_term, Optional.some inner, pos)
}

fn adjust_receiver(
  mod_reg: RegionHandle 'm,
  recv: &IrTerm 'm,
  recv_type: &IrType 'm,
  expected_type: &IrType 'm
) -> IrTerm 'm {
  let expects_ptr = expected_type.is_ptr ();
  let (r_recv_kind, _, _) = recv_type.unwrap_region_ptr ();
  let (r_exp_kind, _, _) = expected_type.unwrap_region_ptr ();
  if r_recv_kind != 0 && r_exp_kind == 0 {
    let fn_name: String 'm = if expects_ptr {
      if r_recv_kind == 1 { "RegionPtr::as_raw" } else { "RegionMutPtr::as_raw" }
    } else {
      if r_recv_kind == 1 { "RegionPtr::get" } else { "RegionMutPtr::get" }
    };
    return IrTerm.new_app_term (mod_reg,
      IrTerm.new_var fn_name,
      *recv,
      Optional.none (),
      recv.pos
    );
  }
  let is_ptr = recv_type.is_ptr ();
  if expects_ptr && !is_ptr {
    return IrTerm.new_app_term (mod_reg,
      IrTerm.new_var "Ptr::mk",
      *recv,
      Optional.none (),
      recv.pos
    );
  }
  if !expects_ptr && is_ptr {
    return IrTerm.new_app_term (mod_reg,
      IrTerm.new_var "Ptr::get",
      *recv,
      Optional.none (),
      recv.pos
    );
  }
  *recv
}
}

scope ['m: Region, 'r: Region] {
type Infer = struct {
  state: UnificationState 'm,
  expect_returns: Vec 'r (IrType 'm)
}

fn infer_ok(t: IrTerm 'm, c: Context 'm 'r) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  Result.ok (t, c)
}

fn infer_err(msg: String 'r) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  Result.err msg
}

impl Infer 'm 'r {
fn mk(mod_reg: RegionHandle 'm, reg: RegionHandle 'r) -> Infer 'm 'r {
  struct Infer {
    state = UnificationState.mk mod_reg,
    expect_returns = Vec.mk reg
  }
}

fn auto_deref_term(
  self: &Self,
  ctx: &Context 'm 'r,
  obj_term: IrTerm 'm,
  obj_raw: &IrType 'm,
  pos: Pos 'm
) -> (IrTerm 'm, IrType 'm, IrType 'm) {
  let cur_term = obj_term;
  let cur_raw = self.state.solve_type obj_raw;
  let obj_type = cur_raw;
  let deref_type = cur_raw;
  for {
    let opt_inner = deref_type.unwrap_ptr ();
    match opt_inner {
      some inner => {
        cur_term <- wrap_ptr_get (ctx.mod_reg, cur_term, inner, pos);
        cur_raw <- self.state.solve_type &inner;
        deref_type <- cur_raw;
      },
      none _ => {
        let (r_kind, r_reg, r_inner) = deref_type.unwrap_region_ptr ();
        if r_kind == 0 { break; }
        cur_term <- wrap_region_ptr_get (ctx.mod_reg, cur_term, r_kind, r_reg, r_inner, pos);
        cur_raw <- self.state.solve_type &r_inner;
        deref_type <- cur_raw;
      }
    }
  }
  (cur_term, obj_type, deref_type)
}

fn infer_projection(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  proj_term: &IrTerm 'm,
  label: String 'm,
  reduced_type: Optional (IrType 'm),
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_e: Expect 'm = Expect.expect_none ();
  let none_t = Optional.none ();
  let (obj_term, _) = self.infer_term_res (ctx, proj_term, false, &none_e)?;
  let obj_raw = match obj_term.typ {
    some v => v,
    none _ => {
      let out = IrTerm.new_projection (ctx.mod_reg, obj_term, label, reduced_type, term.typ, pos);
      return infer_ok (out, *ctx);
    }
  };
  let (cur_term, obj_type, deref_type) = self.auto_deref_term (ctx, obj_term, &obj_raw, pos);
  let opt_red = Optional.some deref_type;

  let opt_field = ctx.lookup_field_type (&deref_type, &label);
  if opt_field is some ft {
    unify (ctx, &self.state, evar, &ft);
    let out = IrTerm.new_projection (ctx.mod_reg, cur_term, label, opt_red, opt_field, pos);
    return infer_ok (out, *ctx);
  }

  let resolved_raw = self.state.default_if_literal_evar &obj_raw;
  let (found, method_name, method_type, targs, unbound) = ctx.lookup_method (&resolved_raw, &label);
  if found {
    let ft = method_type.forall_body ();
    if ft.data is fun_t fun_data {
      let farg: &IrType 'm = fun_data.arg.as_raw ();
      let is_multi = match farg.data {
        tuple_t elems => elems.size () > 0,
        _ => false
      };
      if !is_multi {
        let adj = adjust_receiver (ctx.mod_reg, &obj_term, &obj_type, farg);
        let new_fun = IrTerm.new_var method_name;
        new_fun.pos <- pos;
        let ub_evars = Vec.mk ctx.mod_reg;
        for _ in unbound {
          ub_evars.push (self.state.new_evar ());
        }
        for targ in targs {
          let sub_targ = targ;
          let ui: i64 = 0;
          for uv in unbound {
            let ev = ub_evars.get ui;
            sub_targ <- IrType.substitute_var (&sub_targ, ctx.mod_reg, uv, &ev);
            ui <- ui + 1;
          }
          new_fun <- IrTerm.new_app_type (ctx.mod_reg, new_fun, sub_targ, none_t, pos);
        }
        let rewritten = IrTerm.new_app_term (ctx.mod_reg, new_fun, adj, none_t, pos);
        return self.infer_term_res (ctx, &rewritten, parent_is_app_type, expect_type);
      }
    }
  }

  let err = StringBuilder.mk ctx.reg;
  format (&err, "type {obj_type} has no field or method named \"{label}\"");
  infer_err (err.freeze ())
}

fn infer_term_res(
  self: &Self,
  ctx: &Context 'm 'r,
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Expect 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let evar = self.state.new_evar ();
  let solved_expect = match *expect_type {
    expect_eq et => {
      let s_et = self.state.solve_type &et;
      unify (ctx, &self.state, &evar, &s_et);
      Expect.expect_eq s_et
    },
    expect_sub et => {
      let s_et = self.state.solve_type &et;
      unify (ctx, &self.state, &evar, &s_et);
      Expect.expect_sub s_et
    },
    expect_none => Expect.expect_none ()
  };

  match self.infer_term_impl (ctx, &evar, term, parent_is_app_type, &solved_expect) {
    ok pair => {
      let (out_term, out_ctx) = pair;
      if out_term.typ is some t0 {
        let t1 = self.state.solve_type &t0;
        let t2 = out_ctx.predicate_type &t1;
        out_term.typ <- Optional.some t2;
      }
      infer_ok (out_term, out_ctx)
    },
    err msg => {
      let err = StringBuilder.mk ctx.reg;
      format (&err, "{msg}\n  inferring ");
      term.write_compact &err;
      infer_err (err.freeze ())
    }
  }
}

fn infer_app_term(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  fun_ptr: &IrTerm 'm,
  arg_ptr: &IrTerm 'm,
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_e: Expect 'm = Expect.expect_none ();
  let none_t = Optional.none ();
  if fun_ptr.data is projection proj {
    let (recv_term, _) = self.infer_term_res (
      ctx, proj.term.as_raw (), false, &none_e
    )?;
    if recv_term.typ is some rtt && ctx.lookup_field_type (&rtt, &proj.label) is none {
      let resolved_rtt = self.state.default_if_literal_evar &rtt;
      let (found, method_name, method_type, targs, unbound) = ctx.lookup_method (&resolved_rtt, &proj.label);
      if found {
        let ft = method_type.forall_body ();
        if ft.data is fun_t fun_data {
          let farg = fun_data.arg.as_raw ();
          let is_multi_arg = false;
          let expected_receiver: IrType 'm = *farg;
          if farg.data is tuple_t elems && elems.size () > 0 {
            expected_receiver <- elems.get 0;
            is_multi_arg <- true;
          }
          let adj = adjust_receiver (ctx.mod_reg, &recv_term, &resolved_rtt, &expected_receiver);
          let new_arg = adj;
          if !is_multi_arg {
            let bad_args = match arg_ptr.data {
              tuple_t elems => elems.size () > 0,
              _ => false
            };
            if bad_args {
              let err = StringBuilder.mk ctx.reg;
              format (&err, "method {method_name} takes no arguments, but was called with arguments");
              return infer_err (err.freeze ());
            }
          } else {
            let new_elems = Vec.mk ctx.mod_reg;
            new_elems.push adj;
            match arg_ptr.data {
              tuple_t elems => {
                for elem in elems {
                  new_elems.push elem;
                }
              },
              _ => {
                new_elems.push (*arg_ptr);
              }
            }
            let tup = IrTerm.new_tuple new_elems;
            tup.pos <- arg_ptr.pos;
            new_arg <- tup;
          }
          let new_fun = IrTerm.new_var method_name;
          new_fun.pos <- fun_ptr.pos;
          let ub_evars = Vec.mk ctx.mod_reg;
          for _ in unbound {
            ub_evars.push (self.state.new_evar ());
          }
          for targ in targs {
            let sub_targ = targ;
            let ui: i64 = 0;
            for uv in unbound {
              let ev = ub_evars.get ui;
              sub_targ <- IrType.substitute_var (&sub_targ, ctx.mod_reg, uv, &ev);
              ui <- ui + 1;
            }
            new_fun <- IrTerm.new_app_type (ctx.mod_reg, new_fun, sub_targ, none_t, fun_ptr.pos);
          }
          let rewritten = IrTerm.new_app_term (ctx.mod_reg, new_fun, new_arg, none_t, pos);
          return self.infer_term_res (ctx, &rewritten, parent_is_app_type, expect_type);
        }
      }
    }
  }

  let (fun_term, _) = self.infer_term_res (ctx, fun_ptr, false, &none_e)?;

  let ftyp = match fun_term.typ {
    some v => v,
    none _ => {
      let (arg_term, _) = self.infer_term_res (ctx, arg_ptr, false, &none_e)?;
      let out = IrTerm.new_app_term (ctx.mod_reg, fun_term, arg_term, term.typ, pos);
      return infer_ok (out, *ctx);
    }
  };
  match ftyp.data {
    fun_t f => {
      let arg_type = f.arg.get ();
      let ret_type = f.ret.get ();
      unify (ctx, &self.state, evar, &ret_type);
      let opt_arg_t: Expect 'm = Expect.expect_sub (self.state.solve_type &arg_type);
      let (arg_term, _) = self.infer_term_res (ctx, arg_ptr, false, &opt_arg_t)?;
      let expected_ft = IrType.new_fun (ctx.mod_reg, arg_type, *evar);
      unify (ctx, &self.state, &ftyp, &expected_ft);
      let out = IrTerm.new_app_term (ctx.mod_reg, fun_term, arg_term, Optional.some ret_type, pos);
      return infer_ok (out, *ctx);
    },
    forall_t _ => {
      if !(fun_term.data is app_term) {
        let app_t = IrTerm.new_app_type (ctx.mod_reg, fun_term, self.state.new_evar (), none_t, fun_term.pos);
        let next_term = IrTerm.new_app_term (ctx.mod_reg, app_t, *arg_ptr, term.typ, pos);
        return self.infer_term_res (ctx, &next_term, parent_is_app_type, expect_type);
      }
      let (arg_term, _) = self.infer_term_res (ctx, arg_ptr, false, &none_e)?;
      let out = IrTerm.new_app_term (ctx.mod_reg, fun_term, arg_term, term.typ, pos);
      return infer_ok (out, *ctx);
    },
    _ => ()
  }
  let out = IrTerm.new_app_term (ctx.mod_reg, fun_term, *arg_ptr, term.typ, pos);
  infer_ok (out, *ctx)
}

fn infer_app_type(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  fun_ptr: &IrTerm 'm,
  arg_type: IrType 'm,
  term: &IrTerm 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_e: Expect 'm = Expect.expect_none ();
  let (fun_term, _) = self.infer_term_res (ctx, fun_ptr, true, &none_e)?;
  let ftyp = match fun_term.typ {
    some v => v,
    none _ => {
      let out = IrTerm.new_app_type (ctx.mod_reg, fun_term, arg_type, term.typ, pos);
      return infer_ok (out, *ctx);
    }
  };
  if ftyp.data is forall_t fa {
    let typ = IrType.substitute_var (fa.body.as_raw (), ctx.mod_reg, fa.param.var, &arg_type);
    unify (ctx, &self.state, evar, &typ);
    let out = IrTerm.new_app_type (ctx.mod_reg, fun_term, arg_type, Optional.some typ, pos);
    return infer_ok (out, *ctx);
  }
  let out = IrTerm.new_app_type (ctx.mod_reg, fun_term, arg_type, term.typ, pos);
  infer_ok (out, *ctx)
}

fn infer_block(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  terms: &Vec 'm (IrTerm 'm),
  term: &IrTerm 'm,
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_e: Expect 'm = Expect.expect_none ();
  let cur_ctx = ctx.enter_scope ();
  let new_terms = Vec.mk ctx.mod_reg;
  let n = terms.size ();
  for i in Range.mk (0, n) {
    let t = terms.get i;
    let item_expect = if i + 1 == n { *expect_type } else { none_e };
    let (rt, next_ctx) = self.infer_term_res (&cur_ctx, &t, false, &item_expect)?;
    new_terms.push rt;
    cur_ctx <- next_ctx;
  }
  let out_typ = term.typ;
  if n > 0 {
    let last_t = new_terms.get (n - 1);
    if last_t.typ is some lt {
      unify (&cur_ctx, &self.state, evar, &lt);
      out_typ <- Optional.some lt;
    }
  }
  let blk = IrTerm.new_block (new_terms, out_typ, pos);
  infer_ok (blk, *ctx)
}

fn infer_const(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  lit: &IrLiteral 'm,
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional.none ();
  if lit.is_rune () {
    let typ: IrType 'm = IrType.new_name "i8";
    unify (ctx, &self.state, evar, &typ);
    let out = *term;
    out.typ <- Optional.some typ;
    return infer_ok (out, *ctx);
  }
  if lit.is_str () {
    let typ = IrType.new_app (ctx.mod_reg, IrType.new_name "String", IrType.new_name "Static");
    unify (ctx, &self.state, evar, &typ);
    let out = *term;
    out.typ <- Optional.some typ;
    return infer_ok (out, *ctx);
  }
  if !parent_is_app_type {
    let def_name = if lit.is_int () { "i64" } else { "f64" };
    let def_s = def_name.clone_into ctx.mod_reg;
    let exp_opt = expect_type.target ();
    let has_expect_or_def = (exp_opt is some) || ctx.contains_const &def_s;
    if has_expect_or_def {
      let def_t = IrType.new_name def_s;
      let target_t = match exp_opt {
        some et => {
          if ctx.contains_const &def_s && et.data is exist_var_t eid {
            let dm = self.state.defaults;
            dm.insert (eid, def_t);
          }
          et
        },
        none _ => self.state.new_evar_with_default def_t
      };
      let wrapped = IrTerm.new_app_type (ctx.mod_reg, *term, target_t, none_t, pos);
      let opt_t: Expect 'm = Expect.expect_eq target_t;
      return self.infer_term_res (ctx, &wrapped, parent_is_app_type, &opt_t);
    }
  }
  let tp = struct (TypeParam 'm (IrType 'm)) {
    var = "a",
    kind = IrKind.new_type ['m] (),
    bounds = Vec.mk ctx.mod_reg
  };
  let typ = IrType.new_forall (ctx.mod_reg, tp, IrType.new_var "a");
  unify (ctx, &self.state, evar, &typ);
  let out = *term;
  out.typ <- Optional.some typ;
  infer_ok (out, *ctx)
}

fn infer_injection(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  variant_type: IrType 'm,
  tag_name: String 'm,
  val_ptr: &IrTerm 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let (found_idx, tag_type) = ctx.lookup_variant_tag_type (&variant_type, &tag_name);
  if found_idx == (0 - 2) {
    let err = StringBuilder.mk ctx.reg;
    format (&err, "expected variant type; got {variant_type}");
    return infer_err (err.freeze ());
  }
  if found_idx < 0 {
    let err = StringBuilder.mk ctx.reg;
    format (&err, "tag {tag_name} is not a valid tag in variant type {variant_type}");
    return infer_err (err.freeze ());
  }
  let opt_tt: Expect 'm = Expect.expect_sub tag_type;
  let (val_term, _) = self.infer_term_res (ctx, val_ptr, false, &opt_tt)?;
  unify (ctx, &self.state, evar, &variant_type);
  let out = IrTerm.new_injection (ctx.mod_reg,
    variant_type,
    tag_name,
    val_term,
    Optional.some found_idx,
    Optional.some variant_type,
    pos
  );
  infer_ok (out, *ctx)
}

fn infer_lambda(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  arg: FunctionArg 'm,
  arg_type: Optional (IrType 'm),
  body_ptr: &IrTerm 'm,
  capture_by_ref: bool,
  captures: Vec 'm (Capture 'm),
  is_curried_arg: bool,
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let solved_expect = match expect_type.target () {
    some et => Optional.some (self.state.solve_type &et),
    none _ => Optional.none ()
  };

  if solved_expect is some et && et.data is forall_t fa {
    let inner_ctx = ctx.add_bind_unchecked (Binding.new_type_param (fa.param.var, fa.param.kind, fa.param.bounds));
    let body_evar = self.state.new_evar ();
    let body_expect: Expect 'm = Expect.expect_sub (fa.body.get ());
    let (inner_term, _) = self.infer_lambda (&inner_ctx, &body_evar, arg, arg_type, body_ptr, capture_by_ref, captures, is_curried_arg, &body_expect, pos)?;
    let inner_typ = match inner_term.typ {
      some t => t,
      none _ => body_evar
    };
    let out_typ = IrType.new_forall (ctx.mod_reg, fa.param, inner_typ);
    unify (ctx, &self.state, evar, &out_typ);
    let out = IrTerm.new_type_abs (ctx.mod_reg, fa.param, inner_term, Optional.some out_typ, pos);
    return infer_ok (out, *ctx);
  }

  let resolved_arg = match arg_type {
    some t => {
      let a = struct FunctionArg { id = arg.id, typ = t };
      a
    },
    none _ => {
      let opt_t: Optional (IrType 'm) = Optional.none ();
      if solved_expect is some et && et.data is fun_t ft {
        opt_t <- Optional.some (ft.arg.get ());
      }
      match opt_t {
        some t => {
          let a = struct FunctionArg { id = arg.id, typ = t };
          a
        },
        none _ => {
          let e = StringBuilder.mk ctx.reg;
          format (&e, "cannot infer type for lambda parameter \"{arg.id}\"; please add a type annotation");
          return infer_err (e.freeze ());
        }
      }
    }
  };

  let fn_ctx = if capture_by_ref || is_curried_arg {
    let empty_tps = Vec.empty ();
    let args = Vec.mk ctx.mod_reg;
    args.push resolved_arg;
    ctx.enter_function (&empty_tps, &args)
  } else {
    match ctx.enter_lambda (&captures, resolved_arg) {
      ok c => c,
      err e => return infer_err e
    }
  };

  let has_fun_expect = false;
  let expect_body = self.state.new_evar ();
  if solved_expect is some et && et.data is fun_t ft {
    expect_body <- ft.ret.get ();
    has_fun_expect <- true;
  }

  self.expect_returns.push expect_body;
  let opt_eb: Expect 'm = Expect.expect_sub expect_body;
  let rb = self.infer_term_res (&fn_ctx, body_ptr, false, &opt_eb);
  self.expect_returns.pop_back ();
  let (body_term, _) = rb?;
  if !has_fun_expect && body_term.typ is some bt {
    unify (&fn_ctx, &self.state, &expect_body, &bt);
  }
  let typ = IrType.new_fun (ctx.mod_reg, resolved_arg.typ, expect_body);
  unify (ctx, &self.state, evar, &typ);
  let out = IrTerm.new_lambda_all (ctx.mod_reg, resolved_arg, body_term, capture_by_ref, captures, is_curried_arg, Optional.some typ, pos);
  infer_ok (out, *ctx)
}

fn infer_let(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  var_name: String 'm,
  var_type_opt: Optional (IrType 'm),
  val_ptr: &IrTerm 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_e: Expect 'm = Expect.expect_none ();
  let var_type = match var_type_opt {
    some v => v,
    none _ => {
      let (val_term, _) = self.infer_term_res (ctx, val_ptr, false, &none_e)?;
      let raw_vt = match val_term.typ {
        some v => v,
        none _ => {
          let err = StringBuilder.mk ctx.reg;
          format (&err, "failed to infer type for let variable {var_name}; please add a type annotation");
          return infer_err (err.freeze ());
        }
      };
      let var_type = ctx.predicate_type &raw_vt;
      let next_ctx = if var_name == "_" {
        *ctx
      } else {
        ctx.add_bind_unchecked (Binding.new_term_def (var_name, var_type))
      };
      unify (&next_ctx, &self.state, evar, &var_type);
      let out = IrTerm.new_let (ctx.mod_reg, 
        var_name,
        Optional.some var_type,
        val_term,
        Optional.some var_type,
        pos
      );
      return infer_ok (out, next_ctx);
    }
  };
  let next_ctx = if var_name == "_" {
    *ctx
  } else {
    ctx.add_bind_unchecked (Binding.new_term_def (var_name, var_type))
  };
  let opt_vt: Expect 'm = Expect.expect_sub var_type;
  let (val_term, _) = self.infer_term_res (&next_ctx, val_ptr, false, &opt_vt)?;
  unify (&next_ctx, &self.state, evar, &var_type);
  let out = IrTerm.new_let (ctx.mod_reg, 
    var_name,
    var_type_opt,
    val_term,
    Optional.some var_type,
    pos
  );
  infer_ok (out, next_ctx)
}

fn infer_match(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  scr_ptr: &IrTerm 'm,
  arms: Vec 'm (MatchArm 'm (IrTerm 'm)),
  term: &IrTerm 'm,
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_e: Expect 'm = Expect.expect_none ();
  let (scr_term, _) = self.infer_term_res (ctx, scr_ptr, false, &none_e)?;
  let scr_t = match scr_term.typ {
    some v => v,
    none _ => {
      let out = IrTerm.new_match (ctx.mod_reg, scr_term, arms, term.typ, pos);
      return infer_ok (out, *ctx);
    }
  };
  let obj_type = ctx.resolve_head_unfolded &scr_t;
  match obj_type.data {
    variant_t tags => {
      let tn = tags.size ();
      let seen = Set.mk ctx.reg;
      let remaining = tn;
      let has_wildcard = false;
      let match_type = expect_type.target ();
      let new_arms = Vec.mk ctx.mod_reg;

      for arm in arms {
        if has_wildcard {
          return infer_err "unreachable match arm after wildcard \"_\"";
        }
        let arm_ctx = *ctx;
        let arm_idx = Optional.none ();
        if arm.tag == "_" {
          has_wildcard <- true;
        } else {
          let found_idx = 0 - 1;
          let tag_type = IrType.new_unit ();
          for ti in Range.mk (0, tn) {
            let tag = tags.get ti;
            if tag.id == arm.tag {
              found_idx <- ti;
              tag_type <- tag.typ.get ();
              break;
            }
          }
          if found_idx < 0 {
            let msg = StringBuilder.mk ctx.reg;
            format (&msg, "tag {arm.tag} is not a valid tag of variant type {obj_type}");
            return infer_err (msg.freeze ());
          }
          if seen.contains &found_idx {
            let msg = StringBuilder.mk ctx.reg;
            format (&msg, "duplicate match arm for tag \"{arm.tag}\"");
            return infer_err (msg.freeze ());
          }
          seen.insert found_idx;
          remaining <- remaining - 1;
          arm_idx <- Optional.some found_idx;
          let bind_type = if arm.by_ref {
            IrType.new_app (ctx.mod_reg, IrType.new_name "Ptr", tag_type)
          } else {
            tag_type
          };
          arm_ctx <- arm_ctx.add_bind_unchecked (Binding.new_term_def (arm.arg, bind_type));
        }

        let expect_arm = match match_type {
          some mt => Expect.expect_sub mt,
          none => *expect_type
        };
        let (bterm, _) = self.infer_term_res (&arm_ctx, arm.body.as_raw (), false, &expect_arm)?;
        if bterm.typ is some bt {
          if match_type is none {
            match_type <- Optional.some bt;
          } else if *expect_type is expect_none && match_type is some mt {
            let empty_assumed = Vec.mk ctx.reg;
            if try_join_region_types (ctx, &self.state, &mt, &bt, &empty_assumed) is some jty {
              match_type <- Optional.some jty;
            }
          }
        }
        new_arms.push (struct MatchArm {
          tag = arm.tag,
          arg = arm.arg,
          body = ctx.mod_reg.alloc bterm,
          index = arm_idx,
          by_ref = arm.by_ref
        });
      }

      if !has_wildcard && remaining > 0 {
        for ti in Range.mk (0, tn) {
          if !(seen.contains &ti) {
            let tag = tags.get ti;
            let msg = StringBuilder.mk ctx.reg;
            format (&msg, "non-exhaustive match: missing tag \"{tag.id}\" of variant type {obj_type}");
            return infer_err (msg.freeze ());
          }
        }
      }

      let out_typ = term.typ;
      if match_type is some mt {
        unify (ctx, &self.state, evar, &mt);
        out_typ <- match_type;
      }
      let out = IrTerm.new_match (ctx.mod_reg, scr_term, new_arms, out_typ, pos);
      infer_ok (out, *ctx)
    },
    _ => {
      let out = IrTerm.new_match (ctx.mod_reg, scr_term, arms, term.typ, pos);
      infer_ok (out, *ctx)
    }
  }
}

fn infer_return(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  expr_ptr: &IrTerm 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let en = self.expect_returns.size ();
  if en == 0 {
    return infer_err "return statement must be inside a function or lambda";
  }
  let ret_type = self.expect_returns.get (en - 1);
  let opt_rt: Expect 'm = Expect.expect_sub ret_type;
  let (expr_term, _) = self.infer_term_res (ctx, expr_ptr, false, &opt_rt)?;
  if expr_term.typ is some et && subtype (ctx, &et, &ret_type) is err {
    unify (ctx, &self.state, &ret_type, &et)?;
  }
  let out = IrTerm.new_return (ctx.mod_reg, expr_term, Optional.some (*evar), pos);
  infer_ok (out, *ctx)
}

fn infer_region(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  name: String 'm,
  parent: String 'm,
  body_ptr: &IrTerm 'm,
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  if !(ctx.is_region_in_scope &parent) {
    let msg = StringBuilder.mk ctx.reg;
    format (&msg, "unknown parent region \"{parent}\"");
    return infer_err (msg.freeze ());
  }
  let reg_ctx = ctx.add_bind_unchecked (Binding.new_region (name, parent));
  let handle_ty = IrType.new_app (ctx.mod_reg, 
    IrType.new_name "RegionHandle",
    IrType.new_name name
  );
  reg_ctx <- reg_ctx.add_bind_unchecked (Binding.new_term_def (name, handle_ty));
  let (body_term, _) = self.infer_term_res (&reg_ctx, body_ptr, false, expect_type)?;
  let out_typ = body_term.typ;
  if out_typ is some bt {
    unify (ctx, &self.state, evar, &bt);
  }
  let out = IrTerm.new_region (ctx.mod_reg, name, parent, body_term, out_typ, pos);
  infer_ok (out, *ctx)
}

fn infer_struct(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  type_name: Optional (IrType 'm),
  values: &Vec 'm (LabelValue 'm (IrTerm 'm)),
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional.none ();
  let struct_type = none_t;
  let struct_alias = none_t;
  let resolved_tn = none_t;
  match type_name {
    some tn_raw => {
      let tn = tn_raw;
      if ctx.infer_kind_res &tn is ok k {
        let cur_k = k;
        for cur_k is arrow_kind ak {
          tn <- IrType.new_app (ctx.mod_reg, tn, self.state.new_evar ());
          cur_k <- ak.right.get ();
        }
      }
      let red = ctx.resolve_head_unfolded &tn;
      if red.data is struct_t {
        struct_type <- Optional.some red;
        struct_alias <- Optional.some tn;
        resolved_tn <- Optional.some tn;
      } else {
        let e = StringBuilder.mk ctx.reg;
        format (&e, "type {tn} is not a struct type");
        return infer_err (e.freeze ());
      }
    },
    none _ => {
      if expect_type.target () is some et {
        let red = ctx.resolve_head_unfolded &et;
        if red.data is struct_t {
          struct_type <- Optional.some red;
          struct_alias <- Optional.some et;
        }
      }
    }
  }
  let new_vals = Vec.mk ctx.mod_reg;
  let result_fields = Vec.mk ctx.mod_reg;
  for lv in values {
    let field_expect: Expect 'm = Expect.expect_none ();
    if struct_type is some st && st.data is struct_t sfields && ir_find_named_type_by_label (&sfields, &lv.label) is some ft {
      field_expect <- Expect.expect_sub ft;
    }
    let (vt, _) = self.infer_term_res (ctx, lv.value.as_raw (), false, &field_expect)?;
    new_vals.push (struct LabelValue { label = lv.label, value = ctx.mod_reg.alloc vt });
    let ftyp = match vt.typ { some v => v, none _ => IrType.new_unit () };
    result_fields.push (struct NamedType { id = lv.label, typ = ctx.mod_reg.alloc ftyp });
  }
  let final_t = match struct_alias {
    some sa => sa,
    none _ => IrType.new_struct result_fields
  };
  unify (ctx, &self.state, evar, &final_t);
  let out = IrTerm.new_named_struct (resolved_tn, new_vals, Optional.some final_t, pos);
  infer_ok (out, *ctx)
}

fn infer_tuple(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  elems: &Vec 'm (IrTerm 'm),
  expect_type: &Expect 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional.none ();
  let tuple_type = none_t;
  let tuple_elems = Vec.empty ();
  if expect_type.target () is some et {
    let red = ctx.resolve_head_unfolded &et;
    if red.data is tuple_t te {
      tuple_type <- Optional.some et;
      tuple_elems <- te;
    }
  }
  let new_elems = Vec.mk ctx.mod_reg;
  let result_elems = Vec.mk ctx.mod_reg;
  let n = elems.size ();
  let tn = tuple_elems.size ();
  for i in Range.mk (0, n) {
    let e = elems.get i;
    let elem_expect: Expect 'm = if tuple_type is some && i < tn {
      Expect.expect_sub (tuple_elems.get i)
    } else {
      Expect.expect_none ()
    };
    let (et, _) = self.infer_term_res (ctx, &e, false, &elem_expect)?;
    new_elems.push et;
    let etyp = match et.typ { some v => v, none _ => IrType.new_unit () };
    result_elems.push etyp;
  }
  let final_t = IrType.new_tuple result_elems;
  unify (ctx, &self.state, evar, &final_t);
  let out = IrTerm.new_tuple new_elems;
  out.typ <- Optional.some final_t;
  out.pos <- pos;
  infer_ok (out, *ctx)
}

fn infer_type_abs(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  param: TypeParam 'm (IrType 'm),
  body_ptr: &IrTerm 'm,
  term: &IrTerm 'm,
  pos: Pos 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_e: Expect 'm = Expect.expect_none ();
  let tps = Vec.mk ctx.mod_reg;
  tps.push param;
  let empty_args = Vec.empty ();
  let abs_ctx = ctx.enter_function (&tps, &empty_args);
  let (bterm, _) = self.infer_term_res (&abs_ctx, body_ptr, false, &none_e)?;
  let out_typ = term.typ;
  if bterm.typ is some bt {
    let ft = IrType.new_forall (ctx.mod_reg, param, bt);
    unify (ctx, &self.state, evar, &ft);
    out_typ <- Optional.some ft;
  }
  let out = IrTerm.new_type_abs (ctx.mod_reg, param, bterm, out_typ, pos);
  infer_ok (out, *ctx)
}

fn infer_var(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  sym: &IrSymbol 'm,
  term: &IrTerm 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let opt_t = ctx.lookup_term_sym sym;
  if opt_t is some vt {
    unify (ctx, &self.state, evar, &vt);
    let out = *term;
    out.typ <- opt_t;
    return infer_ok (out, *ctx);
  }
  let err = StringBuilder.mk ctx.reg;
  format (&err, "term variable \"{sym.name}\" is undefined");
  infer_err (err.freeze ())
}

fn infer_term_impl(
  self: &Self,
  ctx: &Context 'm 'r,
  evar: &IrType 'm,
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Expect 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let pos = term.pos;
  let none_e: Expect 'm = Expect.expect_none ();

  match term.data {
    app_term c => self.infer_app_term (ctx, evar, c.fun.as_raw (), c.arg.as_raw (), term, parent_is_app_type, expect_type, pos),
    app_type c => self.infer_app_type (ctx, evar, c.fun.as_raw (), c.arg, term, pos),
    assign c => {
      let (ret_term, _) = self.infer_term_res (ctx, c.ret.as_raw (), false, &none_e)?;
      let arg_expect: Expect 'm = match ret_term.typ {
        some rt => Expect.expect_sub rt,
        none _ => Expect.expect_none ()
      };
      let (arg_term, _) = self.infer_term_res (ctx, c.arg.as_raw (), false, &arg_expect)?;
      let unit_t = IrType.new_unit ();
      unify (ctx, &self.state, evar, &unit_t);
      infer_ok (IrTerm.new_assign (ctx.mod_reg, arg_term, ret_term, Optional.some unit_t, pos), *ctx)
    },
    block terms => self.infer_block (ctx, evar, &terms, term, expect_type, pos),
    const_t lit => self.infer_const (ctx, evar, &lit, term, parent_is_app_type, expect_type, pos),
    injection c => self.infer_injection (ctx, evar, c.variant_type, c.tag, c.value.as_raw (), pos),
    lambda c => self.infer_lambda (ctx, evar, c.arg, c.arg_type, c.body.as_raw (), c.capture_by_ref, c.captures, c.is_curried_arg, expect_type, pos),
    let_t c => self.infer_let (ctx, evar, c.var, c.var_type, c.value.as_raw (), pos),
    match_t c => self.infer_match (ctx, evar, c.term.as_raw (), c.arms, term, expect_type, pos),
    projection c => self.infer_projection (ctx, evar, c.term.as_raw (), c.label, c.reduced_type, term, parent_is_app_type, expect_type, pos),
    return_t expr => self.infer_return (ctx, evar, expr.as_raw (), pos),
    loop_t body => {
      let (body_term, _) = self.infer_term_res (ctx, body.as_raw (), false, &none_e)?;
      let unit_t = IrType.new_unit ();
      unify (ctx, &self.state, evar, &unit_t);
      infer_ok (IrTerm.new_loop (ctx.mod_reg, body_term, Optional.some unit_t, pos), *ctx)
    },
    region_t r => self.infer_region (ctx, evar, r.name, r.parent, r.body.as_raw (), expect_type, pos),
    break_t _ => {
      let unit_t = IrType.new_unit ();
      unify (ctx, &self.state, evar, &unit_t);
      infer_ok (IrTerm.new_break (Optional.some unit_t, pos), *ctx)
    },
    continue_t _ => {
      let unit_t = IrType.new_unit ();
      unify (ctx, &self.state, evar, &unit_t);
      infer_ok (IrTerm.new_continue (Optional.some unit_t, pos), *ctx)
    },
    struct_t s => self.infer_struct (ctx, evar, s.type_name, &s.values, expect_type, pos),
    tuple_t elems => self.infer_tuple (ctx, evar, &elems, expect_type, pos),
    type_abs c => self.infer_type_abs (ctx, evar, c.param, c.body.as_raw (), term, pos),
    var_t sym => self.infer_var (ctx, evar, &sym, term)
  }
}
}

pub fn infer_function(ctx: &Context 'm 'r, f: &IrFunction 'm) -> (Optional (String 'r), IrFunction 'm, Context 'm 'r) {
  let arg_types = Vec.mk ctx.mod_reg;
  let an = f.args.size ();
  for a in f.args {
    arg_types.push a.typ;
  }
  let arg_t = if an == 1 {
    arg_types.get 0
  } else {
    IrType.new_tuple arg_types
  };
  let fn_type = IrType.new_fun (ctx.mod_reg, arg_t, f.ret_type);
  let tn = f.type_params.size ();
  let ti = tn - 1;
  for ti >= 0 {
    let tp = f.type_params.get ti;
    fn_type <- IrType.new_forall (ctx.mod_reg, tp, fn_type);
    ti <- ti - 1;
  }

  let out_ctx = ctx.add_bind_unchecked (Binding.new_term_def (f.id, fn_type));
  let fn_ctx = out_ctx.enter_function (&f.type_params, &f.args);

  let inf = Infer.mk (ctx.mod_reg, ctx.reg);
  inf.expect_returns.push f.ret_type;

  let opt_ret: Expect 'm = Expect.expect_sub f.ret_type;
  match inf.infer_term_res (&fn_ctx, &f.body, false, &opt_ret) {
    ok pair => {
      let (body_term, _) = pair;
      inf.state.apply_defaults ();
      let solved_body = solve_term (&fn_ctx, &inf.state, &body_term);
      let opt_unsolved = find_unsolved_let_evar &solved_body;
      if opt_unsolved is some vname {
        let err = StringBuilder.mk ctx.reg;
        format (&err, "cannot infer type for let variable \"{vname}\"; please add a type annotation");
        let emsg = err.freeze ();
        return (Optional.some emsg, *f, *ctx);
      }
      let out_fn = *f;
      out_fn.body <- solved_body;
      (Optional.none (), out_fn, out_ctx)
    },
    err msg => (Optional.some msg, *f, *ctx)
  }
}
}
