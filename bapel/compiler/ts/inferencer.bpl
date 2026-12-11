implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn find_struct_field_by_label ['m: Region](fields: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> Optional (IrType 'm) {
  let n: i64 = fields.size ();
  let i: i64 = 0;
  for i < n {
    let f: NamedType 'm (IrType 'm) = fields.get i;
    if f.id.view () == label.view () {
      return Optional::make_optional (*(f.typ.as_raw ()));
    }
    i <- i + 1;
  }
  let opt_idx: Optional i64 = parse_i64 (label.view ());
  if opt_idx.has_value () {
    let idx: i64 = opt_idx.get_value ();
    if idx >= 0 && idx < n {
      let f: NamedType 'm (IrType 'm) = fields.get idx;
      return Optional::make_optional (*(f.typ.as_raw ()));
    }
  }
  Optional::none ()
}

fn find_tuple_elem_by_label ['m: Region](elems: &Vec 'm (IrType 'm), label: &String 'm) -> Optional (IrType 'm) {
  let opt_idx: Optional i64 = parse_i64 (label.view ());
  if opt_idx.has_value () {
    let idx: i64 = opt_idx.get_value ();
    if idx >= 0 && idx < elems.size () {
      return Optional::make_optional (elems.get idx);
    }
  }
  Optional::none ()
}

fn find_variant_tag_by_label ['m: Region](tags: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> Optional (IrType 'm) {
  let n: i64 = tags.size ();
  let i: i64 = 0;
  for i < n {
    let t: NamedType 'm (IrType 'm) = tags.get i;
    if t.id.view () == label.view () {
      return Optional::make_optional (*(t.typ.as_raw ()));
    }
    i <- i + 1;
  }
  let opt_idx: Optional i64 = parse_i64 (label.view ());
  if opt_idx.has_value () {
    let idx: i64 = opt_idx.get_value ();
    if idx >= 0 && idx < n {
      let t: NamedType 'm (IrType 'm) = tags.get idx;
      return Optional::make_optional (*(t.typ.as_raw ()));
    }
  }
  Optional::none ()
}

fn has_field_or_elem_or_tag ['m: Region](obj_type: &IrType 'm, label: &String 'm) -> bool {
  match obj_type.data {
    struct_t fields => {
      let r: Optional (IrType 'm) = find_struct_field_by_label (&fields, label);
      r.has_value ()
    },
    tuple_t elems => {
      let r: Optional (IrType 'm) = find_tuple_elem_by_label (&elems, label);
      r.has_value ()
    },
    variant_t tags => {
      let r: Optional (IrType 'm) = find_variant_tag_by_label (&tags, label);
      r.has_value ()
    },
    _ => false
  }
}

fn is_ptr_type ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    app_t _ => t.base_name () == "Ptr",
    _ => false
  }
}

fn unwrap_ptr_inner ['m: Region](t: &IrType 'm) -> Optional (IrType 'm) {
  match t.data {
    app_t a => {
      if t.base_name () == "Ptr" {
        return Optional::make_optional [IrType 'm] (*(a.arg.as_raw ()));
      }
      Optional::none [IrType 'm] ()
    },
    _ => Optional::none [IrType 'm] ()
  }
}

fn wrap_ptr_get ['m: Region](mod_reg: RegionHandle 'm, cur_term: IrTerm 'm, inner: IrType 'm, pos: Pos) -> IrTerm 'm {
  let a_var: IrType 'm = IrType::new_var (String::from_view (mod_reg, "a"));
  let ptr_a: IrType 'm = IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, "Ptr")), a_var);
  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = String::from_view (mod_reg, "a"),
    kind = IrKind::new_type (),
    bounds = Vec::mk ['m, IrType 'm] mod_reg
  };
  let ptr_get_ty: IrType 'm = IrType::new_forall (mod_reg, 
    tp_a,
    IrType::new_fun (mod_reg, ptr_a, IrType::new_var (String::from_view (mod_reg, "a")))
  );
  let ptr_inner: IrType 'm = IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, "Ptr")), inner);
  let inst_ty: IrType 'm = IrType::new_fun (mod_reg, ptr_inner, inner);
  let var_term: IrTerm 'm = struct {
    data = variant { (IrTermData 'm (IrTerm 'm)) var_t = String::from_view (mod_reg, "Ptr::get") },
    typ = Optional::make_optional [IrType 'm] ptr_get_ty,
    pos = pos
  };
  let app_ty_term: IrTerm 'm = IrTerm::new_app_type (mod_reg, var_term, inner, Optional::make_optional [IrType 'm] inst_ty, pos);
  IrTerm::new_app_term (mod_reg, app_ty_term, cur_term, Optional::make_optional [IrType 'm] inner, pos)
}

fn unwrap_region_ptr_inner ['m: Region](t: &IrType 'm) -> (i64, IrType 'm, IrType 'm) {
  let unit_t: IrType 'm = IrType::new_unit ();
  match t.data {
    app_t outer => {
      let inner_fun: &IrType 'm = outer.fun.as_raw ();
      let elem: IrType 'm = *(outer.arg.as_raw ());
      match inner_fun.data {
        app_t inner_app => {
          let ctor: &IrType 'm = inner_app.fun.as_raw ();
          let reg: IrType 'm = *(inner_app.arg.as_raw ());
          let bn: StringView = ctor.base_name ();
          if bn == "RegionPtr" { return (1, reg, elem); }
          if bn == "RegionMutPtr" { return (2, reg, elem); }
          (0, unit_t, unit_t)
        },
        _ => (0, unit_t, unit_t)
      }
    },
    _ => (0, unit_t, unit_t)
  }
}

fn wrap_region_ptr_get ['m: Region](mod_reg: RegionHandle 'm, cur_term: IrTerm 'm, kind_id: i64, reg: IrType 'm, inner: IrType 'm, pos: Pos) -> IrTerm 'm {
  let ctor_name: stl::string = if kind_id == 1 { stl::string::from_view "RegionPtr" } else { stl::string::from_view "RegionMutPtr" };
  let fn_name: stl::string = if kind_id == 1 { stl::string::from_view "RegionPtr::get" } else { stl::string::from_view "RegionMutPtr::get" };
  let r_var: IrType 'm = IrType::new_var (String::from_view (mod_reg, "r"));
  let a_var: IrType 'm = IrType::new_var (String::from_view (mod_reg, "a"));
  let rptr_ra: IrType 'm = IrType::new_app (mod_reg, IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, ctor_name.view ())), r_var), a_var);
  let tp_r: TypeParam 'm (IrType 'm) = struct {
    var = String::from_view (mod_reg, "r"),
    kind = IrKind::new_region (),
    bounds = Vec::mk ['m, IrType 'm] mod_reg
  };
  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = String::from_view (mod_reg, "a"),
    kind = IrKind::new_type (),
    bounds = Vec::mk ['m, IrType 'm] mod_reg
  };
  let fn_ty: IrType 'm = IrType::new_forall (mod_reg, 
    tp_r,
    IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, rptr_ra, IrType::new_var (String::from_view (mod_reg, "a"))))
  );
  let rptr_reg_a: IrType 'm = IrType::new_app (mod_reg, IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, ctor_name.view ())), reg), IrType::new_var (String::from_view (mod_reg, "a")));
  let inst1_ty: IrType 'm = IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, rptr_reg_a, IrType::new_var (String::from_view (mod_reg, "a"))));
  let rptr_reg_inner: IrType 'm = IrType::new_app (mod_reg, IrType::new_app (mod_reg, IrType::new_name (String::from_view (mod_reg, ctor_name.view ())), reg), inner);
  let inst2_ty: IrType 'm = IrType::new_fun (mod_reg, rptr_reg_inner, inner);
  let var_term: IrTerm 'm = struct {
    data = variant { (IrTermData 'm (IrTerm 'm)) var_t = String::from_view (mod_reg, fn_name.view ()) },
    typ = Optional::make_optional [IrType 'm] fn_ty,
    pos = pos
  };
  let app1: IrTerm 'm = IrTerm::new_app_type (mod_reg, var_term, reg, Optional::make_optional [IrType 'm] inst1_ty, pos);
  let app2: IrTerm 'm = IrTerm::new_app_type (mod_reg, app1, inner, Optional::make_optional [IrType 'm] inst2_ty, pos);
  IrTerm::new_app_term (mod_reg, app2, cur_term, Optional::make_optional [IrType 'm] inner, pos)
}

fn strip_forall ['m: Region](typ: &IrType 'm) -> IrType 'm {
  let cur: IrType 'm = *typ;
  let looping: bool = true;
  for looping {
    match cur.data {
      forall_t fa => {
        cur <- *(fa.body.as_raw ());
      },
      _ => {
        looping <- false;
      }
    }
  }
  cur
}

fn adjust_receiver ['m: Region](mod_reg: RegionHandle 'm, recv: &IrTerm 'm, expects_ptr: bool, is_ptr: bool) -> IrTerm 'm {
  if expects_ptr && !is_ptr {
    return IrTerm::new_app_term (mod_reg, 
      IrTerm::new_var (String::from_view (mod_reg, "Ptr::mk")),
      *recv,
      Optional::none [IrType 'm] (),
      recv.pos
    );
  }
  if !expects_ptr && is_ptr {
    return IrTerm::new_app_term (mod_reg, 
      IrTerm::new_var (String::from_view (mod_reg, "Ptr::get")),
      *recv,
      Optional::none [IrType 'm] (),
      recv.pos
    );
  }
  *recv
}

fn lookup_projection_field ['m: Region](deref_type: &IrType 'm, label: &String 'm) -> Optional (IrType 'm) {
  match deref_type.data {
    struct_t fields => find_struct_field_by_label (&fields, label),
    tuple_t elems => find_tuple_elem_by_label (&elems, label),
    variant_t tags => find_variant_tag_by_label (&tags, label),
    _ => Optional::none [IrType 'm] ()
  }
}

scope ['m: Region, 'r: Region] {
fn infer_ok(t: IrTerm 'm, c: Context 'm 'r) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  let pair: (IrTerm 'm, Context 'm 'r) = (t, c);
  Result::ok [(IrTerm 'm, Context 'm 'r), String 'r] pair
}

fn infer_err(msg: String 'r) -> Result (IrTerm 'm, Context 'm 'r) (String 'r) {
  Result::err [(IrTerm 'm, Context 'm 'r), String 'r] msg
}

fn auto_deref_term(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  obj_term: IrTerm 'm,
  obj_raw: &IrType 'm,
  pos: Pos
) -> (IrTerm 'm, IrType 'm, IrType 'm) {
  let cur_term: IrTerm 'm = obj_term;
  let cur_raw: IrType 'm = state.solve_type obj_raw;
  let obj_type: IrType 'm = reduce_and_predicate_type (ctx, &cur_raw);
  let deref_type: IrType 'm = obj_type;
  for {
    let opt_inner: Optional (IrType 'm) = unwrap_ptr_inner (&deref_type);
    if opt_inner.has_value () {
      let inner: IrType 'm = opt_inner.get_value ();
      cur_term <- wrap_ptr_get (ctx.mod_reg, cur_term, inner, pos);
      cur_raw <- state.solve_type (&inner);
      deref_type <- reduce_and_predicate_type (ctx, &cur_raw);
    } else {
      let r_inner: (i64, IrType 'm, IrType 'm) = unwrap_region_ptr_inner (&deref_type);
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
  let none_t: Optional (IrType 'm) = Optional::none [IrType 'm] ();
  let rt: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, proj_term, false, &none_t)?;
  let obj_term: IrTerm 'm = rt.0;
  if !(obj_term.typ.has_value ()) {
    let out: IrTerm 'm = IrTerm::new_projection (ctx.mod_reg, obj_term, label, reduced_type, term.typ, pos);
    return infer_ok (out, *ctx);
  }
  let obj_raw: IrType 'm = obj_term.typ.get_value ();
  let deref: (IrTerm 'm, IrType 'm, IrType 'm) = auto_deref_term (ctx, state, obj_term, &obj_raw, pos);
  let cur_term: IrTerm 'm = deref.0;
  let obj_type: IrType 'm = deref.1;
  let deref_type: IrType 'm = deref.2;
  let opt_red: Optional (IrType 'm) = Optional::make_optional [IrType 'm] deref_type;

  let opt_field: Optional (IrType 'm) = lookup_projection_field (&deref_type, &label);
  if opt_field.has_value () {
    let ft: IrType 'm = opt_field.get_value ();
    unify (ctx, state, evar, &ft);
    let out: IrTerm 'm = IrTerm::new_projection (ctx.mod_reg, cur_term, label, opt_red, opt_field, pos);
    return infer_ok (out, *ctx);
  }

  let resolved_raw: IrType 'm = state.solve_type (&obj_raw);
  let lm: (bool, String 'm, IrType 'm) = ctx.lookup_method (&resolved_raw, &label);
  if lm.0 {
    let method_name: String 'm = lm.1;
    let method_type: IrType 'm = lm.2;
    let ft: IrType 'm = strip_forall (&method_type);
    match ft.data {
      fun_t fun_data => {
        let farg: &IrType 'm = fun_data.arg.as_raw ();
        let is_multi: bool = match farg.data {
          tuple_t elems => elems.size () > 0,
          _ => false
        };
        if !is_multi {
          let expects_ptr: bool = is_ptr_type farg;
          let is_ptr: bool = is_ptr_type (&obj_type);
          let adj: IrTerm 'm = adjust_receiver (ctx.mod_reg, &obj_term, expects_ptr, is_ptr);
          let new_fun: IrTerm 'm = IrTerm::new_var method_name;
          new_fun.pos <- pos;
          let rewritten: IrTerm 'm = IrTerm::new_app_term (ctx.mod_reg, new_fun, adj, none_t, pos);
          return infer_term_res (ctx, state, expect_returns, &rewritten, parent_is_app_type, expect_type);
        }
      },
      _ => ()
    }
  }

  let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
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
  let evar: IrType 'm = state.new_evar ();
  let solved_expect: Optional (IrType 'm) = if expect_type.has_value () {
    let et: IrType 'm = expect_type.get_value ();
    let s_et: IrType 'm = state.solve_type (&et);
    unify (ctx, state, &evar, &s_et);
    Optional::make_optional [IrType 'm] s_et
  } else {
    *expect_type
  };

  match infer_term_impl (ctx, state, expect_returns, &evar, term, parent_is_app_type, &solved_expect) {
    ok pair => {
      let out_term: IrTerm 'm = pair.0;
      if out_term.typ.has_value () {
        let t0: IrType 'm = out_term.typ.get_value ();
        let t1: IrType 'm = state.solve_type (&t0);
        let t2: IrType 'm = predicate_type (&(pair.1), &t1);
        out_term.typ <- Optional::make_optional [IrType 'm] t2;
      }
      infer_ok (out_term, pair.1)
    },
    err msg => {
      let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
      err.append (msg.view ());
      err.append "\n  inferring ";
      term.write_compact &err;
      infer_err (err.freeze ())
    }
  }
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
  let pos: Pos = term.pos;
  let none_t: Optional (IrType 'm) = Optional::none [IrType 'm] ();

  match term.data {
    app_term c => {
      let fun_ptr: &IrTerm 'm = c.fun.as_raw ();
      let is_proj: bool = match fun_ptr.data {
        projection _ => true,
        _ => false
      };
      if is_proj {
        match fun_ptr.data {
          projection proj => {
            let rp: (IrTerm 'm, Context 'm 'r) = infer_term_res (
              ctx, state, expect_returns, proj.term.as_raw (), false, &none_t
            )?;
            let recv_term: IrTerm 'm = rp.0;
            if recv_term.typ.has_value () {
              let rtt: IrType 'm = recv_term.typ.get_value ();
              let obj_type: IrType 'm = reduce_and_predicate_type (ctx, &rtt);
              if !has_field_or_elem_or_tag (&obj_type, &(proj.label)) {
                let resolved_rtt: IrType 'm = state.solve_type (&rtt);
                let lm: (bool, String 'm, IrType 'm) = ctx.lookup_method (&resolved_rtt, &(proj.label));
                if lm.0 {
                  let method_name: String 'm = lm.1;
                  let method_type: IrType 'm = lm.2;
                  let ft: IrType 'm = strip_forall (&method_type);
                  match ft.data {
                    fun_t fun_data => {
                      let farg: &IrType 'm = fun_data.arg.as_raw ();
                      let is_multi_arg: bool = false;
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
                      let expects_ptr: bool = is_ptr_type (&expected_receiver);
                      let is_ptr: bool = is_ptr_type (&obj_type);
                      let adj: IrTerm 'm = adjust_receiver (ctx.mod_reg, &recv_term, expects_ptr, is_ptr);
                      let arg_ptr: &IrTerm 'm = c.arg.as_raw ();
                      let new_arg: IrTerm 'm = adj;
                      if !is_multi_arg {
                        let bad_args: bool = match arg_ptr.data {
                          tuple_t elems => elems.size () > 0,
                          _ => false
                        };
                        if bad_args {
                          let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
                          err.append "method ";
                          err.append (method_name.view ());
                          err.append " takes no arguments, but was called with arguments";
                          return infer_err (err.freeze ());
                        }
                      } else {
                        let new_elems: Vec 'm (IrTerm 'm) = Vec::mk ['m, IrTerm 'm] ctx.mod_reg;
                        new_elems.push adj;
                        match arg_ptr.data {
                          tuple_t elems => {
                            let en: i64 = elems.size ();
                            let ei: i64 = 0;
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
                        let tup: IrTerm 'm = IrTerm::new_tuple new_elems;
                        tup.pos <- arg_ptr.pos;
                        new_arg <- tup;
                      }
                      let new_fun: IrTerm 'm = IrTerm::new_var method_name;
                      new_fun.pos <- fun_ptr.pos;
                      let rewritten: IrTerm 'm = IrTerm::new_app_term (ctx.mod_reg, new_fun, new_arg, none_t, pos);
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

      let rf: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, fun_ptr, false, &none_t)?;
      let fun_term: IrTerm 'm = rf.0;

      if !(fun_term.typ.has_value ()) {
        let ra: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.arg.as_raw (), false, &none_t)?;
        let out: IrTerm 'm = IrTerm::new_app_term (ctx.mod_reg, fun_term, ra.0, term.typ, pos);
        return infer_ok (out, *ctx);
      }

      let ftyp: IrType 'm = fun_term.typ.get_value ();
      match ftyp.data {
        fun_t f => {
          let arg_type: IrType 'm = *(f.arg.as_raw ());
          let ret_type: IrType 'm = *(f.ret.as_raw ());
          unify (ctx, state, evar, &ret_type);
          let opt_arg_t: Optional (IrType 'm) = Optional::make_optional [IrType 'm] (state.solve_type (&arg_type));
          let ra: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.arg.as_raw (), false, &opt_arg_t)?;
          let expected_ft: IrType 'm = IrType::new_fun (ctx.mod_reg, arg_type, *evar);
          unify (ctx, state, &ftyp, &expected_ft);
          let out: IrTerm 'm = IrTerm::new_app_term (ctx.mod_reg, fun_term, ra.0, Optional::make_optional [IrType 'm] ret_type, pos);
          return infer_ok (out, *ctx);
        },
        forall_t _ => {
          let fun_is_app: bool = match fun_term.data {
            app_term _ => true,
            _ => false
          };
          if !fun_is_app {
            let app_t: IrTerm 'm = IrTerm::new_app_type (ctx.mod_reg, fun_term, state.new_evar (), none_t, fun_term.pos);
            let next_term: IrTerm 'm = IrTerm::new_app_term (ctx.mod_reg, app_t, *(c.arg.as_raw ()), term.typ, pos);
            return infer_term_res (ctx, state, expect_returns, &next_term, parent_is_app_type, expect_type);
          }
          let ra: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.arg.as_raw (), false, &none_t)?;
          let out: IrTerm 'm = IrTerm::new_app_term (ctx.mod_reg, fun_term, ra.0, term.typ, pos);
          return infer_ok (out, *ctx);
        },
        _ => ()
      }
      let out: IrTerm 'm = IrTerm::new_app_term (ctx.mod_reg, fun_term, *(c.arg.as_raw ()), term.typ, pos);
      infer_ok (out, *ctx)
    },
    app_type c => {
      let rf: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.fun.as_raw (), true, &none_t)?;
      let fun_term: IrTerm 'm = rf.0;
      if !(fun_term.typ.has_value ()) {
        let out: IrTerm 'm = IrTerm::new_app_type (ctx.mod_reg, fun_term, c.arg, term.typ, pos);
        return infer_ok (out, *ctx);
      }
      let ftyp: IrType 'm = fun_term.typ.get_value ();
      match ftyp.data {
        forall_t fa => {
          let typ: IrType 'm = IrType::substitute_var (fa.body.as_raw (), ctx.mod_reg, fa.param.var.view (), &(c.arg));
          unify (ctx, state, evar, &typ);
          let out: IrTerm 'm = IrTerm::new_app_type (ctx.mod_reg, fun_term, c.arg, Optional::make_optional [IrType 'm] typ, pos);
          return infer_ok (out, *ctx);
        },
        _ => ()
      }
      let out: IrTerm 'm = IrTerm::new_app_type (ctx.mod_reg, fun_term, c.arg, term.typ, pos);
      infer_ok (out, *ctx)
    },
    assign c => {
      let rr: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.ret.as_raw (), false, &none_t)?;
      let ret_term: IrTerm 'm = rr.0;
      let ra: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.arg.as_raw (), false, &(ret_term.typ))?;
      let arg_term: IrTerm 'm = ra.0;
      let unit_t: IrType 'm = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      let out: IrTerm 'm = IrTerm::new_assign (ctx.mod_reg, arg_term, ret_term, Optional::make_optional [IrType 'm] unit_t, pos);
      infer_ok (out, *ctx)
    },
    block terms => {
      let cur_ctx: Context 'm 'r = ctx.enter_scope ();
      let new_terms: Vec 'm (IrTerm 'm) = Vec::mk ['m, IrTerm 'm] ctx.mod_reg;
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm 'm = terms.get i;
        let item_expect: Optional (IrType 'm) = if i + 1 == n { *expect_type } else { none_t };
        let r: (IrTerm 'm, Context 'm 'r) = infer_term_res (&cur_ctx, state, expect_returns, &t, false, &item_expect)?;
        new_terms.push r.0;
        cur_ctx <- r.1;
        i <- i + 1;
      }
      let out_typ: Optional (IrType 'm) = term.typ;
      if n > 0 {
        let last_t: IrTerm 'm = new_terms.get (n - 1);
        if last_t.typ.has_value () {
          let lt: IrType 'm = last_t.typ.get_value ();
          unify (&cur_ctx, state, evar, &lt);
          out_typ <- Optional::make_optional [IrType 'm] lt;
        }
      }
      let blk: IrTerm 'm = IrTerm::new_block (new_terms, out_typ, pos);
      infer_ok (blk, *ctx)
    },
    const_t lit => {
      if lit.is_rune () {
        let typ: IrType 'm = IrType::new_name (String::from_view (ctx.mod_reg, "i8"));
        unify (ctx, state, evar, &typ);
        let out: IrTerm 'm = *term;
        out.typ <- Optional::make_optional [IrType 'm] typ;
        return infer_ok (out, *ctx);
      }
      if lit.is_str () {
        let typ: IrType 'm = IrType::new_name (String::from_view (ctx.mod_reg, "StringView"));
        unify (ctx, state, evar, &typ);
        let out: IrTerm 'm = *term;
        out.typ <- Optional::make_optional [IrType 'm] typ;
        return infer_ok (out, *ctx);
      }
      if !parent_is_app_type {
        let def_name: StringView = if lit.is_int () { "i64" } else { "f64" };
        let def_s: String 'm = String::from_view (ctx.mod_reg, def_name);
        if expect_type.has_value () || ctx.contains_const (&def_s) {
          let def_t: IrType 'm = IrType::new_name def_s;
          let target_t: IrType 'm = if expect_type.has_value () {
            let et: IrType 'm = expect_type.get_value ();
            if ctx.contains_const (&def_s) {
              match et.data {
                exist_var_t eid => {
                  let dm: Map 'm i64 (IrType 'm) = state.defaults;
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
          let wrapped: IrTerm 'm = IrTerm::new_app_type (ctx.mod_reg, *term, target_t, none_t, pos);
          let opt_t: Optional (IrType 'm) = Optional::make_optional [IrType 'm] target_t;
          return infer_term_res (ctx, state, expect_returns, &wrapped, parent_is_app_type, &opt_t);
        }
      }
      let tp: TypeParam 'm (IrType 'm) = struct {
        var = String::from_view (ctx.mod_reg, "a"),
        kind = IrKind::new_type (),
        bounds = Vec::mk ['m, IrType 'm] ctx.mod_reg
      };
      let typ: IrType 'm = IrType::new_forall (ctx.mod_reg, tp, IrType::new_var (String::from_view (ctx.mod_reg, "a")));
      unify (ctx, state, evar, &typ);
      let out: IrTerm 'm = *term;
      out.typ <- Optional::make_optional [IrType 'm] typ;
      infer_ok (out, *ctx)
    },
    injection c => {
      let vt: IrType 'm = reduce_and_predicate_type (ctx, &(c.variant_type));
      match vt.data {
        variant_t tags => {
          let tn: i64 = tags.size ();
          let ti: i64 = 0;
          let found_idx: i64 = 0 - 1;
          let tag_type: IrType 'm = IrType::new_unit ();
          for ti < tn && found_idx < 0 {
            let tag: NamedType 'm (IrType 'm) = tags.get ti;
            if tag.id.view () == c.tag.view () {
              found_idx <- ti;
              tag_type <- *(tag.typ.as_raw ());
            }
            ti <- ti + 1;
          }
          if found_idx < 0 {
            let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
            err.append "tag ";
            err.append (c.tag.view ());
            err.append " is not a valid tag in variant type ";
            ir_type_write ['m, 'r] (&err, &vt);
            return infer_err (err.freeze ());
          }
          let opt_tt: Optional (IrType 'm) = Optional::make_optional [IrType 'm] tag_type;
          let rv: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.value.as_raw (), false, &opt_tt)?;
          unify (ctx, state, evar, &(c.variant_type));
          let out: IrTerm 'm = IrTerm::new_injection (ctx.mod_reg, 
            c.variant_type,
            c.tag,
            rv.0,
            Optional::make_optional [i64] found_idx,
            Optional::make_optional [IrType 'm] c.variant_type,
            pos
          );
          infer_ok (out, *ctx)
        },
        _ => {
          let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
          err.append "expected variant type; got ";
          ir_type_write ['m, 'r] (&err, &vt);
          infer_err (err.freeze ())
        }
      }
    },
    lambda c => {
      let empty_tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::empty ['m, TypeParam 'm (IrType 'm)] ();
      let args: Vec 'm (FunctionArg 'm) = Vec::mk ['m, FunctionArg 'm] ctx.mod_reg;
      args.push c.arg;
      let fn_ctx: Context 'm 'r = ctx.enter_function (&empty_tps, &args);

      let has_fun_expect: bool = false;
      let expect_body: IrType 'm = state.new_evar ();
      if expect_type.has_value () {
        let et: IrType 'm = expect_type.get_value ();
        match et.data {
          fun_t ft => {
            expect_body <- *(ft.ret.as_raw ());
            has_fun_expect <- true;
          },
          _ => ()
        }
      }

      expect_returns.push expect_body;
      let opt_eb: Optional (IrType 'm) = Optional::make_optional [IrType 'm] expect_body;
      let rb: Result (IrTerm 'm, Context 'm 'r) (String 'r) = infer_term_res (&fn_ctx, state, expect_returns, c.body.as_raw (), false, &opt_eb);
      expect_returns.pop_back ();
      let body_pair: (IrTerm 'm, Context 'm 'r) = rb?;

      let body_term: IrTerm 'm = body_pair.0;
      if !has_fun_expect && body_term.typ.has_value () {
        let bt: IrType 'm = body_term.typ.get_value ();
        unify (&fn_ctx, state, &expect_body, &bt);
        ()
      }
      let typ: IrType 'm = IrType::new_fun (ctx.mod_reg, c.arg.typ, expect_body);
      unify (ctx, state, evar, &typ);
      let out: IrTerm 'm = IrTerm::new_lambda (ctx.mod_reg, c.arg, body_term, Optional::make_optional [IrType 'm] typ, pos);
      infer_ok (out, *ctx)
    },
    let_t c => {
      if !(c.var_type.has_value ()) {
        let rv: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.value.as_raw (), false, &none_t)?;
        let val_term: IrTerm 'm = rv.0;
        if !(val_term.typ.has_value ()) {
          let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
          err.append "failed to infer type for let variable ";
          err.append (c.var.view ());
          err.append "; please add a type annotation";
          return infer_err (err.freeze ());
        }
        let raw_vt: IrType 'm = val_term.typ.get_value ();
        let var_type: IrType 'm = predicate_type (ctx, &raw_vt);
        let next_ctx: Context 'm 'r = if c.var.view () == "_" {
          *ctx
        } else {
          ctx.add_bind_unchecked (Binding::new_term_def (c.var, var_type))
        };
        unify (&next_ctx, state, evar, &var_type);
        let out: IrTerm 'm = IrTerm::new_let (ctx.mod_reg, 
          c.var,
          Optional::make_optional [IrType 'm] var_type,
          val_term,
          Optional::make_optional [IrType 'm] var_type,
          pos
        );
        return infer_ok (out, next_ctx);
      }
      let var_type: IrType 'm = c.var_type.get_value ();
      let next_ctx: Context 'm 'r = if c.var.view () == "_" {
        *ctx
      } else {
        ctx.add_bind_unchecked (Binding::new_term_def (c.var, var_type))
      };
      let opt_vt: Optional (IrType 'm) = Optional::make_optional [IrType 'm] var_type;
      let rv: (IrTerm 'm, Context 'm 'r) = infer_term_res (&next_ctx, state, expect_returns, c.value.as_raw (), false, &opt_vt)?;
      unify (&next_ctx, state, evar, &var_type);
      let out: IrTerm 'm = IrTerm::new_let (ctx.mod_reg, 
        c.var,
        c.var_type,
        rv.0,
        Optional::make_optional [IrType 'm] var_type,
        pos
      );
      infer_ok (out, next_ctx)
    },
    match_t c => {
      let rt: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, c.term.as_raw (), false, &none_t)?;
      let scr_term: IrTerm 'm = rt.0;
      if !(scr_term.typ.has_value ()) {
        let out: IrTerm 'm = IrTerm::new_match (ctx.mod_reg, scr_term, c.arms, term.typ, pos);
        return infer_ok (out, *ctx);
      }
      let scr_t: IrType 'm = scr_term.typ.get_value ();
      let obj_type: IrType 'm = reduce_and_predicate_type (ctx, &scr_t);
      match obj_type.data {
        variant_t tags => {
          let tn: i64 = tags.size ();
          let seen: Set 'r i64 = Set::mk ['r, i64] ctx.reg;
          let remaining: i64 = tn;
          let has_wildcard: bool = false;
          let match_type: Optional (IrType 'm) = Optional::none [IrType 'm] ();
          let new_arms: Vec 'm (MatchArm 'm (IrTerm 'm)) = Vec::mk ['m, MatchArm 'm (IrTerm 'm)] ctx.mod_reg;

          let an: i64 = c.arms.size ();
          let ai: i64 = 0;
          for ai < an {
            let arm: MatchArm 'm (IrTerm 'm) = c.arms.get ai;
            if has_wildcard {
              return infer_err (String::from_view (ctx.reg, "unreachable match arm after wildcard \"_\""));
            }
            let arm_ctx: Context 'm 'r = *ctx;
            let arm_idx: Optional i64 = Optional::none [i64] ();
            if arm.tag.view () == "_" {
              has_wildcard <- true;
            } else {
              let found_idx: i64 = 0 - 1;
              let tag_type: IrType 'm = IrType::new_unit ();
              let ti: i64 = 0;
              for ti < tn && found_idx < 0 {
                let tag: NamedType 'm (IrType 'm) = tags.get ti;
                if tag.id.view () == arm.tag.view () {
                  found_idx <- ti;
                  tag_type <- *(tag.typ.as_raw ());
                }
                ti <- ti + 1;
              }
              if found_idx < 0 {
                let msg: StringBuilder 'r = StringBuilder::mk ctx.reg;
                msg.append "tag ";
                msg.append (arm.tag.view ());
                msg.append " is not a valid tag of variant type ";
                ir_type_write ['m, 'r] (&msg, &obj_type);
                return infer_err (msg.freeze ());
              }
              if seen.contains (&found_idx) {
                let msg: StringBuilder 'r = StringBuilder::mk ctx.reg;
                msg.append "duplicate match arm for tag \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return infer_err (msg.freeze ());
              }
              seen.insert found_idx;
              remaining <- remaining - 1;
              arm_idx <- Optional::make_optional [i64] found_idx;
              arm_ctx <- arm_ctx.add_bind_unchecked (Binding::new_term_def (arm.arg, tag_type));
            }

            let expect_arm: Optional (IrType 'm) = if match_type.has_value () { match_type } else { *expect_type };
            let rb: (IrTerm 'm, Context 'm 'r) = infer_term_res (&arm_ctx, state, expect_returns, arm.body.as_raw (), false, &expect_arm)?;
            let bterm: IrTerm 'm = rb.0;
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
            let ti: i64 = 0;
            for ti < tn {
              if !(seen.contains (&ti)) {
                let tag: NamedType 'm (IrType 'm) = tags.get ti;
                let msg: StringBuilder 'r = StringBuilder::mk ctx.reg;
                msg.append "non-exhaustive match: missing tag \"";
                msg.append (tag.id.view ());
                msg.append "\" of variant type ";
                ir_type_write ['m, 'r] (&msg, &obj_type);
                return infer_err (msg.freeze ());
              }
              ti <- ti + 1;
            }
          }

          let out_typ: Optional (IrType 'm) = term.typ;
          if match_type.has_value () {
            let mt: IrType 'm = match_type.get_value ();
            unify (ctx, state, evar, &mt);
            out_typ <- match_type;
          }
          let out: IrTerm 'm = IrTerm::new_match (ctx.mod_reg, scr_term, new_arms, out_typ, pos);
          infer_ok (out, *ctx)
        },
        _ => {
          let out: IrTerm 'm = IrTerm::new_match (ctx.mod_reg, scr_term, c.arms, term.typ, pos);
          infer_ok (out, *ctx)
        }
      }
    },
    projection c => {
      infer_projection (ctx, state, expect_returns, evar, c.term.as_raw (), c.label, c.reduced_type, term, parent_is_app_type, expect_type, pos)
    },
    return_t expr => {
      let en: i64 = expect_returns.size ();
      if en == 0 {
        return infer_err (String::from_view (ctx.reg, "return statement must be inside a function or lambda"));
      }
      let ret_type: IrType 'm = expect_returns.get (en - 1);
      let opt_rt: Optional (IrType 'm) = Optional::make_optional [IrType 'm] ret_type;
      let re: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, expr.as_raw (), false, &opt_rt)?;
      let expr_term: IrTerm 'm = re.0;
      if expr_term.typ.has_value () {
        let et: IrType 'm = expr_term.typ.get_value ();
        unify (ctx, state, &ret_type, &et)?;
      }
      let out: IrTerm 'm = IrTerm::new_return (ctx.mod_reg, expr_term, Optional::make_optional [IrType 'm] (*evar), pos);
      infer_ok (out, *ctx)
    },
    loop_t body => {
      let rb: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, body.as_raw (), false, &none_t)?;
      let unit_t: IrType 'm = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      let out: IrTerm 'm = IrTerm::new_loop (ctx.mod_reg, rb.0, Optional::make_optional [IrType 'm] unit_t, pos);
      infer_ok (out, *ctx)
    },
    region_t r => {
      if !(ctx.is_region_in_scope (&(r.parent))) {
        let msg: StringBuilder 'r = StringBuilder::mk ctx.reg;
        msg.append "unknown parent region \"";
        msg.append (r.parent.view ());
        msg.append "\"";
        return infer_err (msg.freeze ());
      }
      let reg_ctx: Context 'm 'r = ctx.add_bind_unchecked (Binding::new_region (r.name, r.parent));
      let handle_ty: IrType 'm = IrType::new_app (ctx.mod_reg, 
        IrType::new_name (String::from_view (ctx.mod_reg, "RegionHandle")),
        IrType::new_name r.name
      );
      reg_ctx <- reg_ctx.add_bind_unchecked (Binding::new_term_def (r.name, handle_ty));
      let rb: (IrTerm 'm, Context 'm 'r) = infer_term_res (&reg_ctx, state, expect_returns, r.body.as_raw (), false, expect_type)?;
      let out_typ: Optional (IrType 'm) = rb.0.typ;
      if out_typ.has_value () {
        let bt: IrType 'm = out_typ.get_value ();
        unify (ctx, state, evar, &bt);
        ()
      }
      let out: IrTerm 'm = IrTerm::new_region (ctx.mod_reg, r.name, r.parent, rb.0, out_typ, pos);
      infer_ok (out, *ctx)
    },
    break_t _ => {
      let unit_t: IrType 'm = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      infer_ok (IrTerm::new_break (Optional::make_optional [IrType 'm] unit_t, pos), *ctx)
    },
    try_t expr => {
      let en: i64 = expect_returns.size ();
      if en == 0 {
        return infer_err (String::from_view (ctx.reg, "'?' operator must be inside a function or lambda"));
      }
      let ret_type: IrType 'm = expect_returns.get (en - 1);
      let ret_solved: IrType 'm = state.solve_type (&ret_type);
      let ret_base: StringView = ret_solved.base_name ();
      let ret_args: Vec 'm (IrType 'm) = ret_solved.app_args ctx.mod_reg;
      if ret_base != "Result" || ret_args.size () != 2 {
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "'?' operator requires enclosing function to return Result, got ";
        ir_type_write ['m, 'r] (&err, &ret_solved);
        return infer_err (err.freeze ());
      }
      let ret_err_type: IrType 'm = ret_args.get 1;

      let re: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, expr.as_raw (), false, &none_t)?;
      let expr_term: IrTerm 'm = re.0;
      if !(expr_term.typ.has_value ()) {
        return infer_err (String::from_view (ctx.reg, "'?' operator operand has no type"));
      }
      let expr_typ: IrType 'm = expr_term.typ.get_value ();
      let expr_solved: IrType 'm = state.solve_type (&expr_typ);
      let expr_base: StringView = expr_solved.base_name ();
      let expr_args: Vec 'm (IrType 'm) = expr_solved.app_args ctx.mod_reg;
      if expr_base != "Result" || expr_args.size () != 2 {
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "'?' operator requires a Result operand, got ";
        ir_type_write ['m, 'r] (&err, &expr_solved);
        return infer_err (err.freeze ());
      }
      let ok_type: IrType 'm = expr_args.get 0;
      let err_type: IrType 'm = expr_args.get 1;

      unify (ctx, state, &err_type, &ret_err_type)?;
      unify (ctx, state, evar, &ok_type)?;

      let ok_var_name: stl::string = stl::string::from_view "__try_v";
      let err_var_name: stl::string = stl::string::from_view "__try_e";
      let ok_body: IrTerm 'm = IrTerm::mk (
        variant { (IrTermData 'm (IrTerm 'm)) var_t = String::from_view (ctx.mod_reg, ok_var_name.view ()) },
        Optional::make_optional [IrType 'm] ok_type,
        pos
      );
      let err_var: IrTerm 'm = IrTerm::mk (
        variant { (IrTermData 'm (IrTerm 'm)) var_t = String::from_view (ctx.mod_reg, err_var_name.view ()) },
        Optional::make_optional [IrType 'm] err_type,
        pos
      );
      let err_inj: IrTerm 'm = IrTerm::new_injection (ctx.mod_reg, 
        ret_solved,
        String::from_view (ctx.mod_reg, "err"),
        err_var,
        Optional::make_optional [i64] 1,
        Optional::make_optional [IrType 'm] ret_solved,
        pos
      );
      let err_ret: IrTerm 'm = IrTerm::new_return (ctx.mod_reg, 
        err_inj,
        Optional::make_optional [IrType 'm] ret_solved,
        pos
      );
      let arms: Vec 'm (MatchArm 'm (IrTerm 'm)) = Vec::mk ['m, MatchArm 'm (IrTerm 'm)] ctx.mod_reg;
      arms.push (struct {
        tag = String::from_view (ctx.mod_reg, "ok"),
        arg = String::from_view (ctx.mod_reg, ok_var_name.view ()),
        body = ctx.mod_reg.alloc ok_body,
        index = Optional::make_optional [i64] 0
      });
      arms.push (struct {
        tag = String::from_view (ctx.mod_reg, "err"),
        arg = String::from_view (ctx.mod_reg, err_var_name.view ()),
        body = ctx.mod_reg.alloc err_ret,
        index = Optional::make_optional [i64] 1
      });
      let out: IrTerm 'm = IrTerm::new_match (ctx.mod_reg, 
        expr_term,
        arms,
        Optional::make_optional [IrType 'm] ok_type,
        pos
      );
      infer_ok (out, *ctx)
    },
    continue_t _ => {
      let unit_t: IrType 'm = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      infer_ok (IrTerm::new_continue (Optional::make_optional [IrType 'm] unit_t, pos), *ctx)
    },
    struct_t values => {
      let struct_type: Optional (IrType 'm) = none_t;
      if expect_type.has_value () {
        let et: IrType 'm = expect_type.get_value ();
        let red: IrType 'm = reduce_and_predicate_type (ctx, &et);
        match red.data {
          struct_t _ => {
            struct_type <- Optional::make_optional [IrType 'm] red;
          },
          _ => ()
        }
      }
      let new_vals: Vec 'm (LabelValue 'm (IrTerm 'm)) = Vec::mk ['m, LabelValue 'm (IrTerm 'm)] ctx.mod_reg;
      let result_fields: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] ctx.mod_reg;
      let n: i64 = values.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue 'm (IrTerm 'm) = values.get i;
        let field_expect: Optional (IrType 'm) = none_t;
        if struct_type.has_value () {
          let st: IrType 'm = struct_type.get_value ();
          match st.data {
            struct_t sfields => {
              field_expect <- find_struct_field_by_label (&sfields, &(lv.label));
            },
            _ => ()
          }
        }
        let rv: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, lv.value.as_raw (), false, &field_expect)?;
        let vt: IrTerm 'm = rv.0;
        new_vals.push (struct { label = lv.label, value = ctx.mod_reg.alloc vt });
        let ftyp: IrType 'm = if vt.typ.has_value () { vt.typ.get_value () } else { IrType::new_unit () };
        result_fields.push (struct { id = lv.label, typ = ctx.mod_reg.alloc ftyp });
        i <- i + 1;
      }
      let final_t: IrType 'm = if struct_type.has_value () {
        struct_type.get_value ()
      } else {
        IrType::new_struct result_fields
      };
      unify (ctx, state, evar, &final_t);
      let out: IrTerm 'm = IrTerm::new_struct (new_vals, Optional::make_optional [IrType 'm] final_t, pos);
      infer_ok (out, *ctx)
    },
    tuple_t elems => {
      let tuple_type: Optional (IrType 'm) = none_t;
      let tuple_elems: Vec 'm (IrType 'm) = Vec::empty ['m, IrType 'm] ();
      if expect_type.has_value () {
        let et: IrType 'm = expect_type.get_value ();
        let red: IrType 'm = reduce_and_predicate_type (ctx, &et);
        match red.data {
          tuple_t te => {
            tuple_type <- Optional::make_optional [IrType 'm] red;
            tuple_elems <- te;
          },
          _ => ()
        }
      }
      let new_elems: Vec 'm (IrTerm 'm) = Vec::mk ['m, IrTerm 'm] ctx.mod_reg;
      let result_elems: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] ctx.mod_reg;
      let n: i64 = elems.size ();
      let tn: i64 = tuple_elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm 'm = elems.get i;
        let elem_expect: Optional (IrType 'm) = if tuple_type.has_value () && i < tn {
          Optional::make_optional [IrType 'm] (tuple_elems.get i)
        } else {
          none_t
        };
        let re: (IrTerm 'm, Context 'm 'r) = infer_term_res (ctx, state, expect_returns, &e, false, &elem_expect)?;
        let et: IrTerm 'm = re.0;
        new_elems.push et;
        let etyp: IrType 'm = if et.typ.has_value () { et.typ.get_value () } else { IrType::new_unit () };
        result_elems.push etyp;
        i <- i + 1;
      }
      let final_t: IrType 'm = IrType::new_tuple result_elems;
      unify (ctx, state, evar, &final_t);
      let tup: IrTerm 'm = IrTerm::new_tuple new_elems;
      let out: IrTerm 'm = tup;
      out.typ <- Optional::make_optional [IrType 'm] final_t;
      out.pos <- pos;
      infer_ok (out, *ctx)
    },
    type_abs c => {
      let tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] ctx.mod_reg;
      tps.push c.param;
      let empty_args: Vec 'm (FunctionArg 'm) = Vec::empty ['m, FunctionArg 'm] ();
      let abs_ctx: Context 'm 'r = ctx.enter_function (&tps, &empty_args);
      let rb: (IrTerm 'm, Context 'm 'r) = infer_term_res (&abs_ctx, state, expect_returns, c.body.as_raw (), false, &none_t)?;
      let bterm: IrTerm 'm = rb.0;
      let out_typ: Optional (IrType 'm) = term.typ;
      if bterm.typ.has_value () {
        let ft: IrType 'm = IrType::new_forall (ctx.mod_reg, c.param, bterm.typ.get_value ());
        unify (ctx, state, evar, &ft);
        out_typ <- Optional::make_optional [IrType 'm] ft;
      }
      let out: IrTerm 'm = IrTerm::new_type_abs (ctx.mod_reg, c.param, bterm, out_typ, pos);
      infer_ok (out, *ctx)
    },
    var_t id => {
      let opt_t: Optional (IrType 'm) = ctx.lookup_term (&id);
      if opt_t.has_value () {
        let vt: IrType 'm = opt_t.get_value ();
        unify (ctx, state, evar, &vt);
        let out: IrTerm 'm = *term;
        out.typ <- opt_t;
        return infer_ok (out, *ctx);
      }
      let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
      err.append "term variable \"";
      err.append (id.view ());
      err.append "\" is undefined";
      infer_err (err.freeze ())
    }
  }
}

pub fn infer_function(ctx: &Context 'm 'r, f: &IrFunction 'm) -> (Optional stl::string, IrFunction 'm, Context 'm 'r) {
  let arg_types: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] ctx.mod_reg;
  let an: i64 = f.args.size ();
  let ai: i64 = 0;
  for ai < an {
    let a: FunctionArg 'm = f.args.get ai;
    arg_types.push a.typ;
    ai <- ai + 1;
  }
  let arg_t: IrType 'm = if an == 1 {
    arg_types.get 0
  } else {
    IrType::new_tuple arg_types
  };
  let fn_type: IrType 'm = IrType::new_fun (ctx.mod_reg, arg_t, f.ret_type);
  let tn: i64 = f.type_params.size ();
  let ti: i64 = tn - 1;
  for ti >= 0 {
    let tp: TypeParam 'm (IrType 'm) = f.type_params.get ti;
    fn_type <- IrType::new_forall (ctx.mod_reg, tp, fn_type);
    ti <- ti - 1;
  }

  let out_ctx: Context 'm 'r = ctx.add_bind_unchecked (Binding::new_term_def (f.id, fn_type));
  let fn_ctx: Context 'm 'r = out_ctx.enter_function (&(f.type_params), &(f.args));

  let state: UnificationState 'm = UnificationState::mk (ctx.mod_reg);
  let expect_returns: Vec 'r (IrType 'm) = Vec::mk ['r, IrType 'm] ctx.reg;
  expect_returns.push f.ret_type;

  let opt_ret: Optional (IrType 'm) = Optional::make_optional [IrType 'm] f.ret_type;
  match infer_term_res (&fn_ctx, &state, &expect_returns, &(f.body), false, &opt_ret) {
    ok pair => {
      state.apply_defaults ();
      let solved_body: IrTerm 'm = solve_term (&fn_ctx, &state, &(pair.0));
      let opt_unsolved: Optional (String 'm) = find_unsolved_let_evar (&solved_body);
      if opt_unsolved.has_value () {
        let vname: String 'm = opt_unsolved.get_value ();
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "cannot infer type for let variable \"";
        err.append (vname.view ());
        err.append "\"; please add a type annotation";
        let emsg: String 'r = err.freeze ();
        return (Optional::make_optional [stl::string] (stl::string::from_view (emsg.view ())), *f, *ctx);
      }
      let out_fn: IrFunction 'm = *f;
      out_fn.body <- solved_body;
      (Optional::none [stl::string] (), out_fn, out_ctx)
    },
    err msg => (Optional::make_optional [stl::string] (stl::string::from_view (msg.view ())), *f, *ctx)
  }
}
}
