implements bapel.compiler.ts

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

fn find_struct_field_by_label(fields: &Vector (NamedType IrType), label: &String) -> Optional IrType {
  let n: i64 = fields.size ();
  let i: i64 = 0;
  let found: Optional IrType = Optional::none [IrType] ();
  for i < n && !(found.has_value ()) {
    let f: NamedType IrType = fields.get i;
    if f.id == *label {
      found <- Optional::make_optional [IrType] (*(f.typ.get ()));
    }
    i <- i + 1;
  }
  if !(found.has_value ()) {
    let opt_idx: Optional i64 = parse_i64 (label.view ());
    if opt_idx.has_value () {
      let idx: i64 = opt_idx.get_value ();
      if idx >= 0 && idx < n {
        let f: NamedType IrType = fields.get idx;
        found <- Optional::make_optional [IrType] (*(f.typ.get ()));
      }
    }
  }
  found
}

fn find_tuple_elem_by_label(elems: &Vector IrType, label: &String) -> Optional IrType {
  let opt_idx: Optional i64 = parse_i64 (label.view ());
  if opt_idx.has_value () {
    let idx: i64 = opt_idx.get_value ();
    if idx >= 0 && idx < elems.size () {
      return Optional::make_optional [IrType] (elems.get idx);
    }
  }
  Optional::none [IrType] ()
}

fn find_variant_tag_by_label(tags: &Vector (NamedType IrType), label: &String) -> Optional IrType {
  let n: i64 = tags.size ();
  let i: i64 = 0;
  let found: Optional IrType = Optional::none [IrType] ();
  for i < n && !(found.has_value ()) {
    let t: NamedType IrType = tags.get i;
    if t.id == *label {
      found <- Optional::make_optional [IrType] (*(t.typ.get ()));
    }
    i <- i + 1;
  }
  if !(found.has_value ()) {
    let opt_idx: Optional i64 = parse_i64 (label.view ());
    if opt_idx.has_value () {
      let idx: i64 = opt_idx.get_value ();
      if idx >= 0 && idx < n {
        let t: NamedType IrType = tags.get idx;
        found <- Optional::make_optional [IrType] (*(t.typ.get ()));
      }
    }
  }
  found
}

fn has_field_or_elem_or_tag(obj_type: &IrType, label: &String) -> bool {
  match (*obj_type).data {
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
  match (*t).data {
    app_t _ => {
      let bn: String = t.base_name ();
      bn.view () == "Ptr"
    },
    _ => false
  }
}

fn strip_forall(typ: &IrType) -> IrType {
  let cur: IrType = *typ;
  let looping: bool = true;
  for looping {
    match cur.data {
      forall_t fa => {
        cur <- *(fa.body.get ());
        ()
      },
      _ => {
        looping <- false;
        ()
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
      (*recv).pos
    );
  }
  if !expects_ptr && is_ptr {
    return IrTerm::new_app_term (
      IrTerm::new_var (String::from_view "Ptr::get"),
      *recv,
      Optional::none [IrType] (),
      (*recv).pos
    );
  }
  *recv
}

pub fn infer_term(
  ctx: &Context,
  state: &UnificationState,
  expect_returns: &Vector IrType,
  term: &IrTerm,
  parent_is_app_type: bool,
  expect_type: &Optional IrType
) -> (Optional String, IrTerm, Context) {
  let evar: IrType = state.new_evar ();
  if expect_type.has_value () {
    let et: IrType = expect_type.get_value ();
    let _u: Optional String = unify (ctx, state, &evar, &et);
  }

  let res: (Optional String, IrTerm, Context) = infer_term_impl (
    ctx, state, expect_returns, &evar, term, parent_is_app_type, expect_type
  );
  if res.0.has_value () {
    let err: String = res.0.get_value ();
    err.append "\n  inferring ";
    let ts: String = term.to_string ();
    err.append (ts.view ());
    return (Optional::make_optional [String] err, res.1, res.2);
  }

  let out_term: IrTerm = res.1;
  if out_term.typ.has_value () {
    let t0: IrType = out_term.typ.get_value ();
    let t1: IrType = state.solve_type (&t0);
    let t2: IrType = predicate_type (&(res.2), &t1);
    out_term <- set out_term { typ = Optional::make_optional [IrType] t2 };
  }
  (Optional::none [String] (), out_term, res.2)
}

fn infer_term_impl(
  ctx: &Context,
  state: &UnificationState,
  expect_returns: &Vector IrType,
  evar: &IrType,
  term: &IrTerm,
  parent_is_app_type: bool,
  expect_type: &Optional IrType
) -> (Optional String, IrTerm, Context) {
  let pos: Pos = (*term).pos;
  let none_t: Optional IrType = Optional::none [IrType] ();

  match (*term).data {
    app_term c => {
      let fun_ptr: &IrTerm = c.fun.get ();
      let is_proj: bool = match (*fun_ptr).data {
        projection _ => true,
        _ => false
      };
      if is_proj {
        match (*fun_ptr).data {
          projection proj => {
            let rp: (Optional String, IrTerm, Context) = infer_term (
              ctx, state, expect_returns, proj.term.get (), false, &none_t
            );
            if rp.0.has_value () { return rp; }
            let recv_term: IrTerm = rp.1;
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
                      match (*farg).data {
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
                        let bad_args: bool = match (*arg_ptr).data {
                          tuple_t elems => elems.size () > 0,
                          _ => false
                        };
                        if bad_args {
                          let err: String = String::from_view "method ";
                          err.append (method_name.view ());
                          err.append " takes no arguments, but was called with arguments";
                          return (Optional::make_optional [String] err, *term, *ctx);
                        }
                      } else {
                        let new_elems: Vector IrTerm = Vector::mk [IrTerm] ();
                        new_elems.push_back adj;
                        match (*arg_ptr).data {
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
                        new_arg <- set tup { pos = (*arg_ptr).pos };
                      }
                      let new_fun: IrTerm = set (IrTerm::new_var method_name) { pos = (*fun_ptr).pos };
                      let rewritten: IrTerm = IrTerm::new_app_term (new_fun, new_arg, none_t, pos);
                      return infer_term (ctx, state, expect_returns, &rewritten, parent_is_app_type, expect_type);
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

      let rf: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, fun_ptr, false, &none_t);
      if rf.0.has_value () { return rf; }
      let fun_term: IrTerm = rf.1;

      if !(fun_term.typ.has_value ()) {
        let ra: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.arg.get (), false, &none_t);
        if ra.0.has_value () { return ra; }
        let out: IrTerm = IrTerm::new_app_term (fun_term, ra.1, (*term).typ, pos);
        return (Optional::none [String] (), out, *ctx);
      }

      let ftyp: IrType = fun_term.typ.get_value ();
      match ftyp.data {
        fun_t f => {
          let arg_type: IrType = *(f.arg.get ());
          let ret_type: IrType = *(f.ret.get ());
          let opt_arg_t: Optional IrType = Optional::make_optional [IrType] arg_type;
          let ra: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.arg.get (), false, &opt_arg_t);
          if ra.0.has_value () { return ra; }
          let _u1: Optional String = unify (ctx, state, evar, &ret_type);
          let expected_ft: IrType = IrType::new_fun (arg_type, *evar);
          let _u2: Optional String = unify (ctx, state, &ftyp, &expected_ft);
          let out: IrTerm = IrTerm::new_app_term (fun_term, ra.1, Optional::make_optional [IrType] ret_type, pos);
          return (Optional::none [String] (), out, *ctx);
        },
        forall_t _ => {
          let fun_is_app: bool = match fun_term.data {
            app_term _ => true,
            _ => false
          };
          if !fun_is_app {
            let app_t: IrTerm = IrTerm::new_app_type (fun_term, state.new_evar (), none_t, fun_term.pos);
            let next_term: IrTerm = IrTerm::new_app_term (app_t, *(c.arg.get ()), (*term).typ, pos);
            return infer_term (ctx, state, expect_returns, &next_term, parent_is_app_type, expect_type);
          }
          let ra: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.arg.get (), false, &none_t);
          if ra.0.has_value () { return ra; }
          let out: IrTerm = IrTerm::new_app_term (fun_term, ra.1, (*term).typ, pos);
          return (Optional::none [String] (), out, *ctx);
        },
        _ => ()
      }
      let out: IrTerm = IrTerm::new_app_term (fun_term, *(c.arg.get ()), (*term).typ, pos);
      (Optional::none [String] (), out, *ctx)
    },
    app_type c => {
      let rf: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.fun.get (), true, &none_t);
      if rf.0.has_value () { return rf; }
      let fun_term: IrTerm = rf.1;
      if !(fun_term.typ.has_value ()) {
        let out: IrTerm = IrTerm::new_app_type (fun_term, c.arg, (*term).typ, pos);
        return (Optional::none [String] (), out, *ctx);
      }
      let ftyp: IrType = fun_term.typ.get_value ();
      match ftyp.data {
        forall_t fa => {
          let typ: IrType = IrType::substitute_var (fa.body.get (), &(fa.param.var), &(c.arg));
          let _u: Optional String = unify (ctx, state, evar, &typ);
          let out: IrTerm = IrTerm::new_app_type (fun_term, c.arg, Optional::make_optional [IrType] typ, pos);
          return (Optional::none [String] (), out, *ctx);
        },
        _ => ()
      }
      let out: IrTerm = IrTerm::new_app_type (fun_term, c.arg, (*term).typ, pos);
      (Optional::none [String] (), out, *ctx)
    },
    assign c => {
      let rr: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.ret.get (), false, &none_t);
      if rr.0.has_value () { return rr; }
      let ret_term: IrTerm = rr.1;
      let ra: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.arg.get (), false, &(ret_term.typ));
      if ra.0.has_value () { return ra; }
      let arg_term: IrTerm = ra.1;
      let out_typ: Optional IrType = (*term).typ;
      if arg_term.typ.has_value () {
        let at: IrType = arg_term.typ.get_value ();
        let _u: Optional String = unify (ctx, state, evar, &at);
        out_typ <- Optional::make_optional [IrType] at;
      }
      let out: IrTerm = IrTerm::new_assign (arg_term, ret_term, out_typ, pos);
      (Optional::none [String] (), out, *ctx)
    },
    block terms => {
      let cur_ctx: Context = ctx.enter_scope ();
      let new_terms: Vector IrTerm = Vector::mk [IrTerm] ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let t: IrTerm = terms.get i;
        let item_expect: Optional IrType = if i + 1 == n { *expect_type } else { none_t };
        let r: (Optional String, IrTerm, Context) = infer_term (&cur_ctx, state, expect_returns, &t, false, &item_expect);
        if r.0.has_value () {
          err <- r.0;
        } else {
          new_terms.push_back r.1;
          cur_ctx <- r.2;
        }
        i <- i + 1;
      }
      if err.has_value () { return (err, *term, *ctx); }
      let out_typ: Optional IrType = (*term).typ;
      if n > 0 {
        let last_t: IrTerm = new_terms.get (n - 1);
        if last_t.typ.has_value () {
          let lt: IrType = last_t.typ.get_value ();
          let _u: Optional String = unify (&cur_ctx, state, evar, &lt);
          out_typ <- Optional::make_optional [IrType] lt;
        }
      }
      let blk: IrTerm = IrTerm::new_block (new_terms, out_typ, pos);
      (Optional::none [String] (), blk, *ctx)
    },
    const_t lit => {
      if lit.is_rune () {
        let typ: IrType = IrType::new_name (String::from_view "i8");
        let _u: Optional String = unify (ctx, state, evar, &typ);
        return (Optional::none [String] (), set (*term) { typ = Optional::make_optional [IrType] typ }, *ctx);
      }
      if lit.is_str () {
        let typ: IrType = IrType::new_name (String::from_view "StringView");
        let _u: Optional String = unify (ctx, state, evar, &typ);
        return (Optional::none [String] (), set (*term) { typ = Optional::make_optional [IrType] typ }, *ctx);
      }
      if !parent_is_app_type && expect_type.has_value () {
        let et: IrType = expect_type.get_value ();
        let wrapped: IrTerm = IrTerm::new_app_type (*term, et, none_t, pos);
        return infer_term (ctx, state, expect_returns, &wrapped, parent_is_app_type, expect_type);
      }
      let tp: TypeParam IrType = struct {
        var = String::from_view "a",
        kind = IrKind::new_type (),
        bounds = Vector::mk [IrType] ()
      };
      let typ: IrType = IrType::new_forall (tp, IrType::new_var (String::from_view "a"));
      let _u: Optional String = unify (ctx, state, evar, &typ);
      (Optional::none [String] (), set (*term) { typ = Optional::make_optional [IrType] typ }, *ctx)
    },
    injection c => {
      let vt: IrType = reduce_and_predicate_type (ctx, &(c.variant_type));
      match vt.data {
        variant_t tags => {
          let tn: i64 = tags.size ();
          let ti: i64 = 0;
          let found_idx: i64 = 0 - 1;
          let tag_type: IrType = IrType::new_tuple (Vector::mk [IrType] ());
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
            return (Optional::make_optional [String] err, *term, *ctx);
          }
          let opt_tt: Optional IrType = Optional::make_optional [IrType] tag_type;
          let rv: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.value.get (), false, &opt_tt);
          if rv.0.has_value () { return rv; }
          let _u: Optional String = unify (ctx, state, evar, &(c.variant_type));
          let out: IrTerm = IrTerm::new_injection (
            c.variant_type,
            c.tag,
            rv.1,
            Optional::make_optional [i64] found_idx,
            Optional::make_optional [IrType] c.variant_type,
            pos
          );
          (Optional::none [String] (), out, *ctx)
        },
        _ => {
          let err: String = String::from_view "expected variant type; got ";
          let vts: String = vt.to_string ();
          err.append (vts.view ());
          (Optional::make_optional [String] err, *term, *ctx)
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
            ()
          },
          _ => ()
        }
      }

      expect_returns.push_back expect_body;
      let opt_eb: Optional IrType = Optional::make_optional [IrType] expect_body;
      let rb: (Optional String, IrTerm, Context) = infer_term (&fn_ctx, state, expect_returns, c.body.get (), false, &opt_eb);
      expect_returns.pop_back ();
      if rb.0.has_value () { return (rb.0, *term, *ctx); }

      let body_term: IrTerm = rb.1;
      if !has_fun_expect && body_term.typ.has_value () {
        let bt: IrType = body_term.typ.get_value ();
        let _u: Optional String = unify (&fn_ctx, state, &expect_body, &bt);
      }
      let typ: IrType = IrType::new_fun (c.arg.typ, expect_body);
      let _u2: Optional String = unify (ctx, state, evar, &typ);
      let out: IrTerm = IrTerm::new_lambda (c.arg, body_term, Optional::make_optional [IrType] typ, pos);
      (Optional::none [String] (), out, *ctx)
    },
    let_t c => {
      if !(c.var_type.has_value ()) {
        let rv: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.value.get (), false, &none_t);
        if rv.0.has_value () { return rv; }
        let val_term: IrTerm = rv.1;
        if !(val_term.typ.has_value ()) {
          let err: String = String::from_view "failed to infer type for let variable ";
          err.append (c.var.view ());
          err.append "; please add a type annotation";
          return (Optional::make_optional [String] err, *term, *ctx);
        }
        let raw_vt: IrType = val_term.typ.get_value ();
        let var_type: IrType = predicate_type (ctx, &raw_vt);
        let next_ctx: Context = ctx.add_bind_unchecked (Binding::new_term_def (c.var, var_type));
        let _u: Optional String = unify (&next_ctx, state, evar, &var_type);
        let out: IrTerm = IrTerm::new_let (
          c.var,
          Optional::make_optional [IrType] var_type,
          val_term,
          Optional::make_optional [IrType] var_type,
          pos
        );
        return (Optional::none [String] (), out, next_ctx);
      }
      let var_type: IrType = c.var_type.get_value ();
      let next_ctx: Context = ctx.add_bind_unchecked (Binding::new_term_def (c.var, var_type));
      let opt_vt: Optional IrType = Optional::make_optional [IrType] var_type;
      let rv: (Optional String, IrTerm, Context) = infer_term (&next_ctx, state, expect_returns, c.value.get (), false, &opt_vt);
      if rv.0.has_value () { return (rv.0, *term, next_ctx); }
      let _u: Optional String = unify (&next_ctx, state, evar, &var_type);
      let out: IrTerm = IrTerm::new_let (
        c.var,
        c.var_type,
        rv.1,
        Optional::make_optional [IrType] var_type,
        pos
      );
      (Optional::none [String] (), out, next_ctx)
    },
    match_t c => {
      let rt: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.term.get (), false, &none_t);
      if rt.0.has_value () { return rt; }
      let scr_term: IrTerm = rt.1;
      if !(scr_term.typ.has_value ()) {
        let out: IrTerm = IrTerm::new_match (scr_term, c.arms, (*term).typ, pos);
        return (Optional::none [String] (), out, *ctx);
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
          let err: Optional String = Optional::none [String] ();
          for ai < an && !(err.has_value ()) {
            let arm: MatchArm IrTerm = c.arms.get ai;
            if has_wildcard {
              err <- Optional::make_optional [String] (String::from_view "unreachable match arm after wildcard \"_\"");
            } else {
              let arm_ctx: Context = *ctx;
              let arm_idx: Optional i64 = Optional::none [i64] ();
              if arm.tag.view () == "_" {
                has_wildcard <- true;
              } else {
                let found_idx: i64 = 0 - 1;
                let tag_type: IrType = IrType::new_tuple (Vector::mk [IrType] ());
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
                  err <- Optional::make_optional [String] msg;
                } else if seen.contains (&found_idx) {
                  let msg: String = String::from_view "duplicate match arm for tag \"";
                  msg.append (arm.tag.view ());
                  msg.append "\"";
                  err <- Optional::make_optional [String] msg;
                } else {
                  seen.insert found_idx;
                  remaining <- remaining - 1;
                  arm_idx <- Optional::make_optional [i64] found_idx;
                  arm_ctx <- arm_ctx.add_bind_unchecked (Binding::new_term_def (arm.arg, tag_type));
                }
              }

              if !(err.has_value ()) {
                let expect_arm: Optional IrType = if match_type.has_value () { match_type } else { *expect_type };
                let rb: (Optional String, IrTerm, Context) = infer_term (&arm_ctx, state, expect_returns, arm.body.get (), false, &expect_arm);
                if rb.0.has_value () {
                  err <- rb.0;
                } else {
                  let bterm: IrTerm = rb.1;
                  if !(match_type.has_value ()) && bterm.typ.has_value () {
                    match_type <- bterm.typ;
                  }
                  new_arms.push_back (struct {
                    tag = arm.tag,
                    arg = arm.arg,
                    body = SharedPtr::make_shared [IrTerm] bterm,
                    index = arm_idx
                  });
                }
              }
            }
            ai <- ai + 1;
          }
          if err.has_value () { return (err, *term, *ctx); }

          if !has_wildcard && remaining > 0 {
            let ti: i64 = 0;
            for ti < tn && !(err.has_value ()) {
              if !(seen.contains (&ti)) {
                let tag: NamedType IrType = tags.get ti;
                let msg: String = String::from_view "non-exhaustive match: missing tag \"";
                msg.append (tag.id.view ());
                msg.append "\" of variant type ";
                let ots: String = obj_type.to_string ();
                msg.append (ots.view ());
                err <- Optional::make_optional [String] msg;
              }
              ti <- ti + 1;
            }
            if err.has_value () { return (err, *term, *ctx); }
          }

          let out_typ: Optional IrType = (*term).typ;
          if match_type.has_value () {
            let mt: IrType = match_type.get_value ();
            let _u: Optional String = unify (ctx, state, evar, &mt);
            out_typ <- match_type;
          }
          let out: IrTerm = IrTerm::new_match (scr_term, new_arms, out_typ, pos);
          (Optional::none [String] (), out, *ctx)
        },
        _ => {
          let out: IrTerm = IrTerm::new_match (scr_term, c.arms, (*term).typ, pos);
          (Optional::none [String] (), out, *ctx)
        }
      }
    },
    projection c => {
      let rt: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.term.get (), false, &none_t);
      if rt.0.has_value () { return rt; }
      let obj_term: IrTerm = rt.1;
      if !(obj_term.typ.has_value ()) {
        let out: IrTerm = IrTerm::new_projection (obj_term, c.label, c.reduced_type, (*term).typ, pos);
        return (Optional::none [String] (), out, *ctx);
      }
      let obj_raw: IrType = obj_term.typ.get_value ();
      let obj_type: IrType = reduce_and_predicate_type (ctx, &obj_raw);
      let opt_red: Optional IrType = Optional::make_optional [IrType] obj_type;

      match obj_type.data {
        struct_t fields => {
          let opt_ft: Optional IrType = find_struct_field_by_label (&fields, &(c.label));
          if opt_ft.has_value () {
            let ft: IrType = opt_ft.get_value ();
            let _u: Optional String = unify (ctx, state, evar, &ft);
            let out: IrTerm = IrTerm::new_projection (obj_term, c.label, opt_red, opt_ft, pos);
            return (Optional::none [String] (), out, *ctx);
          }
        },
        tuple_t elems => {
          let opt_et: Optional IrType = find_tuple_elem_by_label (&elems, &(c.label));
          if opt_et.has_value () {
            let et: IrType = opt_et.get_value ();
            let _u: Optional String = unify (ctx, state, evar, &et);
            let out: IrTerm = IrTerm::new_projection (obj_term, c.label, opt_red, opt_et, pos);
            return (Optional::none [String] (), out, *ctx);
          }
        },
        variant_t tags => {
          let opt_tt: Optional IrType = find_variant_tag_by_label (&tags, &(c.label));
          if opt_tt.has_value () {
            let tt: IrType = opt_tt.get_value ();
            let _u: Optional String = unify (ctx, state, evar, &tt);
            let out: IrTerm = IrTerm::new_projection (obj_term, c.label, opt_red, opt_tt, pos);
            return (Optional::none [String] (), out, *ctx);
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
            let is_multi: bool = match (*farg).data {
              tuple_t elems => elems.size () > 0,
              _ => false
            };
            if !is_multi {
              let expects_ptr: bool = is_ptr_type farg;
              let is_ptr: bool = is_ptr_type (&obj_type);
              let adj: IrTerm = adjust_receiver (&obj_term, expects_ptr, is_ptr);
              let new_fun: IrTerm = set (IrTerm::new_var method_name) { pos = pos };
              let rewritten: IrTerm = IrTerm::new_app_term (new_fun, adj, none_t, pos);
              return infer_term (ctx, state, expect_returns, &rewritten, parent_is_app_type, expect_type);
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
      (Optional::make_optional [String] err, *term, *ctx)
    },
    return_t expr => {
      let en: i64 = expect_returns.size ();
      if en == 0 {
        return (Optional::make_optional [String] (String::from_view "return statement must be inside a function or lambda"), *term, *ctx);
      }
      let ret_type: IrType = expect_returns.get (en - 1);
      let u1: Optional String = unify (ctx, state, evar, &ret_type);
      if u1.has_value () { return (u1, *term, *ctx); }
      let opt_rt: Optional IrType = Optional::make_optional [IrType] ret_type;
      let re: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, expr.get (), false, &opt_rt);
      if re.0.has_value () { return re; }
      let expr_term: IrTerm = re.1;
      let out_typ: Optional IrType = (*term).typ;
      if expr_term.typ.has_value () {
        let et: IrType = expr_term.typ.get_value ();
        let u2: Optional String = unify (ctx, state, evar, &et);
        if u2.has_value () { return (u2, *term, *ctx); }
        out_typ <- expr_term.typ;
      }
      let out: IrTerm = IrTerm::new_return (expr_term, out_typ, pos);
      (Optional::none [String] (), out, *ctx)
    },
    for_t f => {
      let bool_t: IrType = IrType::new_name (String::from_view "bool");
      let opt_bool: Optional IrType = Optional::make_optional [IrType] bool_t;
      let rc: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, f.cond.get (), false, &opt_bool);
      if rc.0.has_value () { return rc; }
      let rb: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, f.body.get (), false, &none_t);
      if rb.0.has_value () { return rb; }
      let unit_t: IrType = IrType::new_tuple (Vector::mk [IrType] ());
      let _u: Optional String = unify (ctx, state, evar, &unit_t);
      let out: IrTerm = IrTerm::new_for (rc.1, rb.1, Optional::make_optional [IrType] unit_t, pos);
      (Optional::none [String] (), out, *ctx)
    },
    break_t _ => {
      let unit_t: IrType = IrType::new_tuple (Vector::mk [IrType] ());
      let _u: Optional String = unify (ctx, state, evar, &unit_t);
      (Optional::none [String] (), IrTerm::new_break (Optional::make_optional [IrType] unit_t, pos), *ctx)
    },
    try_t expr => {
      let en: i64 = expect_returns.size ();
      if en == 0 {
        return (Optional::make_optional [String] (String::from_view "'?' operator must be inside a function or lambda"), *term, *ctx);
      }
      let ret_type: IrType = expect_returns.get (en - 1);
      let ret_solved: IrType = state.solve_type (&ret_type);
      let ret_base: String = ret_solved.base_name ();
      let ret_args: Vector IrType = ret_solved.app_args ();
      if ret_base != String::from_view "Result" || ret_args.size () != 2 {
        let err: String = String::from_view "'?' operator requires enclosing function to return Result, got ";
        let rs: String = ret_solved.to_string ();
        err.append (rs.view ());
        return (Optional::make_optional [String] err, *term, *ctx);
      }
      let ret_err_type: IrType = ret_args.get 1;

      let re: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, expr.get (), false, &none_t);
      if re.0.has_value () { return re; }
      let expr_term: IrTerm = re.1;
      if !(expr_term.typ.has_value ()) {
        return (Optional::make_optional [String] (String::from_view "'?' operator operand has no type"), *term, *ctx);
      }
      let expr_typ: IrType = expr_term.typ.get_value ();
      let expr_solved: IrType = state.solve_type (&expr_typ);
      let expr_base: String = expr_solved.base_name ();
      let expr_args: Vector IrType = expr_solved.app_args ();
      if expr_base != String::from_view "Result" || expr_args.size () != 2 {
        let err: String = String::from_view "'?' operator requires a Result operand, got ";
        let es: String = expr_solved.to_string ();
        err.append (es.view ());
        return (Optional::make_optional [String] err, *term, *ctx);
      }
      let ok_type: IrType = expr_args.get 0;
      let err_type: IrType = expr_args.get 1;

      let u_err: Optional String = unify (ctx, state, &err_type, &ret_err_type);
      if u_err.has_value () { return (u_err, *term, *ctx); }
      let u_ok: Optional String = unify (ctx, state, evar, &ok_type);
      if u_ok.has_value () { return (u_ok, *term, *ctx); }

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
      (Optional::none [String] (), out, *ctx)
    },
    continue_t _ => {
      let unit_t: IrType = IrType::new_tuple (Vector::mk [IrType] ());
      let _u: Optional String = unify (ctx, state, evar, &unit_t);
      (Optional::none [String] (), IrTerm::new_continue (Optional::make_optional [IrType] unit_t, pos), *ctx)
    },
    set_t c => {
      let rt: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, c.term.get (), parent_is_app_type, expect_type);
      if rt.0.has_value () { return rt; }
      let obj_term: IrTerm = rt.1;
      let obj_type: IrType = IrType::new_tuple (Vector::mk [IrType] ());
      let opt_red: Optional IrType = c.reduced_type;
      if obj_term.typ.has_value () {
        let ot: IrType = obj_term.typ.get_value ();
        obj_type <- reduce_and_predicate_type (ctx, &ot);
        opt_red <- Optional::make_optional [IrType] obj_type;
      }
      let new_vals: Vector (LabelValue IrTerm) = Vector::mk [LabelValue IrTerm] ();
      let vn: i64 = c.values.size ();
      let vi: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for vi < vn && !(err.has_value ()) {
        let lv: LabelValue IrTerm = c.values.get vi;
        let expected_v: Optional IrType = none_t;
        match obj_type.data {
          struct_t fields => {
            let opt_ft: Optional IrType = find_struct_field_by_label (&fields, &(lv.label));
            if !(opt_ft.has_value ()) {
              let msg: String = String::from_view "field ";
              msg.append (lv.label.view ());
              msg.append " not found in struct ";
              let ots: String = obj_type.to_string ();
              msg.append (ots.view ());
              err <- Optional::make_optional [String] msg;
            } else {
              expected_v <- opt_ft;
            }
            ()
          },
          tuple_t elems => {
            let opt_et: Optional IrType = find_tuple_elem_by_label (&elems, &(lv.label));
            if !(opt_et.has_value ()) {
              let msg: String = String::from_view "tuple index ";
              msg.append (lv.label.view ());
              msg.append " out of bounds in ";
              let ots: String = obj_type.to_string ();
              msg.append (ots.view ());
              err <- Optional::make_optional [String] msg;
            } else {
              expected_v <- opt_et;
            }
            ()
          },
          _ => ()
        }
        if !(err.has_value ()) {
          let rv: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, lv.value.get (), parent_is_app_type, &expected_v);
          if rv.0.has_value () {
            err <- rv.0;
          } else {
            new_vals.push_back (struct { label = lv.label, value = SharedPtr::make_shared [IrTerm] rv.1 });
          }
        }
        vi <- vi + 1;
      }
      if err.has_value () { return (err, *term, *ctx); }
      let out_typ: Optional IrType = (*term).typ;
      if obj_term.typ.has_value () {
        let ot: IrType = obj_term.typ.get_value ();
        let _u: Optional String = unify (ctx, state, evar, &ot);
        out_typ <- obj_term.typ;
      }
      let out: IrTerm = IrTerm::new_set (obj_term, new_vals, opt_red, out_typ, pos);
      (Optional::none [String] (), out, *ctx)
    },
    struct_t values => {
      let struct_type: Optional IrType = none_t;
      if expect_type.has_value () {
        let et: IrType = expect_type.get_value ();
        let red: IrType = reduce_and_predicate_type (ctx, &et);
        match red.data {
          struct_t _ => {
            struct_type <- Optional::make_optional [IrType] red;
            ()
          },
          _ => ()
        }
      }
      let new_vals: Vector (LabelValue IrTerm) = Vector::mk [LabelValue IrTerm] ();
      let result_fields: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let n: i64 = values.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let lv: LabelValue IrTerm = values.get i;
        let field_expect: Optional IrType = none_t;
        if struct_type.has_value () {
          let st: IrType = struct_type.get_value ();
          match st.data {
            struct_t sfields => {
              field_expect <- find_struct_field_by_label (&sfields, &(lv.label));
              ()
            },
            _ => ()
          }
        }
        let rv: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, lv.value.get (), false, &field_expect);
        if rv.0.has_value () {
          err <- rv.0;
        } else {
          let vt: IrTerm = rv.1;
          new_vals.push_back (struct { label = lv.label, value = SharedPtr::make_shared [IrTerm] vt });
          let ftyp: IrType = if vt.typ.has_value () { vt.typ.get_value () } else { IrType::new_tuple (Vector::mk [IrType] ()) };
          result_fields.push_back (struct { id = lv.label, typ = SharedPtr::make_shared [IrType] ftyp });
        }
        i <- i + 1;
      }
      if err.has_value () { return (err, *term, *ctx); }
      let final_t: IrType = if struct_type.has_value () {
        struct_type.get_value ()
      } else {
        IrType::new_struct result_fields
      };
      let _u: Optional String = unify (ctx, state, evar, &final_t);
      let out: IrTerm = IrTerm::new_struct (new_vals, Optional::make_optional [IrType] final_t, pos);
      (Optional::none [String] (), out, *ctx)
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
            ()
          },
          _ => ()
        }
      }
      let new_elems: Vector IrTerm = Vector::mk [IrTerm] ();
      let result_elems: Vector IrType = Vector::mk [IrType] ();
      let n: i64 = elems.size ();
      let tn: i64 = tuple_elems.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let e: IrTerm = elems.get i;
        let elem_expect: Optional IrType = if tuple_type.has_value () && i < tn {
          Optional::make_optional [IrType] (tuple_elems.get i)
        } else {
          none_t
        };
        let re: (Optional String, IrTerm, Context) = infer_term (ctx, state, expect_returns, &e, false, &elem_expect);
        if re.0.has_value () {
          err <- re.0;
        } else {
          let et: IrTerm = re.1;
          new_elems.push_back et;
          let etyp: IrType = if et.typ.has_value () { et.typ.get_value () } else { IrType::new_tuple (Vector::mk [IrType] ()) };
          result_elems.push_back etyp;
        }
        i <- i + 1;
      }
      if err.has_value () { return (err, *term, *ctx); }
      let final_t: IrType = if tuple_type.has_value () {
        tuple_type.get_value ()
      } else {
        IrType::new_tuple result_elems
      };
      let _u: Optional String = unify (ctx, state, evar, &final_t);
      let tup: IrTerm = IrTerm::new_tuple new_elems;
      let out: IrTerm = set tup { typ = Optional::make_optional [IrType] final_t, pos = pos };
      (Optional::none [String] (), out, *ctx)
    },
    type_abs c => {
      let tps: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
      tps.push_back c.param;
      let empty_args: Vector FunctionArg = Vector::mk [FunctionArg] ();
      let abs_ctx: Context = ctx.enter_function (&tps, &empty_args);
      let rb: (Optional String, IrTerm, Context) = infer_term (&abs_ctx, state, expect_returns, c.body.get (), false, &none_t);
      if rb.0.has_value () { return (rb.0, *term, *ctx); }
      let bterm: IrTerm = rb.1;
      let out_typ: Optional IrType = (*term).typ;
      if bterm.typ.has_value () {
        let ft: IrType = IrType::new_forall (c.param, bterm.typ.get_value ());
        let _u: Optional String = unify (ctx, state, evar, &ft);
        out_typ <- Optional::make_optional [IrType] ft;
      }
      let out: IrTerm = IrTerm::new_type_abs (c.param, bterm, out_typ, pos);
      (Optional::none [String] (), out, *ctx)
    },
    var_t id => {
      let opt_t: Optional IrType = ctx.lookup_term (&id);
      if opt_t.has_value () {
        let vt: IrType = opt_t.get_value ();
        let _u: Optional String = unify (ctx, state, evar, &vt);
        return (Optional::none [String] (), set (*term) { typ = opt_t }, *ctx);
      }
      let err: String = String::from_view "term variable \"";
      err.append (id.view ());
      err.append "\" is undefined";
      (Optional::make_optional [String] err, *term, *ctx)
    }
  }
}

pub fn infer_function(ctx: &Context, f: &IrFunction) -> (Optional String, IrFunction, Context) {
  let arg_types: Vector IrType = Vector::mk [IrType] ();
  let an: i64 = (*f).args.size ();
  let ai: i64 = 0;
  for ai < an {
    let a: FunctionArg = (*f).args.get ai;
    arg_types.push_back a.typ;
    ai <- ai + 1;
  }
  let arg_t: IrType = if an == 1 {
    arg_types.get 0
  } else {
    IrType::new_tuple arg_types
  };
  let fn_type: IrType = IrType::new_fun (arg_t, (*f).ret_type);
  let tn: i64 = (*f).type_params.size ();
  let ti: i64 = tn - 1;
  for ti >= 0 {
    let tp: TypeParam IrType = (*f).type_params.get ti;
    fn_type <- IrType::new_forall (tp, fn_type);
    ti <- ti - 1;
  }

  let out_ctx: Context = ctx.add_bind_unchecked (Binding::new_term_def ((*f).id, fn_type));
  let fn_ctx: Context = out_ctx.enter_function (&((*f).type_params), &((*f).args));

  let state: UnificationState = UnificationState::mk ();
  let expect_returns: Vector IrType = Vector::mk [IrType] ();
  expect_returns.push_back (*f).ret_type;

  let opt_ret: Optional IrType = Optional::make_optional [IrType] (*f).ret_type;
  let r: (Optional String, IrTerm, Context) = infer_term (&fn_ctx, &state, &expect_returns, &((*f).body), false, &opt_ret);
  if r.0.has_value () {
    return (r.0, *f, *ctx);
  }

  let solved_body: IrTerm = solve_term (&fn_ctx, &state, &(r.1));
  let out_fn: IrFunction = set (*f) { body = solved_body };
  (Optional::none [String] (), out_fn, out_ctx)
}
