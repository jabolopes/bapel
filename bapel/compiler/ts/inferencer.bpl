implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn wrap_ptr_get ['m: Region](mod_reg: RegionHandle 'm, cur_term: IrTerm 'm, inner: IrType 'm, pos: Pos) -> IrTerm 'm {
  let a_var = IrType::new_var (String::from_view (mod_reg, "a"));
  let ptr_a = IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, "Ptr")), a_var);
  let tp_a = struct {
    var = String::from_view (mod_reg, "a"),
    kind = IrKind::new_type ['m] (),
    bounds = Vec::mk ['m, IrType 'm] mod_reg
  };
  let ptr_get_ty = IrType::new_forall (mod_reg, 
    tp_a,
    IrType::new_fun (mod_reg, ptr_a, IrType::new_var (String::from_view (mod_reg, "a")))
  );
  let ptr_inner = IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, "Ptr")), inner);
  let inst_ty = IrType::new_fun (mod_reg, ptr_inner, inner);
  let var_term: IrTerm 'm = struct {
    data = variant { (IrTermData 'm (IrTerm 'm)) var_t = String::from_view (mod_reg, "Ptr::get") },
    typ = Optional::make_optional ptr_get_ty,
    pos = pos
  };
  let app_ty_term = IrTerm::new_app_type (mod_reg, var_term, inner, Optional::make_optional inst_ty, pos);
  IrTerm::new_app_term (mod_reg, app_ty_term, cur_term, Optional::make_optional inner, pos)
}

fn wrap_region_ptr_get ['m: Region](mod_reg: RegionHandle 'm, cur_term: IrTerm 'm, kind_id: i64, reg: IrType 'm, inner: IrType 'm, pos: Pos) -> IrTerm 'm {
  let ctor_name = if kind_id == 1 { stl::string::from_view "RegionPtr" } else { stl::string::from_view "RegionMutPtr" };
  let fn_name = if kind_id == 1 { stl::string::from_view "RegionPtr::get" } else { stl::string::from_view "RegionMutPtr::get" };
  let r_var = IrType::new_var (String::from_view (mod_reg, "r"));
  let a_var = IrType::new_var (String::from_view (mod_reg, "a"));
  let rptr_ra = IrType::new_app (mod_reg, IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, ctor_name.view ())), r_var), a_var);
  let tp_r = struct {
    var = String::from_view (mod_reg, "r"),
    kind = IrKind::new_region ['m] (),
    bounds = Vec::mk ['m, IrType 'm] mod_reg
  };
  let tp_a = struct {
    var = String::from_view (mod_reg, "a"),
    kind = IrKind::new_type ['m] (),
    bounds = Vec::mk ['m, IrType 'm] mod_reg
  };
  let fn_ty = IrType::new_forall (mod_reg, 
    tp_r,
    IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, rptr_ra, IrType::new_var (String::from_view (mod_reg, "a"))))
  );
  let rptr_reg_a = IrType::new_app (mod_reg, IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, ctor_name.view ())), reg), IrType::new_var (String::from_view (mod_reg, "a")));
  let inst1_ty = IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, rptr_reg_a, IrType::new_var (String::from_view (mod_reg, "a"))));
  let rptr_reg_inner = IrType::new_app (mod_reg, IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, ctor_name.view ())), reg), inner);
  let inst2_ty = IrType::new_fun (mod_reg, rptr_reg_inner, inner);
  let var_term: IrTerm 'm = struct {
    data = variant { (IrTermData 'm (IrTerm 'm)) var_t = String::from_view (mod_reg, fn_name.view ()) },
    typ = Optional::make_optional fn_ty,
    pos = pos
  };
  let app1 = IrTerm::new_app_type (mod_reg, var_term, reg, Optional::make_optional inst1_ty, pos);
  let app2 = IrTerm::new_app_type (mod_reg, app1, inner, Optional::make_optional inst2_ty, pos);
  IrTerm::new_app_term (mod_reg, app2, cur_term, Optional::make_optional inner, pos)
}

fn adjust_receiver ['m: Region](mod_reg: RegionHandle 'm, recv: &IrTerm 'm, expects_ptr: bool, is_ptr: bool) -> IrTerm 'm {
  if expects_ptr && !is_ptr {
    return IrTerm::new_app_term (mod_reg, 
      IrTerm::new_var (String::from_view (mod_reg, "Ptr::mk")),
      *recv,
      Optional::none (),
      recv.pos
    );
  }
  if !expects_ptr && is_ptr {
    return IrTerm::new_app_term (mod_reg, 
      IrTerm::new_var (String::from_view (mod_reg, "Ptr::get")),
      *recv,
      Optional::none (),
      recv.pos
    );
  }
  *recv
}

scope ['m: Region, 'r: Region] {
fn infer_ok(t: IrTerm 'm, c: Context 'm 'r) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let pair = (t, c);
  Result::ok pair
}

fn infer_err(msg: String 'r) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  Result::err msg
}

fn auto_deref_term(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  obj_term: IrTerm 'm,
  obj_raw: &IrType 'm,
  pos: Pos
) -> (IrTerm 'm, IrType 'm, IrType 'm) {
  let cur_term = obj_term;
  let cur_raw = state.solve_type obj_raw;
  let obj_type = reduce_and_predicate_type (ctx, &cur_raw);
  let deref_type = obj_type;
  for {
    let opt_inner = deref_type.unwrap_ptr ();
    if opt_inner.has_value () {
      let inner = opt_inner.get_value ();
      cur_term <- wrap_ptr_get (ctx.mod_reg, cur_term, inner, pos);
      cur_raw <- state.solve_type (&inner);
      deref_type <- reduce_and_predicate_type (ctx, &cur_raw);
    } else {
      let r_inner = deref_type.unwrap_region_ptr ();
      if r_inner.0 == 0 { break; }
      cur_term <- wrap_region_ptr_get (ctx.mod_reg, cur_term, r_inner.0, r_inner.1, r_inner.2, pos);
      cur_raw <- state.solve_type (&(r_inner.2));
      deref_type <- reduce_and_predicate_type (ctx, &cur_raw);
    }
  }
  (cur_term, obj_type, deref_type)
}

fn infer_projection(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  proj_term: &IrTerm 'm,
  label: String 'm,
  reduced_type: Optional (IrType 'm),
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let rt = infer_term_res (ctx, state, expect_returns, proj_term, false, &none_t)?;
  let obj_term = rt.0;
  if !(obj_term.typ.has_value ()) {
    let out = IrTerm::new_projection (ctx.mod_reg, obj_term, label, reduced_type, term.typ, pos);
    return infer_ok (out, *ctx);
  }
  let obj_raw = obj_term.typ.get_value ();
  let deref = auto_deref_term (ctx, state, obj_term, &obj_raw, pos);
  let cur_term = deref.0;
  let obj_type = deref.1;
  let deref_type = deref.2;
  let opt_red = Optional::make_optional deref_type;

  let opt_field = deref_type.lookup_projection_field (&label);
  if opt_field.has_value () {
    let ft = opt_field.get_value ();
    unify (ctx, state, evar, &ft);
    let out = IrTerm::new_projection (ctx.mod_reg, cur_term, label, opt_red, opt_field, pos);
    return infer_ok (out, *ctx);
  }

  let resolved_raw = state.solve_type (&obj_raw);
  let lm = ctx.lookup_method (&resolved_raw, &label);
  if lm.0 {
    let method_name = lm.1;
    let method_type = lm.2;
    let ft = method_type.forall_body ();
    match ft.data {
      fun_t fun_data => {
        let farg: &IrType 'm = fun_data.arg.as_raw ();
        let is_multi = match farg.data {
          tuple_t elems => elems.size () > 0,
          _ => false
        };
        if !is_multi {
          let expects_ptr = farg.is_ptr ();
          let is_ptr = obj_type.is_ptr ();
          let adj = adjust_receiver (ctx.mod_reg, &obj_term, expects_ptr, is_ptr);
          let new_fun = IrTerm::new_var method_name;
          new_fun.pos <- pos;
          let rewritten = IrTerm::new_app_term (ctx.mod_reg, new_fun, adj, none_t, pos);
          return infer_term_res (ctx, state, expect_returns, &rewritten, parent_is_app_type, expect_type);
        }
      },
      _ => ()
    }
  }

  let err = StringBuilder::mk ctx.reg;
  err.append "type ";
  ir_type_write ['m, 'r] (&err, &obj_type);
  err.append " has no field or method named \"";
  err.append (label.view ());
  err.append "\"";
  infer_err (err.freeze ())
}

fn infer_term_res(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Optional (IrType 'm)
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let evar = state.new_evar ();
  let solved_expect = if expect_type.has_value () {
    let et = expect_type.get_value ();
    let s_et = state.solve_type (&et);
    unify (ctx, state, &evar, &s_et);
    Optional::make_optional s_et
  } else {
    *expect_type
  };

  match infer_term_impl (ctx, state, expect_returns, &evar, term, parent_is_app_type, &solved_expect) {
    ok pair => {
      let out_term = pair.0;
      if out_term.typ.has_value () {
        let t0 = out_term.typ.get_value ();
        let t1 = state.solve_type (&t0);
        let t2 = predicate_type (&(pair.1), &t1);
        out_term.typ <- Optional::make_optional t2;
      }
      infer_ok (out_term, pair.1)
    },
    err msg => {
      let err = StringBuilder::mk ctx.reg;
      err.append (msg.view ());
      err.append "\n  inferring ";
      term.write_compact &err;
      infer_err (err.freeze ())
    }
  }
}

fn infer_app_term(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  fun_ptr: &IrTerm 'm,
  arg_ptr: &IrTerm 'm,
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let is_proj = match fun_ptr.data {
    projection _ => true,
    _ => false
  };
  if is_proj {
    match fun_ptr.data {
      projection proj => {
        let rp = infer_term_res (
          ctx, state, expect_returns, proj.term.as_raw (), false, &none_t
        )?;
        let recv_term = rp.0;
        if recv_term.typ.has_value () {
          let rtt = recv_term.typ.get_value ();
          let obj_type = reduce_and_predicate_type (ctx, &rtt);
          let opt_pf = obj_type.lookup_projection_field (&(proj.label));
          if !(opt_pf.has_value ()) {
            let resolved_rtt = state.solve_type (&rtt);
            let lm = ctx.lookup_method (&resolved_rtt, &(proj.label));
            if lm.0 {
              let method_name = lm.1;
              let method_type = lm.2;
              let ft = method_type.forall_body ();
              match ft.data {
                fun_t fun_data => {
                  let farg = fun_data.arg.as_raw ();
                  let is_multi_arg = false;
                  let expected_receiver: IrType 'm = *farg;
                  match farg.data {
                    tuple_t elems => {
                      if elems.size () > 0 {
                        expected_receiver <- elems.get 0;
                        is_multi_arg <- true;
                      }
                    },
                    _ => ()
                  }
                  let expects_ptr = expected_receiver.is_ptr ();
                  let is_ptr = obj_type.is_ptr ();
                  let adj = adjust_receiver (ctx.mod_reg, &recv_term, expects_ptr, is_ptr);
                  let new_arg = adj;
                  if !is_multi_arg {
                    let bad_args = match arg_ptr.data {
                      tuple_t elems => elems.size () > 0,
                      _ => false
                    };
                    if bad_args {
                      let err = StringBuilder::mk ctx.reg;
                      err.append "method ";
                      err.append (method_name.view ());
                      err.append " takes no arguments, but was called with arguments";
                      return infer_err (err.freeze ());
                    }
                  } else {
                    let new_elems = Vec::mk ctx.mod_reg;
                    new_elems.push adj;
                    match arg_ptr.data {
                      tuple_t elems => {
                        let en = elems.size ();
                        let ei = 0;
                        for ei < en {
                          new_elems.push (elems.get ei);
                          ei <- ei + 1;
                        }
                      },
                      _ => {
                        new_elems.push (*arg_ptr);
                        ()
                      }
                    }
                    let tup = IrTerm::new_tuple new_elems;
                    tup.pos <- arg_ptr.pos;
                    new_arg <- tup;
                  }
                  let new_fun = IrTerm::new_var method_name;
                  new_fun.pos <- fun_ptr.pos;
                  let rewritten = IrTerm::new_app_term (ctx.mod_reg, new_fun, new_arg, none_t, pos);
                  return infer_term_res (ctx, state, expect_returns, &rewritten, parent_is_app_type, expect_type);
                },
                _ => ()
              }
            }
          }
        }
      },
      _ => ()
    }
  }

  let rf = infer_term_res (ctx, state, expect_returns, fun_ptr, false, &none_t)?;
  let fun_term = rf.0;

  if !(fun_term.typ.has_value ()) {
    let ra = infer_term_res (ctx, state, expect_returns, arg_ptr, false, &none_t)?;
    let out = IrTerm::new_app_term (ctx.mod_reg, fun_term, ra.0, term.typ, pos);
    return infer_ok (out, *ctx);
  }

  let ftyp = fun_term.typ.get_value ();
  match ftyp.data {
    fun_t f => {
      let arg_type = *(f.arg.as_raw ());
      let ret_type = *(f.ret.as_raw ());
      unify (ctx, state, evar, &ret_type);
      let opt_arg_t = Optional::make_optional (state.solve_type (&arg_type));
      let ra = infer_term_res (ctx, state, expect_returns, arg_ptr, false, &opt_arg_t)?;
      let expected_ft = IrType::new_fun (ctx.mod_reg, arg_type, *evar);
      unify (ctx, state, &ftyp, &expected_ft);
      let out = IrTerm::new_app_term (ctx.mod_reg, fun_term, ra.0, Optional::make_optional ret_type, pos);
      return infer_ok (out, *ctx);
    },
    forall_t _ => {
      let fun_is_app = match fun_term.data {
        app_term _ => true,
        _ => false
      };
      if !fun_is_app {
        let app_t = IrTerm::new_app_type (ctx.mod_reg, fun_term, state.new_evar (), none_t, fun_term.pos);
        let next_term = IrTerm::new_app_term (ctx.mod_reg, app_t, *arg_ptr, term.typ, pos);
        return infer_term_res (ctx, state, expect_returns, &next_term, parent_is_app_type, expect_type);
      }
      let ra = infer_term_res (ctx, state, expect_returns, arg_ptr, false, &none_t)?;
      let out = IrTerm::new_app_term (ctx.mod_reg, fun_term, ra.0, term.typ, pos);
      return infer_ok (out, *ctx);
    },
    _ => ()
  }
  let out = IrTerm::new_app_term (ctx.mod_reg, fun_term, *arg_ptr, term.typ, pos);
  infer_ok (out, *ctx)
}

fn infer_app_type(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  fun_ptr: &IrTerm 'm,
  arg_type: IrType 'm,
  term: &IrTerm 'm,
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let rf = infer_term_res (ctx, state, expect_returns, fun_ptr, true, &none_t)?;
  let fun_term = rf.0;
  if !(fun_term.typ.has_value ()) {
    let out = IrTerm::new_app_type (ctx.mod_reg, fun_term, arg_type, term.typ, pos);
    return infer_ok (out, *ctx);
  }
  let ftyp = fun_term.typ.get_value ();
  match ftyp.data {
    forall_t fa => {
      let typ = IrType::substitute_var (fa.body.as_raw (), ctx.mod_reg, fa.param.var.view (), &arg_type);
      unify (ctx, state, evar, &typ);
      let out = IrTerm::new_app_type (ctx.mod_reg, fun_term, arg_type, Optional::make_optional typ, pos);
      return infer_ok (out, *ctx);
    },
    _ => ()
  }
  let out = IrTerm::new_app_type (ctx.mod_reg, fun_term, arg_type, term.typ, pos);
  infer_ok (out, *ctx)
}

fn infer_block(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  terms: &Vec 'm (IrTerm 'm),
  term: &IrTerm 'm,
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let cur_ctx = ctx.enter_scope ();
  let new_terms = Vec::mk ctx.mod_reg;
  let n = terms.size ();
  let i = 0;
  for i < n {
    let t = terms.get i;
    let item_expect = if i + 1 == n { *expect_type } else { none_t };
    let r = infer_term_res (&cur_ctx, state, expect_returns, &t, false, &item_expect)?;
    new_terms.push r.0;
    cur_ctx <- r.1;
    i <- i + 1;
  }
  let out_typ = term.typ;
  if n > 0 {
    let last_t = new_terms.get (n - 1);
    if last_t.typ.has_value () {
      let lt = last_t.typ.get_value ();
      unify (&cur_ctx, state, evar, &lt);
      out_typ <- Optional::make_optional lt;
    }
  }
  let blk = IrTerm::new_block (new_terms, out_typ, pos);
  infer_ok (blk, *ctx)
}

fn infer_const(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  lit: &IrLiteral,
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  if lit.is_rune () {
    let typ = IrType::new_name (String::from_view (ctx.mod_reg, "i8"));
    unify (ctx, state, evar, &typ);
    let out = *term;
    out.typ <- Optional::make_optional typ;
    return infer_ok (out, *ctx);
  }
  if lit.is_str () {
    let typ = IrType::new_app (ctx.mod_reg, IrType::new_name (String::from_view (ctx.mod_reg, "String")), IrType::new_name (String::from_view (ctx.mod_reg, "Static")));
    unify (ctx, state, evar, &typ);
    let out = *term;
    out.typ <- Optional::make_optional typ;
    return infer_ok (out, *ctx);
  }
  if !parent_is_app_type {
    let def_name = if lit.is_int () { "i64" } else { "f64" };
    let def_s = String::from_view (ctx.mod_reg, def_name);
    if expect_type.has_value () || ctx.contains_const (&def_s) {
      let def_t = IrType::new_name def_s;
      let target_t = if expect_type.has_value () {
        let et = expect_type.get_value ();
        if ctx.contains_const (&def_s) {
          match et.data {
            exist_var_t eid => {
              let dm = state.defaults;
              dm.insert (eid, def_t);
              ()
            },
            _ => ()
          }
        }
        et
      } else {
        state.new_evar_with_default def_t
      };
      let wrapped = IrTerm::new_app_type (ctx.mod_reg, *term, target_t, none_t, pos);
      let opt_t = Optional::make_optional target_t;
      return infer_term_res (ctx, state, expect_returns, &wrapped, parent_is_app_type, &opt_t);
    }
  }
  let tp = struct {
    var = String::from_view (ctx.mod_reg, "a"),
    kind = IrKind::new_type ['m] (),
    bounds = Vec::mk ['m, IrType 'm] ctx.mod_reg
  };
  let typ = IrType::new_forall (ctx.mod_reg, tp, IrType::new_var (String::from_view (ctx.mod_reg, "a")));
  unify (ctx, state, evar, &typ);
  let out = *term;
  out.typ <- Optional::make_optional typ;
  infer_ok (out, *ctx)
}

fn infer_injection(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  variant_type: IrType 'm,
  tag_name: String 'm,
  val_ptr: &IrTerm 'm,
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let vt = reduce_and_predicate_type (ctx, &variant_type);
  match vt.data {
    variant_t tags => {
      let tn = tags.size ();
      let ti = 0;
      let found_idx = 0 - 1;
      let tag_type = IrType::new_unit ();
      for ti < tn && found_idx < 0 {
        let tag = tags.get ti;
        if tag.id.view () == tag_name.view () {
          found_idx <- ti;
          tag_type <- *(tag.typ.as_raw ());
        }
        ti <- ti + 1;
      }
      if found_idx < 0 {
        let err = StringBuilder::mk ctx.reg;
        err.append "tag ";
        err.append (tag_name.view ());
        err.append " is not a valid tag in variant type ";
        ir_type_write ['m, 'r] (&err, &vt);
        return infer_err (err.freeze ());
      }
      let opt_tt = Optional::make_optional tag_type;
      let rv = infer_term_res (ctx, state, expect_returns, val_ptr, false, &opt_tt)?;
      unify (ctx, state, evar, &variant_type);
      let out = IrTerm::new_injection (ctx.mod_reg, 
        variant_type,
        tag_name,
        rv.0,
        Optional::make_optional found_idx,
        Optional::make_optional variant_type,
        pos
      );
      infer_ok (out, *ctx)
    },
    _ => {
      let err = StringBuilder::mk ctx.reg;
      err.append "expected variant type; got ";
      ir_type_write ['m, 'r] (&err, &vt);
      infer_err (err.freeze ())
    }
  }
}

fn infer_lambda(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  arg: FunctionArg 'm,
  body_ptr: &IrTerm 'm,
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let empty_tps = Vec::empty ();
  let args = Vec::mk ctx.mod_reg;
  args.push arg;
  let fn_ctx = ctx.enter_function (&empty_tps, &args);

  let has_fun_expect = false;
  let expect_body = state.new_evar ();
  if expect_type.has_value () {
    let et = expect_type.get_value ();
    match et.data {
      fun_t ft => {
        expect_body <- *(ft.ret.as_raw ());
        has_fun_expect <- true;
      },
      _ => ()
    }
  }

  expect_returns.push expect_body;
  let opt_eb = Optional::make_optional expect_body;
  let rb = infer_term_res (&fn_ctx, state, expect_returns, body_ptr, false, &opt_eb);
  expect_returns.pop_back ();
  let body_pair = rb?;

  let body_term = body_pair.0;
  if !has_fun_expect && body_term.typ.has_value () {
    let bt = body_term.typ.get_value ();
    unify (&fn_ctx, state, &expect_body, &bt);
    ()
  }
  let typ = IrType::new_fun (ctx.mod_reg, arg.typ, expect_body);
  unify (ctx, state, evar, &typ);
  let out = IrTerm::new_lambda (ctx.mod_reg, arg, body_term, Optional::make_optional typ, pos);
  infer_ok (out, *ctx)
}

fn infer_let(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  var_name: String 'm,
  var_type_opt: Optional (IrType 'm),
  val_ptr: &IrTerm 'm,
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  if !(var_type_opt.has_value ()) {
    let rv = infer_term_res (ctx, state, expect_returns, val_ptr, false, &none_t)?;
    let val_term = rv.0;
    if !(val_term.typ.has_value ()) {
      let err = StringBuilder::mk ctx.reg;
      err.append "failed to infer type for let variable ";
      err.append (var_name.view ());
      err.append "; please add a type annotation";
      return infer_err (err.freeze ());
    }
    let raw_vt = val_term.typ.get_value ();
    let var_type = predicate_type (ctx, &raw_vt);
    let next_ctx = if var_name.view () == "_" {
      *ctx
    } else {
      ctx.add_bind_unchecked (Binding::new_term_def (var_name, var_type))
    };
    unify (&next_ctx, state, evar, &var_type);
    let out = IrTerm::new_let (ctx.mod_reg, 
      var_name,
      Optional::make_optional var_type,
      val_term,
      Optional::make_optional var_type,
      pos
    );
    return infer_ok (out, next_ctx);
  }
  let var_type = var_type_opt.get_value ();
  let next_ctx = if var_name.view () == "_" {
    *ctx
  } else {
    ctx.add_bind_unchecked (Binding::new_term_def (var_name, var_type))
  };
  let opt_vt = Optional::make_optional var_type;
  let rv = infer_term_res (&next_ctx, state, expect_returns, val_ptr, false, &opt_vt)?;
  unify (&next_ctx, state, evar, &var_type);
  let out = IrTerm::new_let (ctx.mod_reg, 
    var_name,
    var_type_opt,
    rv.0,
    Optional::make_optional var_type,
    pos
  );
  infer_ok (out, next_ctx)
}

fn infer_match(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  scr_ptr: &IrTerm 'm,
  arms: Vec 'm (MatchArm 'm (IrTerm 'm)),
  term: &IrTerm 'm,
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let rt = infer_term_res (ctx, state, expect_returns, scr_ptr, false, &none_t)?;
  let scr_term = rt.0;
  if !(scr_term.typ.has_value ()) {
    let out = IrTerm::new_match (ctx.mod_reg, scr_term, arms, term.typ, pos);
    return infer_ok (out, *ctx);
  }
  let scr_t = scr_term.typ.get_value ();
  let obj_type = reduce_and_predicate_type (ctx, &scr_t);
  match obj_type.data {
    variant_t tags => {
      let tn = tags.size ();
      let seen = Set::mk ctx.reg;
      let remaining = tn;
      let has_wildcard = false;
      let match_type = Optional::none ();
      let new_arms = Vec::mk ctx.mod_reg;

      let an = arms.size ();
      let ai = 0;
      for ai < an {
        let arm = arms.get ai;
        if has_wildcard {
          return infer_err (String::from_view (ctx.reg, "unreachable match arm after wildcard \"_\""));
        }
        let arm_ctx = *ctx;
        let arm_idx = Optional::none ();
        if arm.tag.view () == "_" {
          has_wildcard <- true;
        } else {
          let found_idx = 0 - 1;
          let tag_type = IrType::new_unit ();
          let ti = 0;
          for ti < tn && found_idx < 0 {
            let tag = tags.get ti;
            if tag.id.view () == arm.tag.view () {
              found_idx <- ti;
              tag_type <- *(tag.typ.as_raw ());
            }
            ti <- ti + 1;
          }
          if found_idx < 0 {
            let msg = StringBuilder::mk ctx.reg;
            msg.append "tag ";
            msg.append (arm.tag.view ());
            msg.append " is not a valid tag of variant type ";
            ir_type_write ['m, 'r] (&msg, &obj_type);
            return infer_err (msg.freeze ());
          }
          if seen.contains (&found_idx) {
            let msg = StringBuilder::mk ctx.reg;
            msg.append "duplicate match arm for tag \"";
            msg.append (arm.tag.view ());
            msg.append "\"";
            return infer_err (msg.freeze ());
          }
          seen.insert found_idx;
          remaining <- remaining - 1;
          arm_idx <- Optional::make_optional found_idx;
          arm_ctx <- arm_ctx.add_bind_unchecked (Binding::new_term_def (arm.arg, tag_type));
        }

        let expect_arm = if match_type.has_value () { match_type } else { *expect_type };
        let rb = infer_term_res (&arm_ctx, state, expect_returns, arm.body.as_raw (), false, &expect_arm)?;
        let bterm = rb.0;
        if !(match_type.has_value ()) && bterm.typ.has_value () {
          match_type <- bterm.typ;
        }
        new_arms.push (struct {
          tag = arm.tag,
          arg = arm.arg,
          body = ctx.mod_reg.alloc bterm,
          index = arm_idx
        });
        ai <- ai + 1;
      }

      if !has_wildcard && remaining > 0 {
        let ti = 0;
        for ti < tn {
          if !(seen.contains (&ti)) {
            let tag = tags.get ti;
            let msg = StringBuilder::mk ctx.reg;
            msg.append "non-exhaustive match: missing tag \"";
            msg.append (tag.id.view ());
            msg.append "\" of variant type ";
            ir_type_write ['m, 'r] (&msg, &obj_type);
            return infer_err (msg.freeze ());
          }
          ti <- ti + 1;
        }
      }

      let out_typ = term.typ;
      if match_type.has_value () {
        let mt = match_type.get_value ();
        unify (ctx, state, evar, &mt);
        out_typ <- match_type;
      }
      let out = IrTerm::new_match (ctx.mod_reg, scr_term, new_arms, out_typ, pos);
      infer_ok (out, *ctx)
    },
    _ => {
      let out = IrTerm::new_match (ctx.mod_reg, scr_term, arms, term.typ, pos);
      infer_ok (out, *ctx)
    }
  }
}

fn infer_return(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  expr_ptr: &IrTerm 'm,
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let en = expect_returns.size ();
  if en == 0 {
    return infer_err (String::from_view (ctx.reg, "return statement must be inside a function or lambda"));
  }
  let ret_type = expect_returns.get (en - 1);
  let opt_rt = Optional::make_optional ret_type;
  let re = infer_term_res (ctx, state, expect_returns, expr_ptr, false, &opt_rt)?;
  let expr_term = re.0;
  if expr_term.typ.has_value () {
    let et = expr_term.typ.get_value ();
    unify (ctx, state, &ret_type, &et)?;
  }
  let out = IrTerm::new_return (ctx.mod_reg, expr_term, Optional::make_optional (*evar), pos);
  infer_ok (out, *ctx)
}

fn infer_region(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  name: String 'm,
  parent: String 'm,
  body_ptr: &IrTerm 'm,
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  if !(ctx.is_region_in_scope (&parent)) {
    let msg = StringBuilder::mk ctx.reg;
    msg.append "unknown parent region \"";
    msg.append (parent.view ());
    msg.append "\"";
    return infer_err (msg.freeze ());
  }
  let reg_ctx = ctx.add_bind_unchecked (Binding::new_region (name, parent));
  let handle_ty = IrType::new_app (ctx.mod_reg, 
    IrType::new_name (String::from_view (ctx.mod_reg, "RegionHandle")),
    IrType::new_name name
  );
  reg_ctx <- reg_ctx.add_bind_unchecked (Binding::new_term_def (name, handle_ty));
  let rb = infer_term_res (&reg_ctx, state, expect_returns, body_ptr, false, expect_type)?;
  let out_typ = rb.0.typ;
  if out_typ.has_value () {
    let bt = out_typ.get_value ();
    unify (ctx, state, evar, &bt);
    ()
  }
  let out = IrTerm::new_region (ctx.mod_reg, name, parent, rb.0, out_typ, pos);
  infer_ok (out, *ctx)
}

fn infer_try(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  expr_ptr: &IrTerm 'm,
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let en = expect_returns.size ();
  if en == 0 {
    return infer_err (String::from_view (ctx.reg, "'?' operator must be inside a function or lambda"));
  }
  let ret_type = expect_returns.get (en - 1);
  let ret_solved = state.solve_type (&ret_type);
  let ret_base = ret_solved.base_name ();
  let ret_args = ret_solved.app_args ctx.mod_reg;
  if ret_base != "Result" || ret_args.size () != 2 {
    let err = StringBuilder::mk ctx.reg;
    err.append "'?' operator requires enclosing function to return Result, got ";
    ir_type_write ['m, 'r] (&err, &ret_solved);
    return infer_err (err.freeze ());
  }
  let ret_err_type = ret_args.get 1;

  let re = infer_term_res (ctx, state, expect_returns, expr_ptr, false, &none_t)?;
  let expr_term = re.0;
  if !(expr_term.typ.has_value ()) {
    return infer_err (String::from_view (ctx.reg, "'?' operator operand has no type"));
  }
  let expr_typ = expr_term.typ.get_value ();
  let expr_solved = state.solve_type (&expr_typ);
  let expr_base = expr_solved.base_name ();
  let expr_args = expr_solved.app_args ctx.mod_reg;
  if expr_base != "Result" || expr_args.size () != 2 {
    let err = StringBuilder::mk ctx.reg;
    err.append "'?' operator requires a Result operand, got ";
    ir_type_write ['m, 'r] (&err, &expr_solved);
    return infer_err (err.freeze ());
  }
  let ok_type = expr_args.get 0;
  let err_type = expr_args.get 1;

  unify (ctx, state, &err_type, &ret_err_type)?;
  unify (ctx, state, evar, &ok_type)?;

  let ok_var_name = stl::string::from_view "__try_v";
  let err_var_name = stl::string::from_view "__try_e";
  let ok_body = IrTerm::mk (
    variant { (IrTermData 'm (IrTerm 'm)) var_t = String::from_view (ctx.mod_reg, ok_var_name.view ()) },
    Optional::make_optional ok_type,
    pos
  );
  let err_var = IrTerm::mk (
    variant { (IrTermData 'm (IrTerm 'm)) var_t = String::from_view (ctx.mod_reg, err_var_name.view ()) },
    Optional::make_optional err_type,
    pos
  );
  let err_inj = IrTerm::new_injection (ctx.mod_reg, 
    ret_solved,
    String::from_view (ctx.mod_reg, "err"),
    err_var,
    Optional::make_optional 1,
    Optional::make_optional ret_solved,
    pos
  );
  let err_ret = IrTerm::new_return (ctx.mod_reg, 
    err_inj,
    Optional::make_optional ret_solved,
    pos
  );
  let arms = Vec::mk ctx.mod_reg;
  arms.push (struct {
    tag = String::from_view (ctx.mod_reg, "ok"),
    arg = String::from_view (ctx.mod_reg, ok_var_name.view ()),
    body = ctx.mod_reg.alloc ok_body,
    index = Optional::make_optional 0
  });
  arms.push (struct {
    tag = String::from_view (ctx.mod_reg, "err"),
    arg = String::from_view (ctx.mod_reg, err_var_name.view ()),
    body = ctx.mod_reg.alloc err_ret,
    index = Optional::make_optional 1
  });
  let out = IrTerm::new_match (ctx.mod_reg, 
    expr_term,
    arms,
    Optional::make_optional ok_type,
    pos
  );
  infer_ok (out, *ctx)
}

fn infer_struct(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  values: &Vec 'm (LabelValue 'm (IrTerm 'm)),
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let struct_type = none_t;
  if expect_type.has_value () {
    let et = expect_type.get_value ();
    let red = reduce_and_predicate_type (ctx, &et);
    match red.data {
      struct_t _ => {
        struct_type <- Optional::make_optional red;
      },
      _ => ()
    }
  }
  let new_vals = Vec::mk ctx.mod_reg;
  let result_fields = Vec::mk ctx.mod_reg;
  let n = values.size ();
  let i = 0;
  for i < n {
    let lv = values.get i;
    let field_expect = none_t;
    if struct_type.has_value () {
      let st = struct_type.get_value ();
      match st.data {
        struct_t sfields => {
          field_expect <- ir_find_named_type_by_label (&sfields, &(lv.label));
        },
        _ => ()
      }
    }
    let rv = infer_term_res (ctx, state, expect_returns, lv.value.as_raw (), false, &field_expect)?;
    let vt = rv.0;
    new_vals.push (struct { label = lv.label, value = ctx.mod_reg.alloc vt });
    let ftyp = if vt.typ.has_value () { vt.typ.get_value () } else { IrType::new_unit () };
    result_fields.push (struct { id = lv.label, typ = ctx.mod_reg.alloc ftyp });
    i <- i + 1;
  }
  let final_t = if struct_type.has_value () {
    struct_type.get_value ()
  } else {
    IrType::new_struct result_fields
  };
  unify (ctx, state, evar, &final_t);
  let out = IrTerm::new_struct (new_vals, Optional::make_optional final_t, pos);
  infer_ok (out, *ctx)
}

fn infer_tuple(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  elems: &Vec 'm (IrTerm 'm),
  expect_type: &Optional (IrType 'm),
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let tuple_type = none_t;
  let tuple_elems = Vec::empty ();
  if expect_type.has_value () {
    let et = expect_type.get_value ();
    let red = reduce_and_predicate_type (ctx, &et);
    match red.data {
      tuple_t te => {
        tuple_type <- Optional::make_optional red;
        tuple_elems <- te;
      },
      _ => ()
    }
  }
  let new_elems = Vec::mk ctx.mod_reg;
  let result_elems = Vec::mk ctx.mod_reg;
  let n = elems.size ();
  let tn = tuple_elems.size ();
  let i = 0;
  for i < n {
    let e = elems.get i;
    let elem_expect = if tuple_type.has_value () && i < tn {
      Optional::make_optional (tuple_elems.get i)
    } else {
      none_t
    };
    let re = infer_term_res (ctx, state, expect_returns, &e, false, &elem_expect)?;
    let et = re.0;
    new_elems.push et;
    let etyp = if et.typ.has_value () { et.typ.get_value () } else { IrType::new_unit () };
    result_elems.push etyp;
    i <- i + 1;
  }
  let final_t = IrType::new_tuple result_elems;
  unify (ctx, state, evar, &final_t);
  let tup = IrTerm::new_tuple new_elems;
  let out = tup;
  out.typ <- Optional::make_optional final_t;
  out.pos <- pos;
  infer_ok (out, *ctx)
}

fn infer_type_abs(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  param: TypeParam 'm (IrType 'm),
  body_ptr: &IrTerm 'm,
  term: &IrTerm 'm,
  pos: Pos
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let none_t = Optional::none ();
  let tps = Vec::mk ctx.mod_reg;
  tps.push param;
  let empty_args = Vec::empty ();
  let abs_ctx = ctx.enter_function (&tps, &empty_args);
  let rb = infer_term_res (&abs_ctx, state, expect_returns, body_ptr, false, &none_t)?;
  let bterm = rb.0;
  let out_typ = term.typ;
  if bterm.typ.has_value () {
    let ft = IrType::new_forall (ctx.mod_reg, param, bterm.typ.get_value ());
    unify (ctx, state, evar, &ft);
    out_typ <- Optional::make_optional ft;
  }
  let out = IrTerm::new_type_abs (ctx.mod_reg, param, bterm, out_typ, pos);
  infer_ok (out, *ctx)
}

fn infer_var(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  evar: &IrType 'm,
  id: &String 'm,
  term: &IrTerm 'm
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let opt_t = ctx.lookup_term id;
  if opt_t.has_value () {
    let vt = opt_t.get_value ();
    unify (ctx, state, evar, &vt);
    let out = *term;
    out.typ <- opt_t;
    return infer_ok (out, *ctx);
  }
  let err = StringBuilder::mk ctx.reg;
  err.append "term variable \"";
  err.append (id.view ());
  err.append "\" is undefined";
  infer_err (err.freeze ())
}

fn infer_term_impl(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  expect_returns: &Vec 'r (IrType 'm),
  evar: &IrType 'm,
  term: &IrTerm 'm,
  parent_is_app_type: bool,
  expect_type: &Optional (IrType 'm)
) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let pos = term.pos;
  let none_t = Optional::none ();

  match term.data {
    app_term c => infer_app_term (ctx, state, expect_returns, evar, c.fun.as_raw (), c.arg.as_raw (), term, parent_is_app_type, expect_type, pos),
    app_type c => infer_app_type (ctx, state, expect_returns, evar, c.fun.as_raw (), c.arg, term, pos),
    assign c => {
      let rr = infer_term_res (ctx, state, expect_returns, c.ret.as_raw (), false, &none_t)?;
      let ret_term = rr.0;
      let ra = infer_term_res (ctx, state, expect_returns, c.arg.as_raw (), false, &(ret_term.typ))?;
      let unit_t = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      infer_ok (IrTerm::new_assign (ctx.mod_reg, ra.0, ret_term, Optional::make_optional unit_t, pos), *ctx)
    },
    block terms => infer_block (ctx, state, expect_returns, evar, &terms, term, expect_type, pos),
    const_t lit => infer_const (ctx, state, expect_returns, evar, &lit, term, parent_is_app_type, expect_type, pos),
    injection c => infer_injection (ctx, state, expect_returns, evar, c.variant_type, c.tag, c.value.as_raw (), pos),
    lambda c => infer_lambda (ctx, state, expect_returns, evar, c.arg, c.body.as_raw (), expect_type, pos),
    let_t c => infer_let (ctx, state, expect_returns, evar, c.var, c.var_type, c.value.as_raw (), pos),
    match_t c => infer_match (ctx, state, expect_returns, evar, c.term.as_raw (), c.arms, term, expect_type, pos),
    projection c => infer_projection (ctx, state, expect_returns, evar, c.term.as_raw (), c.label, c.reduced_type, term, parent_is_app_type, expect_type, pos),
    return_t expr => infer_return (ctx, state, expect_returns, evar, expr.as_raw (), pos),
    loop_t body => {
      let rb = infer_term_res (ctx, state, expect_returns, body.as_raw (), false, &none_t)?;
      let unit_t = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      infer_ok (IrTerm::new_loop (ctx.mod_reg, rb.0, Optional::make_optional unit_t, pos), *ctx)
    },
    region_t r => infer_region (ctx, state, expect_returns, evar, r.name, r.parent, r.body.as_raw (), expect_type, pos),
    break_t _ => {
      let unit_t = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      infer_ok (IrTerm::new_break (Optional::make_optional unit_t, pos), *ctx)
    },
    try_t expr => infer_try (ctx, state, expect_returns, evar, expr.as_raw (), pos),
    continue_t _ => {
      let unit_t = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      infer_ok (IrTerm::new_continue (Optional::make_optional unit_t, pos), *ctx)
    },
    struct_t values => infer_struct (ctx, state, expect_returns, evar, &values, expect_type, pos),
    tuple_t elems => infer_tuple (ctx, state, expect_returns, evar, &elems, expect_type, pos),
    type_abs c => infer_type_abs (ctx, state, expect_returns, evar, c.param, c.body.as_raw (), term, pos),
    var_t id => infer_var (ctx, state, evar, &id, term)
  }
}

pub fn infer_function(ctx: &Context 'm 'r, f: &IrFunction 'm) -> (Optional stl::string, IrFunction 'm, Context 'm 'r) {
  let arg_types = Vec::mk ctx.mod_reg;
  let an = f.args.size ();
  let ai = 0;
  for ai < an {
    let a = f.args.get ai;
    arg_types.push a.typ;
    ai <- ai + 1;
  }
  let arg_t = if an == 1 {
    arg_types.get 0
  } else {
    IrType::new_tuple arg_types
  };
  let fn_type = IrType::new_fun (ctx.mod_reg, arg_t, f.ret_type);
  let tn = f.type_params.size ();
  let ti = tn - 1;
  for ti >= 0 {
    let tp = f.type_params.get ti;
    fn_type <- IrType::new_forall (ctx.mod_reg, tp, fn_type);
    ti <- ti - 1;
  }

  let out_ctx = ctx.add_bind_unchecked (Binding::new_term_def (f.id, fn_type));
  let fn_ctx = out_ctx.enter_function (&(f.type_params), &(f.args));

  let state = UnificationState::mk (ctx.mod_reg);
  let expect_returns = Vec::mk ctx.reg;
  expect_returns.push f.ret_type;

  let opt_ret = Optional::make_optional f.ret_type;
  match infer_term_res (&fn_ctx, &state, &expect_returns, &(f.body), false, &opt_ret) {
    ok pair => {
      state.apply_defaults ();
      let solved_body = solve_term (&fn_ctx, &state, &(pair.0));
      let opt_unsolved = find_unsolved_let_evar (&solved_body);
      if opt_unsolved.has_value () {
        let vname = opt_unsolved.get_value ();
        let err = StringBuilder::mk ctx.reg;
        err.append "cannot infer type for let variable \"";
        err.append (vname.view ());
        err.append "\"; please add a type annotation";
        let emsg = err.freeze ();
        return (Optional::make_optional (stl::string::from_view (emsg.view ())), *f, *ctx);
      }
      let out_fn = *f;
      out_fn.body <- solved_body;
      (Optional::none (), out_fn, out_ctx)
    },
    err msg => (Optional::make_optional (stl::string::from_view (msg.view ())), *f, *ctx)
  }
}
}
