implements bapel.compiler.ts

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

fn find_struct_field_by_label(fields: &Vector (NamedType IrType), label: &String) -> Optional IrType {
  let n: i64 = fields.size ();
  let i: i64 = 0;
  for i < n {
    let f: NamedType IrType = fields.get i;
    if f.id == *label {
      return Optional::make_optional (*(f.typ.get ()));
    }
    i <- i + 1;
  }
  let opt_idx: Optional i64 = parse_i64 (label.view ());
  if opt_idx.has_value () {
    let idx: i64 = opt_idx.get_value ();
    if idx >= 0 && idx < n {
      let f: NamedType IrType = fields.get idx;
      return Optional::make_optional (*(f.typ.get ()));
    }
  }
  Optional::none ()
}

fn find_tuple_elem_by_label(elems: &Vector IrType, label: &String) -> Optional IrType {
  let opt_idx: Optional i64 = parse_i64 (label.view ());
  if opt_idx.has_value () {
    let idx: i64 = opt_idx.get_value ();
    if idx >= 0 && idx < elems.size () {
      return Optional::make_optional (elems.get idx);
    }
  }
  Optional::none ()
}

fn find_variant_tag_by_label(tags: &Vector (NamedType IrType), label: &String) -> Optional IrType {
  let n: i64 = tags.size ();
  let i: i64 = 0;
  for i < n {
    let t: NamedType IrType = tags.get i;
    if t.id == *label {
      return Optional::make_optional (*(t.typ.get ()));
    }
    i <- i + 1;
  }
  let opt_idx: Optional i64 = parse_i64 (label.view ());
  if opt_idx.has_value () {
    let idx: i64 = opt_idx.get_value ();
    if idx >= 0 && idx < n {
      let t: NamedType IrType = tags.get idx;
      return Optional::make_optional (*(t.typ.get ()));
    }
  }
  Optional::none ()
}

fn has_field_or_elem_or_tag(obj_type: &IrType, label: &String) -> bool {
  match obj_type.data {
    struct_t fields => {
      let r: Optional IrType = find_struct_field_by_label (&fields, label);
      r.has_value ()
    },
    tuple_t elems => {
      let r: Optional IrType = find_tuple_elem_by_label (&elems, label);
      r.has_value ()
    },
    variant_t tags => {
      let r: Optional IrType = find_variant_tag_by_label (&tags, label);
      r.has_value ()
    },
    _ => false
  }
}

fn is_ptr_type(t: &IrType) -> bool {
  match t.data {
    app_t _ => {
      let bn: String = t.base_name ();
      bn.view () == "Ptr"
    },
    _ => false
  }
}

fn unwrap_ptr_inner(t: &IrType) -> Optional IrType {
  match t.data {
    app_t a => {
      let bn: String = t.base_name ();
      if bn.view () == "Ptr" {
        return Optional::make_optional [IrType] (*(a.arg.get ()));
      }
      Optional::none [IrType] ()
    },
    _ => Optional::none [IrType] ()
  }
}

fn wrap_ptr_get(cur_term: IrTerm, inner: IrType, pos: Pos) -> IrTerm {
  let a_var: IrType = IrType::new_var (String::from_view "a");
  let ptr_a: IrType = IrType::new_app (IrType::new_name (String::from_view "Ptr"), a_var);
  let tp_a: TypeParam IrType = struct {
    var = String::from_view "a",
    kind = IrKind::new_type (),
    bounds = Vector::mk [IrType] ()
  };
  let ptr_get_ty: IrType = IrType::new_forall (
    tp_a,
    IrType::new_fun (ptr_a, IrType::new_var (String::from_view "a"))
  );
  let ptr_inner: IrType = IrType::new_app (IrType::new_name (String::from_view "Ptr"), inner);
  let inst_ty: IrType = IrType::new_fun (ptr_inner, inner);
  let var_term: IrTerm = struct {
    data = variant { (IrTermData IrTerm) var_t = String::from_view "Ptr::get" },
    typ = Optional::make_optional [IrType] ptr_get_ty,
    pos = pos
  };
  let app_ty_term: IrTerm = IrTerm::new_app_type (var_term, inner, Optional::make_optional [IrType] inst_ty, pos);
  IrTerm::new_app_term (app_ty_term, cur_term, Optional::make_optional [IrType] inner, pos)
}

fn unwrap_region_ptr_inner(t: &IrType) -> (i64, IrType, IrType) {
  let unit_t: IrType = IrType::new_unit ();
  match t.data {
    app_t outer => {
      let inner_fun: &IrType = outer.fun.get ();
      let elem: IrType = *(outer.arg.get ());
      match inner_fun.data {
        app_t inner_app => {
          let ctor: &IrType = inner_app.fun.get ();
          let reg: IrType = *(inner_app.arg.get ());
          let bn: String = ctor.base_name ();
          if bn.view () == "RegionPtr" { return (1, reg, elem); }
          if bn.view () == "RegionMutPtr" { return (2, reg, elem); }
          (0, unit_t, unit_t)
        },
        _ => (0, unit_t, unit_t)
      }
    },
    _ => (0, unit_t, unit_t)
  }
}

fn wrap_region_ptr_get(cur_term: IrTerm, kind_id: i64, reg: IrType, inner: IrType, pos: Pos) -> IrTerm {
  let ctor_name: String = if kind_id == 1 { String::from_view "RegionPtr" } else { String::from_view "RegionMutPtr" };
  let fn_name: String = if kind_id == 1 { String::from_view "RegionPtr::get" } else { String::from_view "RegionMutPtr::get" };
  let r_var: IrType = IrType::new_var (String::from_view "r");
  let a_var: IrType = IrType::new_var (String::from_view "a");
  let rptr_ra: IrType = IrType::new_app (IrType::new_app (IrType::new_name ctor_name, r_var), a_var);
  let tp_r: TypeParam IrType = struct {
    var = String::from_view "r",
    kind = IrKind::new_region (),
    bounds = Vector::mk [IrType] ()
  };
  let tp_a: TypeParam IrType = struct {
    var = String::from_view "a",
    kind = IrKind::new_type (),
    bounds = Vector::mk [IrType] ()
  };
  let fn_ty: IrType = IrType::new_forall (
    tp_r,
    IrType::new_forall (tp_a, IrType::new_fun (rptr_ra, IrType::new_var (String::from_view "a")))
  );
  let rptr_reg_a: IrType = IrType::new_app (IrType::new_app (IrType::new_name ctor_name, reg), IrType::new_var (String::from_view "a"));
  let inst1_ty: IrType = IrType::new_forall (tp_a, IrType::new_fun (rptr_reg_a, IrType::new_var (String::from_view "a")));
  let rptr_reg_inner: IrType = IrType::new_app (IrType::new_app (IrType::new_name ctor_name, reg), inner);
  let inst2_ty: IrType = IrType::new_fun (rptr_reg_inner, inner);
  let var_term: IrTerm = struct {
    data = variant { (IrTermData IrTerm) var_t = fn_name },
    typ = Optional::make_optional [IrType] fn_ty,
    pos = pos
  };
  let app1: IrTerm = IrTerm::new_app_type (var_term, reg, Optional::make_optional [IrType] inst1_ty, pos);
  let app2: IrTerm = IrTerm::new_app_type (app1, inner, Optional::make_optional [IrType] inst2_ty, pos);
  IrTerm::new_app_term (app2, cur_term, Optional::make_optional [IrType] inner, pos)
}

fn strip_forall(typ: &IrType) -> IrType {
  let cur: IrType = *typ;
  let looping: bool = true;
  for looping {
    match cur.data {
      forall_t fa => {
        cur <- *(fa.body.get ());
      },
      _ => {
        looping <- false;
      }
    }
  }
  cur
}

fn adjust_receiver(recv: &IrTerm, expects_ptr: bool, is_ptr: bool) -> IrTerm {
  if expects_ptr && !is_ptr {
    return IrTerm::new_app_term (
      IrTerm::new_var (String::from_view "Ptr::mk"),
      *recv,
      Optional::none [IrType] (),
      recv.pos
    );
  }
  if !expects_ptr && is_ptr {
    return IrTerm::new_app_term (
      IrTerm::new_var (String::from_view "Ptr::get"),
      *recv,
      Optional::none [IrType] (),
      recv.pos
    );
  }
  *recv
}

fn infer_ok(t: IrTerm, c: Context) -> Result (IrTerm, Context) String {
  let pair: (IrTerm, Context) = (t, c);
  Result::ok [(IrTerm, Context), String] pair
}

fn infer_err(msg: String) -> Result (IrTerm, Context) String {
  Result::err [(IrTerm, Context), String] msg
}

fn infer_term_res(
  ctx: &Context,
  state: &UnificationState,
  expect_returns: &Vector IrType,
  term: &IrTerm,
  parent_is_app_type: bool,
  expect_type: &Optional IrType
) -> Result (IrTerm, Context) String {
  let evar: IrType = state.new_evar ();
  let solved_expect: Optional IrType = if expect_type.has_value () {
    let et: IrType = expect_type.get_value ();
    let s_et: IrType = state.solve_type (&et);
    unify (ctx, state, &evar, &s_et);
    Optional::make_optional [IrType] s_et
  } else {
    *expect_type
  };

  match infer_term_impl (ctx, state, expect_returns, &evar, term, parent_is_app_type, &solved_expect) {
    ok pair => {
      let out_term: IrTerm = pair.0;
      if out_term.typ.has_value () {
        let t0: IrType = out_term.typ.get_value ();
        let t1: IrType = state.solve_type (&t0);
        let t2: IrType = predicate_type (&(pair.1), &t1);
        out_term.typ <- Optional::make_optional [IrType] t2;
      }
      infer_ok (out_term, pair.1)
    },
    err msg => {
      msg.append "\n  inferring ";
      let ts: String = term.to_string ();
      msg.append (ts.view ());
      infer_err msg
    }
  }
}

pub fn infer_term(
  ctx: &Context,
  state: &UnificationState,
  expect_returns: &Vector IrType,
  term: &IrTerm,
  parent_is_app_type: bool,
  expect_type: &Optional IrType
) -> (Optional String, IrTerm, Context) {
  match infer_term_res (ctx, state, expect_returns, term, parent_is_app_type, expect_type) {
    ok pair => (Optional::none [String] (), pair.0, pair.1),
    err msg => (Optional::make_optional [String] msg, *term, *ctx)
  }
}

fn infer_term_impl(
  ctx: &Context,
  state: &UnificationState,
  expect_returns: &Vector IrType,
  evar: &IrType,
  term: &IrTerm,
  parent_is_app_type: bool,
  expect_type: &Optional IrType
) -> Result (IrTerm, Context) String {
  let pos: Pos = term.pos;
  let none_t: Optional IrType = Optional::none [IrType] ();

  match term.data {
    app_term c => {
      let fun_ptr: &IrTerm = c.fun.get ();
      let is_proj: bool = match fun_ptr.data {
        projection _ => true,
        _ => false
      };
      if is_proj {
        match fun_ptr.data {
          projection proj => {
            // Check for region operations: r.alloc val, r.is_oom (), r.defer fn
            let proj_term_ptr: &IrTerm = proj.term.get ();
            let reg_var_name: String = match proj_term_ptr.data {
              var_t vn => vn,
              _ => String::from_view ""
            };
            if !(reg_var_name.empty ()) && ctx.is_region_in_scope (&reg_var_name) {
              let lv: StringView = proj.label.view ();
              if lv == "alloc" {
                let elem_expect: Optional IrType = none_t;
                if expect_type.has_value () {
                  let et: IrType = expect_type.get_value ();
                  let r_exp: (i64, IrType, IrType) = unwrap_region_ptr_inner (&et);
                  if r_exp.0 != 0 {
                    elem_expect <- Optional::make_optional [IrType] r_exp.2;
                  }
                }
                let ra: (IrTerm, Context) = infer_term_res (
                  ctx, state, expect_returns, c.arg.get (), false, &elem_expect
                )?;
                let val_term: IrTerm = ra.0;
                let val_ty: IrType = if val_term.typ.has_value () { val_term.typ.get_value () } else { IrType::new_unit () };
                let reg_ty: IrType = IrType::new_name reg_var_name;
                let out_ty: IrType = IrType::new_app (
                  IrType::new_app (IrType::new_name (String::from_view "RegionMutPtr"), reg_ty),
                  val_ty
                );
                unify (ctx, state, evar, &out_ty);
                let fn_name: String = String::from_view "__region_alloc_";
                fn_name.append (reg_var_name.view ());
                let tp_a: TypeParam IrType = struct {
                  var = String::from_view "a",
                  kind = IrKind::new_type (),
                  bounds = Vector::mk [IrType] ()
                };
                let a_var: IrType = IrType::new_var (String::from_view "a");
                let rmut_a: IrType = IrType::new_app (
                  IrType::new_app (IrType::new_name (String::from_view "RegionMutPtr"), IrType::new_name reg_var_name),
                  a_var
                );
                let poly_ty: IrType = IrType::new_forall (tp_a, IrType::new_fun (IrType::new_var (String::from_view "a"), rmut_a));
                let inst_ty: IrType = IrType::new_fun (val_ty, out_ty);
                let var_t_node: IrTerm = struct {
                  data = variant { (IrTermData IrTerm) var_t = fn_name },
                  typ = Optional::make_optional [IrType] poly_ty,
                  pos = pos
                };
                let app_ty_node: IrTerm = IrTerm::new_app_type (var_t_node, val_ty, Optional::make_optional [IrType] inst_ty, pos);
                let out: IrTerm = IrTerm::new_app_term (app_ty_node, val_term, Optional::make_optional [IrType] out_ty, pos);
                return infer_ok (out, *ctx);
              }
              if lv == "is_oom" {
                let unit_t: IrType = IrType::new_unit ();
                let opt_unit: Optional IrType = Optional::make_optional [IrType] unit_t;
                let ra: (IrTerm, Context) = infer_term_res (
                  ctx, state, expect_returns, c.arg.get (), false, &opt_unit
                )?;
                let bool_t: IrType = IrType::new_name (String::from_view "bool");
                unify (ctx, state, evar, &bool_t);
                let fn_name: String = String::from_view "__region_is_oom_";
                fn_name.append (reg_var_name.view ());
                let fn_ty: IrType = IrType::new_fun (unit_t, bool_t);
                let var_t_node: IrTerm = struct {
                  data = variant { (IrTermData IrTerm) var_t = fn_name },
                  typ = Optional::make_optional [IrType] fn_ty,
                  pos = pos
                };
                let out: IrTerm = IrTerm::new_app_term (var_t_node, ra.0, Optional::make_optional [IrType] bool_t, pos);
                return infer_ok (out, *ctx);
              }
              if lv == "defer" {
                let unit_t: IrType = IrType::new_unit ();
                let cb_ty: IrType = IrType::new_fun (unit_t, unit_t);
                let opt_cb: Optional IrType = Optional::make_optional [IrType] cb_ty;
                let ra: (IrTerm, Context) = infer_term_res (
                  ctx, state, expect_returns, c.arg.get (), false, &opt_cb
                )?;
                let bool_t: IrType = IrType::new_name (String::from_view "bool");
                unify (ctx, state, evar, &bool_t);
                let fn_name: String = String::from_view "__region_defer_";
                fn_name.append (reg_var_name.view ());
                let fn_ty: IrType = IrType::new_fun (cb_ty, bool_t);
                let var_t_node: IrTerm = struct {
                  data = variant { (IrTermData IrTerm) var_t = fn_name },
                  typ = Optional::make_optional [IrType] fn_ty,
                  pos = pos
                };
                let out: IrTerm = IrTerm::new_app_term (var_t_node, ra.0, Optional::make_optional [IrType] bool_t, pos);
                return infer_ok (out, *ctx);
              }
            }
            let rp: (IrTerm, Context) = infer_term_res (
              ctx, state, expect_returns, proj.term.get (), false, &none_t
            )?;
            let recv_term: IrTerm = rp.0;
            if recv_term.typ.has_value () {
              let rtt: IrType = recv_term.typ.get_value ();
              let obj_type: IrType = reduce_and_predicate_type (ctx, &rtt);
              if !has_field_or_elem_or_tag (&obj_type, &(proj.label)) {
                let resolved_rtt: IrType = state.solve_type (&rtt);
                let lm: (bool, String, IrType) = ctx.lookup_method (&resolved_rtt, &(proj.label));
                if lm.0 {
                  let method_name: String = lm.1;
                  let method_type: IrType = lm.2;
                  let ft: IrType = strip_forall (&method_type);
                  match ft.data {
                    fun_t fun_data => {
                      let farg: &IrType = fun_data.arg.get ();
                      let is_multi_arg: bool = false;
                      let expected_receiver: IrType = *farg;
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
                      let adj: IrTerm = adjust_receiver (&recv_term, expects_ptr, is_ptr);
                      let arg_ptr: &IrTerm = c.arg.get ();
                      let new_arg: IrTerm = adj;
                      if !is_multi_arg {
                        let bad_args: bool = match arg_ptr.data {
                          tuple_t elems => elems.size () > 0,
                          _ => false
                        };
                        if bad_args {
                          let err: String = String::from_view "method ";
                          err.append (method_name.view ());
                          err.append " takes no arguments, but was called with arguments";
                          return infer_err err;
                        }
                      } else {
                        let new_elems: Vector IrTerm = Vector::mk [IrTerm] ();
                        new_elems.push_back adj;
                        match arg_ptr.data {
                          tuple_t elems => {
                            let en: i64 = elems.size ();
                            let ei: i64 = 0;
                            for ei < en {
                              new_elems.push_back (elems.get ei);
                              ei <- ei + 1;
                            }
                          },
                          _ => {
                            new_elems.push_back (*arg_ptr);
                          }
                        }
                        let tup: IrTerm = IrTerm::new_tuple new_elems;
                        tup.pos <- arg_ptr.pos;
                        new_arg <- tup;
                      }
                      let new_fun: IrTerm = IrTerm::new_var method_name;
                      new_fun.pos <- fun_ptr.pos;
                      let rewritten: IrTerm = IrTerm::new_app_term (new_fun, new_arg, none_t, pos);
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

      let rf: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, fun_ptr, false, &none_t)?;
      let fun_term: IrTerm = rf.0;

      if !(fun_term.typ.has_value ()) {
        let ra: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.arg.get (), false, &none_t)?;
        let out: IrTerm = IrTerm::new_app_term (fun_term, ra.0, term.typ, pos);
        return infer_ok (out, *ctx);
      }

      let ftyp: IrType = fun_term.typ.get_value ();
      match ftyp.data {
        fun_t f => {
          let arg_type: IrType = *(f.arg.get ());
          let ret_type: IrType = *(f.ret.get ());
          unify (ctx, state, evar, &ret_type);
          let opt_arg_t: Optional IrType = Optional::make_optional [IrType] (state.solve_type (&arg_type));
          let ra: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.arg.get (), false, &opt_arg_t)?;
          let expected_ft: IrType = IrType::new_fun (arg_type, *evar);
          unify (ctx, state, &ftyp, &expected_ft);
          let out: IrTerm = IrTerm::new_app_term (fun_term, ra.0, Optional::make_optional [IrType] ret_type, pos);
          return infer_ok (out, *ctx);
        },
        forall_t _ => {
          let fun_is_app: bool = match fun_term.data {
            app_term _ => true,
            _ => false
          };
          if !fun_is_app {
            let app_t: IrTerm = IrTerm::new_app_type (fun_term, state.new_evar (), none_t, fun_term.pos);
            let next_term: IrTerm = IrTerm::new_app_term (app_t, *(c.arg.get ()), term.typ, pos);
            return infer_term_res (ctx, state, expect_returns, &next_term, parent_is_app_type, expect_type);
          }
          let ra: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.arg.get (), false, &none_t)?;
          let out: IrTerm = IrTerm::new_app_term (fun_term, ra.0, term.typ, pos);
          return infer_ok (out, *ctx);
        },
        _ => ()
      }
      let out: IrTerm = IrTerm::new_app_term (fun_term, *(c.arg.get ()), term.typ, pos);
      infer_ok (out, *ctx)
    },
    app_type c => {
      let rf: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.fun.get (), true, &none_t)?;
      let fun_term: IrTerm = rf.0;
      if !(fun_term.typ.has_value ()) {
        let out: IrTerm = IrTerm::new_app_type (fun_term, c.arg, term.typ, pos);
        return infer_ok (out, *ctx);
      }
      let ftyp: IrType = fun_term.typ.get_value ();
      match ftyp.data {
        forall_t fa => {
          let typ: IrType = IrType::substitute_var (fa.body.get (), &(fa.param.var), &(c.arg));
          unify (ctx, state, evar, &typ);
          let out: IrTerm = IrTerm::new_app_type (fun_term, c.arg, Optional::make_optional [IrType] typ, pos);
          return infer_ok (out, *ctx);
        },
        _ => ()
      }
      let out: IrTerm = IrTerm::new_app_type (fun_term, c.arg, term.typ, pos);
      infer_ok (out, *ctx)
    },
    assign c => {
      let rr: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.ret.get (), false, &none_t)?;
      let ret_term: IrTerm = rr.0;
      let ra: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.arg.get (), false, &(ret_term.typ))?;
      let arg_term: IrTerm = ra.0;
      let unit_t: IrType = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      let out: IrTerm = IrTerm::new_assign (arg_term, ret_term, Optional::make_optional [IrType] unit_t, pos);
      infer_ok (out, *ctx)
    },
    block terms => {
      let cur_ctx: Context = ctx.enter_scope ();
      let new_terms: Vector IrTerm = Vector::mk [IrTerm] ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm = terms.get i;
        let item_expect: Optional IrType = if i + 1 == n { *expect_type } else { none_t };
        let r: (IrTerm, Context) = infer_term_res (&cur_ctx, state, expect_returns, &t, false, &item_expect)?;
        new_terms.push_back r.0;
        cur_ctx <- r.1;
        i <- i + 1;
      }
      let out_typ: Optional IrType = term.typ;
      if n > 0 {
        let last_t: IrTerm = new_terms.get (n - 1);
        if last_t.typ.has_value () {
          let lt: IrType = last_t.typ.get_value ();
          unify (&cur_ctx, state, evar, &lt);
          out_typ <- Optional::make_optional [IrType] lt;
        }
      }
      let blk: IrTerm = IrTerm::new_block (new_terms, out_typ, pos);
      infer_ok (blk, *ctx)
    },
    const_t lit => {
      if lit.is_rune () {
        let typ: IrType = IrType::new_name (String::from_view "i8");
        unify (ctx, state, evar, &typ);
        let out: IrTerm = *term;
        out.typ <- Optional::make_optional [IrType] typ;
        return infer_ok (out, *ctx);
      }
      if lit.is_str () {
        let typ: IrType = IrType::new_name (String::from_view "StringView");
        unify (ctx, state, evar, &typ);
        let out: IrTerm = *term;
        out.typ <- Optional::make_optional [IrType] typ;
        return infer_ok (out, *ctx);
      }
      if !parent_is_app_type && expect_type.has_value () {
        let et: IrType = expect_type.get_value ();
        let wrapped: IrTerm = IrTerm::new_app_type (*term, et, none_t, pos);
        return infer_term_res (ctx, state, expect_returns, &wrapped, parent_is_app_type, expect_type);
      }
      let tp: TypeParam IrType = struct {
        var = String::from_view "a",
        kind = IrKind::new_type (),
        bounds = Vector::mk [IrType] ()
      };
      let typ: IrType = IrType::new_forall (tp, IrType::new_var (String::from_view "a"));
      unify (ctx, state, evar, &typ);
      let out: IrTerm = *term;
      out.typ <- Optional::make_optional [IrType] typ;
      infer_ok (out, *ctx)
    },
    injection c => {
      let vt: IrType = reduce_and_predicate_type (ctx, &(c.variant_type));
      match vt.data {
        variant_t tags => {
          let tn: i64 = tags.size ();
          let ti: i64 = 0;
          let found_idx: i64 = 0 - 1;
          let tag_type: IrType = IrType::new_unit ();
          for ti < tn && found_idx < 0 {
            let tag: NamedType IrType = tags.get ti;
            if tag.id == c.tag {
              found_idx <- ti;
              tag_type <- *(tag.typ.get ());
            }
            ti <- ti + 1;
          }
          if found_idx < 0 {
            let err: String = String::from_view "tag ";
            err.append (c.tag.view ());
            err.append " is not a valid tag in variant type ";
            let vts: String = vt.to_string ();
            err.append (vts.view ());
            return infer_err err;
          }
          let opt_tt: Optional IrType = Optional::make_optional [IrType] tag_type;
          let rv: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.value.get (), false, &opt_tt)?;
          unify (ctx, state, evar, &(c.variant_type));
          let out: IrTerm = IrTerm::new_injection (
            c.variant_type,
            c.tag,
            rv.0,
            Optional::make_optional [i64] found_idx,
            Optional::make_optional [IrType] c.variant_type,
            pos
          );
          infer_ok (out, *ctx)
        },
        _ => {
          let err: String = String::from_view "expected variant type; got ";
          let vts: String = vt.to_string ();
          err.append (vts.view ());
          infer_err err
        }
      }
    },
    lambda c => {
      let empty_tps: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
      let args: Vector FunctionArg = Vector::mk [FunctionArg] ();
      args.push_back c.arg;
      let fn_ctx: Context = ctx.enter_function (&empty_tps, &args);

      let has_fun_expect: bool = false;
      let expect_body: IrType = state.new_evar ();
      if expect_type.has_value () {
        let et: IrType = expect_type.get_value ();
        match et.data {
          fun_t ft => {
            expect_body <- *(ft.ret.get ());
            has_fun_expect <- true;
          },
          _ => ()
        }
      }

      expect_returns.push_back expect_body;
      let opt_eb: Optional IrType = Optional::make_optional [IrType] expect_body;
      let rb: Result (IrTerm, Context) String = infer_term_res (&fn_ctx, state, expect_returns, c.body.get (), false, &opt_eb);
      expect_returns.pop_back ();
      let body_pair: (IrTerm, Context) = rb?;

      let body_term: IrTerm = body_pair.0;
      if !has_fun_expect && body_term.typ.has_value () {
        let bt: IrType = body_term.typ.get_value ();
        unify (&fn_ctx, state, &expect_body, &bt);
        ()
      }
      let typ: IrType = IrType::new_fun (c.arg.typ, expect_body);
      unify (ctx, state, evar, &typ);
      let out: IrTerm = IrTerm::new_lambda (c.arg, body_term, Optional::make_optional [IrType] typ, pos);
      infer_ok (out, *ctx)
    },
    let_t c => {
      if !(c.var_type.has_value ()) {
        let rv: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.value.get (), false, &none_t)?;
        let val_term: IrTerm = rv.0;
        if !(val_term.typ.has_value ()) {
          let err: String = String::from_view "failed to infer type for let variable ";
          err.append (c.var.view ());
          err.append "; please add a type annotation";
          return infer_err err;
        }
        let raw_vt: IrType = val_term.typ.get_value ();
        let var_type: IrType = predicate_type (ctx, &raw_vt);
        let next_ctx: Context = if c.var.view () == "_" {
          *ctx
        } else {
          ctx.add_bind_unchecked (Binding::new_term_def (c.var, var_type))
        };
        unify (&next_ctx, state, evar, &var_type);
        let out: IrTerm = IrTerm::new_let (
          c.var,
          Optional::make_optional [IrType] var_type,
          val_term,
          Optional::make_optional [IrType] var_type,
          pos
        );
        return infer_ok (out, next_ctx);
      }
      let var_type: IrType = c.var_type.get_value ();
      let next_ctx: Context = if c.var.view () == "_" {
        *ctx
      } else {
        ctx.add_bind_unchecked (Binding::new_term_def (c.var, var_type))
      };
      let opt_vt: Optional IrType = Optional::make_optional [IrType] var_type;
      let rv: (IrTerm, Context) = infer_term_res (&next_ctx, state, expect_returns, c.value.get (), false, &opt_vt)?;
      unify (&next_ctx, state, evar, &var_type);
      let out: IrTerm = IrTerm::new_let (
        c.var,
        c.var_type,
        rv.0,
        Optional::make_optional [IrType] var_type,
        pos
      );
      infer_ok (out, next_ctx)
    },
    match_t c => {
      let rt: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.term.get (), false, &none_t)?;
      let scr_term: IrTerm = rt.0;
      if !(scr_term.typ.has_value ()) {
        let out: IrTerm = IrTerm::new_match (scr_term, c.arms, term.typ, pos);
        return infer_ok (out, *ctx);
      }
      let scr_t: IrType = scr_term.typ.get_value ();
      let obj_type: IrType = reduce_and_predicate_type (ctx, &scr_t);
      match obj_type.data {
        variant_t tags => {
          let tn: i64 = tags.size ();
          let seen: Set i64 = Set::mk [i64] ();
          let remaining: i64 = tn;
          let has_wildcard: bool = false;
          let match_type: Optional IrType = Optional::none [IrType] ();
          let new_arms: Vector (MatchArm IrTerm) = Vector::mk [MatchArm IrTerm] ();

          let an: i64 = c.arms.size ();
          let ai: i64 = 0;
          for ai < an {
            let arm: MatchArm IrTerm = c.arms.get ai;
            if has_wildcard {
              return infer_err (String::from_view "unreachable match arm after wildcard \"_\"");
            }
            let arm_ctx: Context = *ctx;
            let arm_idx: Optional i64 = Optional::none [i64] ();
            if arm.tag.view () == "_" {
              has_wildcard <- true;
            } else {
              let found_idx: i64 = 0 - 1;
              let tag_type: IrType = IrType::new_unit ();
              let ti: i64 = 0;
              for ti < tn && found_idx < 0 {
                let tag: NamedType IrType = tags.get ti;
                if tag.id == arm.tag {
                  found_idx <- ti;
                  tag_type <- *(tag.typ.get ());
                }
                ti <- ti + 1;
              }
              if found_idx < 0 {
                let msg: String = String::from_view "tag ";
                msg.append (arm.tag.view ());
                msg.append " is not a valid tag of variant type ";
                let ots: String = obj_type.to_string ();
                msg.append (ots.view ());
                return infer_err msg;
              }
              if seen.contains (&found_idx) {
                let msg: String = String::from_view "duplicate match arm for tag \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return infer_err msg;
              }
              seen.insert found_idx;
              remaining <- remaining - 1;
              arm_idx <- Optional::make_optional [i64] found_idx;
              arm_ctx <- arm_ctx.add_bind_unchecked (Binding::new_term_def (arm.arg, tag_type));
            }

            let expect_arm: Optional IrType = if match_type.has_value () { match_type } else { *expect_type };
            let rb: (IrTerm, Context) = infer_term_res (&arm_ctx, state, expect_returns, arm.body.get (), false, &expect_arm)?;
            let bterm: IrTerm = rb.0;
            if !(match_type.has_value ()) && bterm.typ.has_value () {
              match_type <- bterm.typ;
            }
            new_arms.push_back (struct {
              tag = arm.tag,
              arg = arm.arg,
              body = SharedPtr::make_shared [IrTerm] bterm,
              index = arm_idx
            });
            ai <- ai + 1;
          }

          if !has_wildcard && remaining > 0 {
            let ti: i64 = 0;
            for ti < tn {
              if !(seen.contains (&ti)) {
                let tag: NamedType IrType = tags.get ti;
                let msg: String = String::from_view "non-exhaustive match: missing tag \"";
                msg.append (tag.id.view ());
                msg.append "\" of variant type ";
                let ots: String = obj_type.to_string ();
                msg.append (ots.view ());
                return infer_err msg;
              }
              ti <- ti + 1;
            }
          }

          let out_typ: Optional IrType = term.typ;
          if match_type.has_value () {
            let mt: IrType = match_type.get_value ();
            unify (ctx, state, evar, &mt);
            out_typ <- match_type;
          }
          let out: IrTerm = IrTerm::new_match (scr_term, new_arms, out_typ, pos);
          infer_ok (out, *ctx)
        },
        _ => {
          let out: IrTerm = IrTerm::new_match (scr_term, c.arms, term.typ, pos);
          infer_ok (out, *ctx)
        }
      }
    },
    projection c => {
      let rt: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, c.term.get (), false, &none_t)?;
      let obj_term: IrTerm = rt.0;
      if !(obj_term.typ.has_value ()) {
        let out: IrTerm = IrTerm::new_projection (obj_term, c.label, c.reduced_type, term.typ, pos);
        return infer_ok (out, *ctx);
      }
      let obj_raw: IrType = obj_term.typ.get_value ();
      let cur_term: IrTerm = obj_term;
      let cur_raw: IrType = state.solve_type (&obj_raw);
      let obj_type: IrType = reduce_and_predicate_type (ctx, &cur_raw);
      let deref_type: IrType = obj_type;
      for {
        let opt_inner: Optional IrType = unwrap_ptr_inner (&deref_type);
        if opt_inner.has_value () {
          let inner: IrType = opt_inner.get_value ();
          cur_term <- wrap_ptr_get (cur_term, inner, pos);
          cur_raw <- state.solve_type (&inner);
          deref_type <- reduce_and_predicate_type (ctx, &cur_raw);
        } else {
          let r_inner: (i64, IrType, IrType) = unwrap_region_ptr_inner (&deref_type);
          if r_inner.0 == 0 { break; }
          cur_term <- wrap_region_ptr_get (cur_term, r_inner.0, r_inner.1, r_inner.2, pos);
          cur_raw <- state.solve_type (&(r_inner.2));
          deref_type <- reduce_and_predicate_type (ctx, &cur_raw);
        }
      }
      let opt_red: Optional IrType = Optional::make_optional [IrType] deref_type;

      match deref_type.data {
        struct_t fields => {
          let opt_ft: Optional IrType = find_struct_field_by_label (&fields, &(c.label));
          if opt_ft.has_value () {
            let ft: IrType = opt_ft.get_value ();
            unify (ctx, state, evar, &ft);
            let out: IrTerm = IrTerm::new_projection (cur_term, c.label, opt_red, opt_ft, pos);
            return infer_ok (out, *ctx);
          }
        },
        tuple_t elems => {
          let opt_et: Optional IrType = find_tuple_elem_by_label (&elems, &(c.label));
          if opt_et.has_value () {
            let et: IrType = opt_et.get_value ();
            unify (ctx, state, evar, &et);
            let out: IrTerm = IrTerm::new_projection (cur_term, c.label, opt_red, opt_et, pos);
            return infer_ok (out, *ctx);
          }
        },
        variant_t tags => {
          let opt_tt: Optional IrType = find_variant_tag_by_label (&tags, &(c.label));
          if opt_tt.has_value () {
            let tt: IrType = opt_tt.get_value ();
            unify (ctx, state, evar, &tt);
            let out: IrTerm = IrTerm::new_projection (cur_term, c.label, opt_red, opt_tt, pos);
            return infer_ok (out, *ctx);
          }
        },
        _ => ()
      }

      let resolved_raw: IrType = state.solve_type (&obj_raw);
      let lm: (bool, String, IrType) = ctx.lookup_method (&resolved_raw, &(c.label));
      if lm.0 {
        let method_name: String = lm.1;
        let method_type: IrType = lm.2;
        let ft: IrType = strip_forall (&method_type);
        match ft.data {
          fun_t fun_data => {
            let farg: &IrType = fun_data.arg.get ();
            let is_multi: bool = match farg.data {
              tuple_t elems => elems.size () > 0,
              _ => false
            };
            if !is_multi {
              let expects_ptr: bool = is_ptr_type farg;
              let is_ptr: bool = is_ptr_type (&obj_type);
              let adj: IrTerm = adjust_receiver (&obj_term, expects_ptr, is_ptr);
              let new_fun: IrTerm = IrTerm::new_var method_name;
              new_fun.pos <- pos;
              let rewritten: IrTerm = IrTerm::new_app_term (new_fun, adj, none_t, pos);
              return infer_term_res (ctx, state, expect_returns, &rewritten, parent_is_app_type, expect_type);
            }
          },
          _ => ()
        }
      }

      let err: String = String::from_view "type ";
      let ots: String = obj_type.to_string ();
      err.append (ots.view ());
      err.append " has no field or method named \"";
      err.append (c.label.view ());
      err.append "\"";
      infer_err err
    },
    return_t expr => {
      let en: i64 = expect_returns.size ();
      if en == 0 {
        return infer_err (String::from_view "return statement must be inside a function or lambda");
      }
      let ret_type: IrType = expect_returns.get (en - 1);
      let opt_rt: Optional IrType = Optional::make_optional [IrType] ret_type;
      let re: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, expr.get (), false, &opt_rt)?;
      let expr_term: IrTerm = re.0;
      if expr_term.typ.has_value () {
        let et: IrType = expr_term.typ.get_value ();
        unify (ctx, state, &ret_type, &et)?;
      }
      let out: IrTerm = IrTerm::new_return (expr_term, Optional::make_optional [IrType] (*evar), pos);
      infer_ok (out, *ctx)
    },
    loop_t body => {
      let rb: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, body.get (), false, &none_t)?;
      let unit_t: IrType = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      let out: IrTerm = IrTerm::new_loop (rb.0, Optional::make_optional [IrType] unit_t, pos);
      infer_ok (out, *ctx)
    },
    region_t r => {
      if !(ctx.is_region_in_scope (&(r.parent))) {
        let msg: String = String::from_view "unknown parent region \"";
        msg.append (r.parent.view ());
        msg.append "\"";
        return infer_err msg;
      }
      let reg_ctx: Context = ctx.add_bind_unchecked (Binding::new_region (r.name, r.parent));
      let rb: (IrTerm, Context) = infer_term_res (&reg_ctx, state, expect_returns, r.body.get (), false, expect_type)?;
      let out_typ: Optional IrType = rb.0.typ;
      if out_typ.has_value () {
        let bt: IrType = out_typ.get_value ();
        unify (ctx, state, evar, &bt);
        ()
      }
      let out: IrTerm = IrTerm::new_region (r.name, r.parent, rb.0, out_typ, pos);
      infer_ok (out, *ctx)
    },
    break_t _ => {
      let unit_t: IrType = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      infer_ok (IrTerm::new_break (Optional::make_optional [IrType] unit_t, pos), *ctx)
    },
    try_t expr => {
      let en: i64 = expect_returns.size ();
      if en == 0 {
        return infer_err (String::from_view "'?' operator must be inside a function or lambda");
      }
      let ret_type: IrType = expect_returns.get (en - 1);
      let ret_solved: IrType = state.solve_type (&ret_type);
      let ret_base: String = ret_solved.base_name ();
      let ret_args: Vector IrType = ret_solved.app_args ();
      if ret_base != String::from_view "Result" || ret_args.size () != 2 {
        let err: String = String::from_view "'?' operator requires enclosing function to return Result, got ";
        let rs: String = ret_solved.to_string ();
        err.append (rs.view ());
        return infer_err err;
      }
      let ret_err_type: IrType = ret_args.get 1;

      let re: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, expr.get (), false, &none_t)?;
      let expr_term: IrTerm = re.0;
      if !(expr_term.typ.has_value ()) {
        return infer_err (String::from_view "'?' operator operand has no type");
      }
      let expr_typ: IrType = expr_term.typ.get_value ();
      let expr_solved: IrType = state.solve_type (&expr_typ);
      let expr_base: String = expr_solved.base_name ();
      let expr_args: Vector IrType = expr_solved.app_args ();
      if expr_base != String::from_view "Result" || expr_args.size () != 2 {
        let err: String = String::from_view "'?' operator requires a Result operand, got ";
        let es: String = expr_solved.to_string ();
        err.append (es.view ());
        return infer_err err;
      }
      let ok_type: IrType = expr_args.get 0;
      let err_type: IrType = expr_args.get 1;

      unify (ctx, state, &err_type, &ret_err_type)?;
      unify (ctx, state, evar, &ok_type)?;

      let ok_var_name: String = String::from_view "__try_v";
      let err_var_name: String = String::from_view "__try_e";
      let ok_body: IrTerm = IrTerm::mk (
        variant { (IrTermData IrTerm) var_t = ok_var_name },
        Optional::make_optional [IrType] ok_type,
        pos
      );
      let err_var: IrTerm = IrTerm::mk (
        variant { (IrTermData IrTerm) var_t = err_var_name },
        Optional::make_optional [IrType] err_type,
        pos
      );
      let err_inj: IrTerm = IrTerm::new_injection (
        ret_solved,
        String::from_view "err",
        err_var,
        Optional::make_optional [i64] 1,
        Optional::make_optional [IrType] ret_solved,
        pos
      );
      let err_ret: IrTerm = IrTerm::new_return (
        err_inj,
        Optional::make_optional [IrType] ret_solved,
        pos
      );
      let arms: Vector (MatchArm IrTerm) = Vector::mk [MatchArm IrTerm] ();
      arms.push_back (struct {
        tag = String::from_view "ok",
        arg = ok_var_name,
        body = SharedPtr::make_shared [IrTerm] ok_body,
        index = Optional::make_optional [i64] 0
      });
      arms.push_back (struct {
        tag = String::from_view "err",
        arg = err_var_name,
        body = SharedPtr::make_shared [IrTerm] err_ret,
        index = Optional::make_optional [i64] 1
      });
      let out: IrTerm = IrTerm::new_match (
        expr_term,
        arms,
        Optional::make_optional [IrType] ok_type,
        pos
      );
      infer_ok (out, *ctx)
    },
    continue_t _ => {
      let unit_t: IrType = IrType::new_unit ();
      unify (ctx, state, evar, &unit_t);
      infer_ok (IrTerm::new_continue (Optional::make_optional [IrType] unit_t, pos), *ctx)
    },
    struct_t values => {
      let struct_type: Optional IrType = none_t;
      if expect_type.has_value () {
        let et: IrType = expect_type.get_value ();
        let red: IrType = reduce_and_predicate_type (ctx, &et);
        match red.data {
          struct_t _ => {
            struct_type <- Optional::make_optional [IrType] red;
          },
          _ => ()
        }
      }
      let new_vals: Vector (LabelValue IrTerm) = Vector::mk [LabelValue IrTerm] ();
      let result_fields: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let n: i64 = values.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue IrTerm = values.get i;
        let field_expect: Optional IrType = none_t;
        if struct_type.has_value () {
          let st: IrType = struct_type.get_value ();
          match st.data {
            struct_t sfields => {
              field_expect <- find_struct_field_by_label (&sfields, &(lv.label));
            },
            _ => ()
          }
        }
        let rv: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, lv.value.get (), false, &field_expect)?;
        let vt: IrTerm = rv.0;
        new_vals.push_back (struct { label = lv.label, value = SharedPtr::make_shared [IrTerm] vt });
        let ftyp: IrType = if vt.typ.has_value () { vt.typ.get_value () } else { IrType::new_unit () };
        result_fields.push_back (struct { id = lv.label, typ = SharedPtr::make_shared [IrType] ftyp });
        i <- i + 1;
      }
      let final_t: IrType = if struct_type.has_value () {
        struct_type.get_value ()
      } else {
        IrType::new_struct result_fields
      };
      unify (ctx, state, evar, &final_t);
      let out: IrTerm = IrTerm::new_struct (new_vals, Optional::make_optional [IrType] final_t, pos);
      infer_ok (out, *ctx)
    },
    tuple_t elems => {
      let tuple_type: Optional IrType = none_t;
      let tuple_elems: Vector IrType = Vector::mk [IrType] ();
      if expect_type.has_value () {
        let et: IrType = expect_type.get_value ();
        let red: IrType = reduce_and_predicate_type (ctx, &et);
        match red.data {
          tuple_t te => {
            tuple_type <- Optional::make_optional [IrType] red;
            tuple_elems <- te;
          },
          _ => ()
        }
      }
      let new_elems: Vector IrTerm = Vector::mk [IrTerm] ();
      let result_elems: Vector IrType = Vector::mk [IrType] ();
      let n: i64 = elems.size ();
      let tn: i64 = tuple_elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm = elems.get i;
        let elem_expect: Optional IrType = if tuple_type.has_value () && i < tn {
          Optional::make_optional [IrType] (tuple_elems.get i)
        } else {
          none_t
        };
        let re: (IrTerm, Context) = infer_term_res (ctx, state, expect_returns, &e, false, &elem_expect)?;
        let et: IrTerm = re.0;
        new_elems.push_back et;
        let etyp: IrType = if et.typ.has_value () { et.typ.get_value () } else { IrType::new_unit () };
        result_elems.push_back etyp;
        i <- i + 1;
      }
      let final_t: IrType = IrType::new_tuple result_elems;
      unify (ctx, state, evar, &final_t);
      let tup: IrTerm = IrTerm::new_tuple new_elems;
      let out: IrTerm = tup;
      out.typ <- Optional::make_optional [IrType] final_t;
      out.pos <- pos;
      infer_ok (out, *ctx)
    },
    type_abs c => {
      let tps: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
      tps.push_back c.param;
      let empty_args: Vector FunctionArg = Vector::mk [FunctionArg] ();
      let abs_ctx: Context = ctx.enter_function (&tps, &empty_args);
      let rb: (IrTerm, Context) = infer_term_res (&abs_ctx, state, expect_returns, c.body.get (), false, &none_t)?;
      let bterm: IrTerm = rb.0;
      let out_typ: Optional IrType = term.typ;
      if bterm.typ.has_value () {
        let ft: IrType = IrType::new_forall (c.param, bterm.typ.get_value ());
        unify (ctx, state, evar, &ft);
        out_typ <- Optional::make_optional [IrType] ft;
      }
      let out: IrTerm = IrTerm::new_type_abs (c.param, bterm, out_typ, pos);
      infer_ok (out, *ctx)
    },
    var_t id => {
      let opt_t: Optional IrType = ctx.lookup_term (&id);
      if opt_t.has_value () {
        let vt: IrType = opt_t.get_value ();
        unify (ctx, state, evar, &vt);
        let out: IrTerm = *term;
        out.typ <- opt_t;
        return infer_ok (out, *ctx);
      }
      let err: String = String::from_view "term variable \"";
      err.append (id.view ());
      err.append "\" is undefined";
      infer_err err
    }
  }
}

pub fn infer_function(ctx: &Context, f: &IrFunction) -> (Optional String, IrFunction, Context) {
  let arg_types: Vector IrType = Vector::mk [IrType] ();
  let an: i64 = f.args.size ();
  let ai: i64 = 0;
  for ai < an {
    let a: FunctionArg = f.args.get ai;
    arg_types.push_back a.typ;
    ai <- ai + 1;
  }
  let arg_t: IrType = if an == 1 {
    arg_types.get 0
  } else {
    IrType::new_tuple arg_types
  };
  let fn_type: IrType = IrType::new_fun (arg_t, f.ret_type);
  let tn: i64 = f.type_params.size ();
  let ti: i64 = tn - 1;
  for ti >= 0 {
    let tp: TypeParam IrType = f.type_params.get ti;
    fn_type <- IrType::new_forall (tp, fn_type);
    ti <- ti - 1;
  }

  let out_ctx: Context = ctx.add_bind_unchecked (Binding::new_term_def (f.id, fn_type));
  let fn_ctx: Context = out_ctx.enter_function (&(f.type_params), &(f.args));

  let state: UnificationState = UnificationState::mk ();
  let expect_returns: Vector IrType = Vector::mk [IrType] ();
  expect_returns.push_back f.ret_type;

  let opt_ret: Optional IrType = Optional::make_optional [IrType] f.ret_type;
  match infer_term_res (&fn_ctx, &state, &expect_returns, &(f.body), false, &opt_ret) {
    ok pair => {
      let solved_body: IrTerm = solve_term (&fn_ctx, &state, &(pair.0));
      let out_fn: IrFunction = *f;
      out_fn.body <- solved_body;
      (Optional::none [String] (), out_fn, out_ctx)
    },
    err msg => (Optional::make_optional [String] msg, *f, *ctx)
  }
}
