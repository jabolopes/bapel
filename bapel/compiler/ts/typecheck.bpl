implements bapel.compiler.ts

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

fn format_pos(pos: &Pos) -> String {
  if (*pos).filename.empty () {
    return String::from_view "";
  }
  let s: String = String::from_view "in \"";
  s.append ((*pos).filename.view ());
  s.append "\" in ";
  if (*pos).begin_line == (*pos).end_line {
    s.append "line ";
    let ls: String = i64_to_string (*pos).begin_line;
    s.append (ls.view ());
  } else {
    s.append "lines ";
    let sl: String = i64_to_string (*pos).begin_line;
    s.append (sl.view ());
    s.append "-";
    let el: String = i64_to_string (*pos).end_line;
    s.append (el.view ());
  }
  s
}

fn prepend_pos(pos: &Pos, err: String) -> String {
  let s: String = format_pos pos;
  s.append ":\n";
  s.append (err.view ());
  s
}

fn collect_last_terms(term: &IrTerm, out: &Vector IrTerm) -> () {
  match (*term).data {
    block terms => {
      let n: i64 = terms.size ();
      if n > 0 {
        let last: IrTerm = terms.get (n - 1);
        collect_last_terms (&last, out);
      }
    },
    _ => {
      out.push_back (*term);
    }
  }
}

fn resolve_trait_method_app(ctx: &Context, term: &IrTerm) -> (bool, String, Vector IrType) {
  let rev_args: Vector IrType = Vector::mk [IrType] ();
  let curr: IrTerm = *term;
  let looping: bool = true;
  for looping {
    match curr.data {
      app_type at => {
        rev_args.push_back at.arg;
        curr <- *(at.fun.get ());
        ()
      },
      _ => {
        looping <- false;
        ()
      }
    }
  }
  let type_args: Vector IrType = Vector::mk [IrType] ();
  let n: i64 = rev_args.size ();
  let i: i64 = n - 1;
  for i >= 0 {
    type_args.push_back (rev_args.get i);
    i <- i - 1;
  }
  match curr.data {
    var_t vid => {
      let sep: String = String::from_view "::";
      let pos: i64 = vid.find (&sep, 0);
      if pos >= 0 {
        let trait_name: String = vid.substr (0, pos);
        if ctx.contains_trait (&trait_name) {
          return (true, trait_name, type_args);
        }
      }
    },
    _ => ()
  }
  (false, String::from_view "", type_args)
}

pub fn typecheck_term(
  ctx: &Context,
  expect_returns: &Vector IrType,
  term: &IrTerm
) -> (Optional String, Context) {
  let res: (Optional String, Context) = typecheck_term_impl (ctx, expect_returns, term);
  if res.0.has_value () {
    let err: String = prepend_pos (&((*term).pos), res.0.get_value ());
    return (Optional::make_optional [String] err, res.1);
  }
  res
}

fn typecheck_term_impl(
  ctx: &Context,
  expect_returns: &Vector IrType,
  term: &IrTerm
) -> (Optional String, Context) {
  match (*term).data {
    app_term c => {
      let r1: (Optional String, Context) = typecheck_term (ctx, expect_returns, c.fun.get ());
      if r1.0.has_value () { return r1; }
      let r2: (Optional String, Context) = typecheck_term (ctx, expect_returns, c.arg.get ());
      if r2.0.has_value () { return r2; }
      let fun_ptr: &IrTerm = c.fun.get ();
      if !((*fun_ptr).typ.has_value ()) {
        return (Optional::make_optional [String] (String::from_view "expected term to have function type"), *ctx);
      }
      let ft: IrType = (*fun_ptr).typ.get_value ();
      match ft.data {
        fun_t fun_type => {
          let arg_ptr: &IrTerm = c.arg.get ();
          if (*arg_ptr).typ.has_value () {
            let at: IrType = (*arg_ptr).typ.get_value ();
            let e: Optional String = subtype (ctx, &at, fun_type.arg.get ());
            if e.has_value () { return (e, *ctx); }
          }
          if (*term).typ.has_value () {
            let tt: IrType = (*term).typ.get_value ();
            let e: Optional String = subtype (ctx, fun_type.ret.get (), &tt);
            if e.has_value () { return (e, *ctx); }
          }
          (Optional::none [String] (), *ctx)
        },
        _ => (Optional::make_optional [String] (String::from_view "expected term to have function type"), *ctx)
      }
    },
    app_type c => {
      let r1: (Optional String, Context) = typecheck_term (ctx, expect_returns, c.fun.get ());
      if r1.0.has_value () { return r1; }
      let fun_ptr: &IrTerm = c.fun.get ();
      if !((*fun_ptr).typ.has_value ()) {
        return (Optional::make_optional [String] (String::from_view "expected term to have forall type"), *ctx);
      }
      let ft: IrType = (*fun_ptr).typ.get_value ();
      match ft.data {
        forall_t forall_type => {
          let wfe: Optional String = is_wellformed_type (ctx, &(c.arg));
          if wfe.has_value () { return (wfe, *ctx); }
          let kres: (Optional IrKind, String) = infer_kind (ctx, &(c.arg));
          if !(kres.0.has_value ()) {
            return (Optional::make_optional [String] kres.1, *ctx);
          }
          let arg_kind: IrKind = kres.0.get_value ();
          if !ir_kind_equals (&(forall_type.param.kind), &arg_kind) {
            return (Optional::make_optional [String] (String::from_view "expected argument in type application to match forall type's kind"), *ctx);
          }
          let be: Optional String = satisfies_bounds (ctx, &(c.arg), &(forall_type.param.bounds));
          if be.has_value () { return (be, *ctx); }

          let tm_res: (bool, String, Vector IrType) = resolve_trait_method_app (ctx, term);
          if tm_res.0 {
            let opt_tb: Optional TraitBindData = ctx.lookup_trait (&(tm_res.1));
            if opt_tb.has_value () {
              let tb: TraitBindData = opt_tb.get_value ();
              let expected_args: i64 = tb.type_params.size () + 1;
              let targs: Vector IrType = tm_res.2;
              if targs.size () == expected_args {
                let self_type: IrType = targs.get 0;
                let trait_type: IrType = IrType::new_name tm_res.1;
                let i: i64 = 1;
                for i < expected_args {
                  trait_type <- IrType::new_app (trait_type, targs.get i);
                  i <- i + 1;
                }
                let tbe: Optional String = satisfies_bound (ctx, &self_type, &trait_type);
                if tbe.has_value () { return (tbe, *ctx); }
              }
            }
          }

          let typ: IrType = IrType::substitute_var (forall_type.body.get (), &(forall_type.param.var), &(c.arg));
          if (*term).typ.has_value () {
            let tt: IrType = (*term).typ.get_value ();
            let e: Optional String = subtype (ctx, &typ, &tt);
            if e.has_value () { return (e, *ctx); }
          }
          (Optional::none [String] (), *ctx)
        },
        _ => (Optional::make_optional [String] (String::from_view "expected term to have forall type"), *ctx)
      }
    },
    assign _ => (Optional::none [String] (), *ctx),
    block terms => {
      let cur_ctx: Context = ctx.enter_scope ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let t: IrTerm = terms.get i;
        let r: (Optional String, Context) = typecheck_term (&cur_ctx, expect_returns, &t);
        if r.0.has_value () {
          err <- r.0;
        } else {
          cur_ctx <- r.1;
        }
        i <- i + 1;
      }
      if err.has_value () { return (err, *ctx); }
      if n > 0 && (*term).typ.has_value () {
        let last_t: IrTerm = terms.get (n - 1);
        if last_t.typ.has_value () {
          let lt: IrType = last_t.typ.get_value ();
          let tt: IrType = (*term).typ.get_value ();
          let e: Optional String = subtype (&cur_ctx, &lt, &tt);
          if e.has_value () { return (e, *ctx); }
        }
      }
      (Optional::none [String] (), *ctx)
    },
    const_t lit => {
      if lit.is_rune () {
        if (*term).typ.has_value () {
          let typ: IrType = IrType::new_name (String::from_view "i8");
          let tt: IrType = (*term).typ.get_value ();
          let e: Optional String = subtype (ctx, &typ, &tt);
          if e.has_value () { return (e, *ctx); }
        }
      } else if lit.is_str () {
        if (*term).typ.has_value () {
          let typ: IrType = IrType::new_name (String::from_view "StringView");
          let tt: IrType = (*term).typ.get_value ();
          let e: Optional String = subtype (ctx, &typ, &tt);
          if e.has_value () { return (e, *ctx); }
        }
      } else {
        if (*term).typ.has_value () {
          let tt: IrType = (*term).typ.get_value ();
          let kres: (Optional IrKind, String) = infer_kind (ctx, &tt);
          if !(kres.0.has_value ()) {
            return (Optional::make_optional [String] kres.1, *ctx);
          }
          let k: IrKind = kres.0.get_value ();
          if !(k.is_type_kind ()) {
            return (Optional::make_optional [String] (String::from_view "expected type to have kind *"), *ctx);
          }
        }
      }
      (Optional::none [String] (), *ctx)
    },
    injection c => {
      let reduced: IrType = reduce_whnf (ctx, &(c.variant_type));
      let vt: IrType = unfold_mu_type (&reduced);
      match vt.data {
        variant_t tags => {
          let kres: (Optional IrKind, String) = infer_kind (ctx, &vt);
          if !(kres.0.has_value ()) {
            return (Optional::make_optional [String] kres.1, *ctx);
          }
          let k: IrKind = kres.0.get_value ();
          if !(k.is_type_kind ()) {
            return (Optional::make_optional [String] (String::from_view "expected variant type to have kind *"), *ctx);
          }
          let found: bool = false;
          let tag_type: IrType = IrType::new_name (String::from_view "");
          let n: i64 = tags.size ();
          let i: i64 = 0;
          for i < n && !found {
            let tag: NamedType IrType = tags.get i;
            if tag.id == c.tag {
              tag_type <- *(tag.typ.get ());
              found <- true;
            }
            i <- i + 1;
          }
          if !found {
            let err: String = String::from_view "tag ";
            err.append (c.tag.view ());
            err.append " not found in variant";
            return (Optional::make_optional [String] err, *ctx);
          }
          let r: (Optional String, Context) = typecheck_term (ctx, expect_returns, c.value.get ());
          if r.0.has_value () { return (r.0, *ctx); }
          let val_ptr: &IrTerm = c.value.get ();
          if (*val_ptr).typ.has_value () {
            let val_t: IrType = (*val_ptr).typ.get_value ();
            let e: Optional String = subtype (ctx, &val_t, &tag_type);
            if e.has_value () { return (e, *ctx); }
          }
          if (*term).typ.has_value () {
            let tt: IrType = (*term).typ.get_value ();
            let e: Optional String = subtype (ctx, &vt, &tt);
            if e.has_value () { return (e, *ctx); }
          }
          (Optional::none [String] (), *ctx)
        },
        _ => (Optional::make_optional [String] (String::from_view "expected variant type"), *ctx)
      }
    },
    lambda c => {
      let kres: (Optional IrKind, String) = infer_kind (ctx, &(c.arg.typ));
      if !(kres.0.has_value ()) {
        return (Optional::make_optional [String] kres.1, *ctx);
      }
      let k: IrKind = kres.0.get_value ();
      if !(k.is_type_kind ()) {
        return (Optional::make_optional [String] (String::from_view "expected lambda argument to have kind *"), *ctx);
      }
      let empty_tps: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
      let args: Vector FunctionArg = Vector::mk [FunctionArg] ();
      args.push_back c.arg;
      let fn_ctx: Context = ctx.enter_function (&empty_tps, &args);

      let body_ptr: &IrTerm = c.body.get ();
      let lambda_ret: IrType = IrType::new_tuple (Vector::mk [IrType] ());
      if (*term).typ.has_value () {
        let tt: IrType = (*term).typ.get_value ();
        match tt.data {
          fun_t ft => { lambda_ret <- *(ft.ret.get ()); () },
          _ => {
            if (*body_ptr).typ.has_value () {
              lambda_ret <- (*body_ptr).typ.get_value ();
            }
          }
        }
      } else if (*body_ptr).typ.has_value () {
        lambda_ret <- (*body_ptr).typ.get_value ();
      }

      expect_returns.push_back lambda_ret;
      let r: (Optional String, Context) = typecheck_term (&fn_ctx, expect_returns, body_ptr);
      expect_returns.pop_back ();
      if r.0.has_value () { return (r.0, *ctx); }

      let last: Vector IrTerm = Vector::mk [IrTerm] ();
      collect_last_terms (body_ptr, &last);
      let ln: i64 = last.size ();
      let li: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for li < ln && !(err.has_value ()) {
        let lt: IrTerm = last.get li;
        match lt.data {
          return_t _ => {
            err <- Optional::make_optional [String] (String::from_view "redundant 'return' statement as the last term of a function");
            ()
          },
          _ => ()
        }
        if !(err.has_value ()) && lt.typ.has_value () && (*body_ptr).typ.has_value () {
          let bt: IrType = (*body_ptr).typ.get_value ();
          let ltt: IrType = lt.typ.get_value ();
          err <- subtype (&fn_ctx, &bt, &ltt);
        }
        li <- li + 1;
      }
      if err.has_value () { return (err, *ctx); }

      if (*body_ptr).typ.has_value () && (*term).typ.has_value () {
        let ft: IrType = IrType::new_fun (c.arg.typ, (*body_ptr).typ.get_value ());
        let tt: IrType = (*term).typ.get_value ();
        let e: Optional String = subtype (&fn_ctx, &ft, &tt);
        if e.has_value () { return (e, *ctx); }
      }
      (Optional::none [String] (), *ctx)
    },
    let_t c => {
      let val_ptr: &IrTerm = c.value.get ();
      let var_type: IrType = if c.var_type.has_value () {
        c.var_type.get_value ()
      } else if (*val_ptr).typ.has_value () {
        (*val_ptr).typ.get_value ()
      } else {
        IrType::new_tuple (Vector::mk [IrType] ())
      };

      if c.var_type.has_value () {
        let vt: IrType = c.var_type.get_value ();
        let wfe: Optional String = is_wellformed_type (ctx, &vt);
        if wfe.has_value () { return (wfe, *ctx); }
        let kres: (Optional IrKind, String) = infer_kind (ctx, &vt);
        if !(kres.0.has_value ()) {
          return (Optional::make_optional [String] kres.1, *ctx);
        }
        let k: IrKind = kres.0.get_value ();
        if !(k.is_type_kind ()) {
          return (Optional::make_optional [String] (String::from_view "expected let variable to have kind *"), *ctx);
        }
      }

      if ctx.contains_term_def_in_scope (&(c.var)) {
        let err: String = String::from_view "Context is not wellformed: term \"";
        err.append (c.var.view ());
        err.append "\" is already defined";
        return (Optional::make_optional [String] err, *ctx);
      }

      let next_ctx: Context = ctx.add_bind_unchecked (Binding::new_term_def (c.var, var_type));
      let r: (Optional String, Context) = typecheck_term (&next_ctx, expect_returns, val_ptr);
      if r.0.has_value () { return (r.0, next_ctx); }

      if (*val_ptr).typ.has_value () && c.var_type.has_value () {
        let val_t: IrType = (*val_ptr).typ.get_value ();
        let vt: IrType = c.var_type.get_value ();
        let e: Optional String = subtype (&next_ctx, &val_t, &vt);
        if e.has_value () { return (e, next_ctx); }
      }
      if (*term).typ.has_value () && (*val_ptr).typ.has_value () {
        let val_t: IrType = (*val_ptr).typ.get_value ();
        let tt: IrType = (*term).typ.get_value ();
        let e: Optional String = subtype (&next_ctx, &val_t, &tt);
        if e.has_value () { return (e, next_ctx); }
      }
      (Optional::none [String] (), next_ctx)
    },
    match_t c => {
      let scr_ptr: &IrTerm = c.term.get ();
      let r1: (Optional String, Context) = typecheck_term (ctx, expect_returns, scr_ptr);
      if r1.0.has_value () { return (r1.0, *ctx); }
      if !((*scr_ptr).typ.has_value ()) {
        return (Optional::none [String] (), *ctx);
      }
      let scr_t: IrType = (*scr_ptr).typ.get_value ();
      let reduced: IrType = reduce_whnf (ctx, &scr_t);
      let vt: IrType = unfold_mu_type (&reduced);
      match vt.data {
        variant_t tags => {
          let tn: i64 = tags.size ();
          let seen: Set i64 = Set::mk [i64] ();
          let remaining: i64 = tn;
          let has_wildcard: bool = false;
          let match_type: Optional IrType = Optional::none [IrType] ();

          let an: i64 = c.arms.size ();
          let ai: i64 = 0;
          let err: Optional String = Optional::none [String] ();
          for ai < an && !(err.has_value ()) {
            let arm: MatchArm IrTerm = c.arms.get ai;
            if has_wildcard {
              err <- Optional::make_optional [String] (String::from_view "unreachable match arm after wildcard \"_\"");
            } else {
              let arm_ctx: Context = *ctx;
              if arm.tag.view () == "_" {
                if arm.index.has_value () {
                  err <- Optional::make_optional [String] (String::from_view "wildcard match arm must not have a tag index");
                } else {
                  has_wildcard <- true;
                }
              } else {
                if !(arm.index.has_value ()) {
                  let msg: String = String::from_view "invalid tag index for match arm \"";
                  msg.append (arm.tag.view ());
                  msg.append "\"";
                  err <- Optional::make_optional [String] msg;
                } else {
                  let idx: i64 = arm.index.get_value ();
                  if idx < 0 || idx >= tn {
                    let msg: String = String::from_view "invalid tag index for match arm \"";
                    msg.append (arm.tag.view ());
                    msg.append "\"";
                    err <- Optional::make_optional [String] msg;
                  } else {
                    let tag: NamedType IrType = tags.get idx;
                    if tag.id != arm.tag {
                      let msg: String = String::from_view "invalid tag index for match arm \"";
                      msg.append (arm.tag.view ());
                      msg.append "\"";
                      err <- Optional::make_optional [String] msg;
                    } else if seen.contains (&idx) {
                      let msg: String = String::from_view "duplicate match arm for tag \"";
                      msg.append (arm.tag.view ());
                      msg.append "\"";
                      err <- Optional::make_optional [String] msg;
                    } else {
                      seen.insert idx;
                      remaining <- remaining - 1;
                      arm_ctx <- arm_ctx.add_bind_unchecked (Binding::new_term_def (arm.arg, *(tag.typ.get ())));
                    }
                  }
                }
              }

              if !(err.has_value ()) {
                let ab_ptr: &IrTerm = arm.body.get ();
                let ar: (Optional String, Context) = typecheck_term (&arm_ctx, expect_returns, ab_ptr);
                let is_ret: bool = match (*ab_ptr).data {
                  return_t _ => true,
                  _ => false
                };
                if ar.0.has_value () {
                  err <- ar.0;
                } else if !is_ret && !(match_type.has_value ()) && (*ab_ptr).typ.has_value () {
                  match_type <- Optional::make_optional [IrType] ((*ab_ptr).typ.get_value ());
                } else if !is_ret && match_type.has_value () && (*ab_ptr).typ.has_value () {
                  let mt: IrType = match_type.get_value ();
                  let abt: IrType = (*ab_ptr).typ.get_value ();
                  err <- subtype (&arm_ctx, &abt, &mt);
                }
              }
            }
            ai <- ai + 1;
          }
          if err.has_value () { return (err, *ctx); }

          if !has_wildcard && remaining > 0 {
            let ti: i64 = 0;
            for ti < tn && !(err.has_value ()) {
              if !(seen.contains (&ti)) {
                let tag: NamedType IrType = tags.get ti;
                let msg: String = String::from_view "non-exhaustive match: missing tag \"";
                msg.append (tag.id.view ());
                msg.append "\" of variant type";
                err <- Optional::make_optional [String] msg;
              }
              ti <- ti + 1;
            }
            if err.has_value () { return (err, *ctx); }
          }

          if match_type.has_value () && (*term).typ.has_value () {
            let mt: IrType = match_type.get_value ();
            let tt: IrType = (*term).typ.get_value ();
            let e: Optional String = subtype (ctx, &mt, &tt);
            if e.has_value () { return (e, *ctx); }
          }
          (Optional::none [String] (), *ctx)
        },
        _ => (Optional::make_optional [String] (String::from_view "expected variant type in match"), *ctx)
      }
    },
    projection c => typecheck_term (ctx, expect_returns, c.term.get ()),
    try_t expr => typecheck_term (ctx, expect_returns, expr.get ()),
    return_t expr => {
      let en: i64 = expect_returns.size ();
      if en == 0 {
        return (Optional::make_optional [String] (String::from_view "return statement must be inside a function or lambda"), *ctx);
      }
      let expr_ptr: &IrTerm = expr.get ();
      let r: (Optional String, Context) = typecheck_term (ctx, expect_returns, expr_ptr);
      if r.0.has_value () { return (r.0, *ctx); }
      if (*expr_ptr).typ.has_value () {
        let expected: IrType = expect_returns.get (en - 1);
        let et: IrType = (*expr_ptr).typ.get_value ();
        let e: Optional String = subtype (ctx, &expected, &et);
        if e.has_value () { return (e, *ctx); }
      }
      if (*term).typ.has_value () && (*expr_ptr).typ.has_value () {
        let et: IrType = (*expr_ptr).typ.get_value ();
        let tt: IrType = (*term).typ.get_value ();
        let e: Optional String = subtype (ctx, &et, &tt);
        if e.has_value () { return (e, *ctx); }
      }
      (Optional::none [String] (), *ctx)
    },
    for_t f => {
      let cond_ptr: &IrTerm = f.cond.get ();
      let rc: (Optional String, Context) = typecheck_term (ctx, expect_returns, cond_ptr);
      if rc.0.has_value () { return (rc.0, *ctx); }
      if (*cond_ptr).typ.has_value () {
        let bool_t: IrType = IrType::new_name (String::from_view "bool");
        let ct: IrType = (*cond_ptr).typ.get_value ();
        let e: Optional String = subtype (ctx, &bool_t, &ct);
        if e.has_value () { return (e, *ctx); }
      }
      let rb: (Optional String, Context) = typecheck_term (ctx, expect_returns, f.body.get ());
      if rb.0.has_value () { return (rb.0, *ctx); }
      (Optional::none [String] (), *ctx)
    },
    break_t _ => (Optional::none [String] (), *ctx),
    continue_t _ => (Optional::none [String] (), *ctx),
    set_t c => {
      let r1: (Optional String, Context) = typecheck_term (ctx, expect_returns, c.term.get ());
      if r1.0.has_value () { return (r1.0, *ctx); }
      let n: i64 = c.values.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let lv: LabelValue IrTerm = c.values.get i;
        let r: (Optional String, Context) = typecheck_term (ctx, expect_returns, lv.value.get ());
        if r.0.has_value () { err <- r.0; }
        i <- i + 1;
      }
      (err, *ctx)
    },
    struct_t values => {
      let n: i64 = values.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let lv: LabelValue IrTerm = values.get i;
        let r: (Optional String, Context) = typecheck_term (ctx, expect_returns, lv.value.get ());
        if r.0.has_value () { err <- r.0; }
        i <- i + 1;
      }
      (err, *ctx)
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let e: IrTerm = elems.get i;
        let r: (Optional String, Context) = typecheck_term (ctx, expect_returns, &e);
        if r.0.has_value () { err <- r.0; }
        i <- i + 1;
      }
      (err, *ctx)
    },
    type_abs c => {
      let tps: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
      tps.push_back c.param;
      let empty_args: Vector FunctionArg = Vector::mk [FunctionArg] ();
      let abs_ctx: Context = ctx.enter_function (&tps, &empty_args);
      let body_ptr: &IrTerm = c.body.get ();
      let r: (Optional String, Context) = typecheck_term (&abs_ctx, expect_returns, body_ptr);
      if r.0.has_value () { return (r.0, *ctx); }
      if (*body_ptr).typ.has_value () && (*term).typ.has_value () {
        let ft: IrType = IrType::new_forall (c.param, (*body_ptr).typ.get_value ());
        let tt: IrType = (*term).typ.get_value ();
        let e: Optional String = subtype (&abs_ctx, &ft, &tt);
        if e.has_value () { return (e, *ctx); }
      }
      (Optional::none [String] (), *ctx)
    },
    var_t id => {
      let opt_t: Optional IrType = ctx.lookup_term (&id);
      if opt_t.has_value () {
        if (*term).typ.has_value () {
          let vt: IrType = opt_t.get_value ();
          let tt: IrType = (*term).typ.get_value ();
          let e: Optional String = subtype (ctx, &vt, &tt);
          if e.has_value () { return (e, *ctx); }
        }
        return (Optional::none [String] (), *ctx);
      }
      let err: String = String::from_view "variable \"";
      err.append (id.view ());
      err.append "\" is undefined";
      (Optional::make_optional [String] err, *ctx)
    }
  }
}

pub fn typecheck_function(ctx: &Context, f: &IrFunction) -> (Optional String, Context) {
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

  let expect_returns: Vector IrType = Vector::mk [IrType] ();
  expect_returns.push_back (*f).ret_type;

  let r: (Optional String, Context) = typecheck_term (&fn_ctx, &expect_returns, &((*f).body));
  if r.0.has_value () { return (r.0, *ctx); }

  let last: Vector IrTerm = Vector::mk [IrTerm] ();
  collect_last_terms (&((*f).body), &last);
  let ln: i64 = last.size ();
  let li: i64 = 0;
  let err: Optional String = Optional::none [String] ();
  for li < ln && !(err.has_value ()) {
    let lt: IrTerm = last.get li;
    match lt.data {
      return_t _ => {
        let msg: String = prepend_pos (&(lt.pos), String::from_view " redundant 'return' statement as the last term of a function");
        err <- Optional::make_optional [String] msg;
        ()
      },
      _ => ()
    }
    if !(err.has_value ()) && lt.typ.has_value () {
      let ltt: IrType = lt.typ.get_value ();
      let e: Optional String = subtype (&fn_ctx, &((*f).ret_type), &ltt);
      if e.has_value () {
        let msg: String = prepend_pos (&(lt.pos), e.get_value ());
        err <- Optional::make_optional [String] msg;
      }
    }
    li <- li + 1;
  }
  if err.has_value () { return (err, *ctx); }

  match (*f).body.data {
    block _ => {
      if ln == 0 {
        let err: String = prepend_pos (&((*f).body.pos), String::from_view "expected non-empty function block");
        return (Optional::make_optional [String] err, *ctx);
      }
    },
    _ => ()
  }

  (Optional::none [String] (), out_ctx)
}
