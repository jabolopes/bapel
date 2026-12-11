implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn format_pos ['r: Region](reg: RegionHandle 'r, pos: &Pos) -> String 'r {
  if pos.filename.empty () {
    return String::from_view (reg, "");
  }
  let s = StringBuilder::mk reg;
  s.append "in \"";
  s.append (pos.filename.view ());
  s.append "\" in ";
  if pos.begin_line == pos.end_line {
    s.append "line ";
    let ls = i64_to_string pos.begin_line;
    s.append (ls.view ());
    ()
  } else {
    s.append "lines ";
    let sl = i64_to_string pos.begin_line;
    s.append (sl.view ());
    s.append "-";
    let el = i64_to_string pos.end_line;
    s.append (el.view ());
    ()
  }
  s.freeze ()
}

fn prepend_pos ['r: Region](reg: RegionHandle 'r, pos: &Pos, err: StringView) -> String 'r {
  let s = StringBuilder::mk reg;
  let fp = format_pos (reg, pos);
  s.append (fp.view ());
  s.append ":\n";
  s.append err;
  s.freeze ()
}

fn collect_last_terms ['m: Region, 'r: Region](term: &IrTerm 'm, out: &Vec 'r (IrTerm 'm)) -> () {
  match term.data {
    block terms => {
      let n = terms.size ();
      if n > 0 {
        let last = terms.get (n - 1);
        collect_last_terms (&last, out);
      }
    },
    _ => {
      out.push (*term); ()
    }
  }
}

scope ['m: Region, 'r: Region] {
fn resolve_trait_method_app(ctx: &Context 'm 'r, term: &IrTerm 'm) -> (bool, String 'm, Vec 'r (IrType 'm)) {
  let rev_args = Vec::mk ['r, IrType 'm] ctx.reg;
  let curr = *term;
  let looping = true;
  for looping {
    match curr.data {
      app_type at => {
        rev_args.push at.arg;
        curr <- *(at.fun.as_raw ());
      },
      _ => {
        looping <- false;
      }
    }
  }
  let type_args = Vec::mk ['r, IrType 'm] ctx.reg;
  let n = rev_args.size ();
  let i = n - 1;
  for i >= 0 {
    type_args.push (rev_args.get i);
    i <- i - 1;
  }
  match curr.data {
    var_t vid => {
      let pos = vid.find ("::", 0);
      if pos >= 0 {
        let trait_name = vid.substr (0, pos);
        if ctx.contains_trait (&trait_name) {
          return (true, trait_name, type_args);
        }
      }
    },
    _ => ()
  }
  (false, String::from_view (ctx.mod_reg, ""), type_args)
}

fn typecheck_term_res(
  ctx: &Context 'm 'r,
  expect_returns: &Vec 'r (IrType 'm),
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  match typecheck_term_impl (ctx, expect_returns, term) {
    ok out_ctx => Result::ok [Context 'm 'r, String 'r] out_ctx,
    err msg => Result::err [Context 'm 'r, String 'r] (prepend_pos (ctx.reg, &(term.pos), msg.view ()))
  }
}

fn typecheck_term_impl(
  ctx: &Context 'm 'r,
  expect_returns: &Vec 'r (IrType 'm),
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  match term.data {
    app_term c => {
      typecheck_term_res (ctx, expect_returns, c.fun.as_raw ())?;
      typecheck_term_res (ctx, expect_returns, c.arg.as_raw ())?;
      let fun_ptr = c.fun.as_raw ();
      if !(fun_ptr.typ.has_value ()) {
        return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected term to have function type"));
      }
      let ft = fun_ptr.typ.get_value ();
      match ft.data {
        fun_t fun_type => {
          let arg_ptr = c.arg.as_raw ();
          if arg_ptr.typ.has_value () {
            let at = arg_ptr.typ.get_value ();
            subtype_res (ctx, &at, fun_type.arg.as_raw ())?;
          }
          if term.typ.has_value () {
            let tt = term.typ.get_value ();
            subtype_res (ctx, fun_type.ret.as_raw (), &tt)?;
          }
          Result::ok [Context 'm 'r, String 'r] (*ctx)
        },
        _ => Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected term to have function type"))
      }
    },
    app_type c => {
      typecheck_term_res (ctx, expect_returns, c.fun.as_raw ())?;
      let fun_ptr = c.fun.as_raw ();
      if !(fun_ptr.typ.has_value ()) {
        return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected term to have forall type"));
      }
      let ft = fun_ptr.typ.get_value ();
      match ft.data {
        forall_t forall_type => {
          is_wellformed_type_res (ctx, &(c.arg))?;
          let kres = infer_kind (ctx, &(c.arg));
          if !(kres.0.has_value ()) {
            return Result::err [Context 'm 'r, String 'r] kres.1;
          }
          let arg_kind = kres.0.get_value ();
          if !ir_kind_equals (&(forall_type.param.kind), &arg_kind) {
            return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected argument in type application to match forall type's kind"));
          }
          let be = satisfies_bounds (ctx, &(c.arg), &(forall_type.param.bounds));
          if be.has_value () { return Result::err [Context 'm 'r, String 'r] (be.get_value ()); }

          let tm_res = resolve_trait_method_app (ctx, term);
          if tm_res.0 {
            let opt_tb = ctx.lookup_trait (&(tm_res.1));
            if opt_tb.has_value () {
              let tb = opt_tb.get_value ();
              let expected_args = tb.type_params.size () + 1;
              let targs = tm_res.2;
              if targs.size () == expected_args {
                let self_type = targs.get 0;
                let trait_type = IrType::new_name tm_res.1;
                let i = 1;
                for i < expected_args {
                  trait_type <- IrType::new_app (ctx.mod_reg, trait_type, targs.get i);
                  i <- i + 1;
                }
                let tbe = satisfies_bound (ctx, &self_type, &trait_type);
                if tbe.has_value () { return Result::err [Context 'm 'r, String 'r] (tbe.get_value ()); }
              }
            }
          }

          let typ = IrType::substitute_var (forall_type.body.as_raw (), ctx.mod_reg, forall_type.param.var.view (), &(c.arg));
          if term.typ.has_value () {
            let tt = term.typ.get_value ();
            subtype_res (ctx, &typ, &tt)?;
          }
          Result::ok [Context 'm 'r, String 'r] (*ctx)
        },
        _ => Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected term to have forall type"))
      }
    },
    assign a => {
      let ret_ptr = a.ret.as_raw ();
      let arg_ptr = a.arg.as_raw ();
      typecheck_term_res (ctx, expect_returns, ret_ptr)?;
      typecheck_term_res (ctx, expect_returns, arg_ptr)?;
      if ret_ptr.typ.has_value () && arg_ptr.typ.has_value () {
        let rt = ret_ptr.typ.get_value ();
        let at = arg_ptr.typ.get_value ();
        subtype_res (ctx, &rt, &at)?;
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    block terms => {
      let cur_ctx = ctx.enter_scope ();
      let n = terms.size ();
      let i = 0;
      for i < n {
        let t = terms.get i;
        cur_ctx <- typecheck_term_res (&cur_ctx, expect_returns, &t)?;
        i <- i + 1;
      }
      if n > 0 && term.typ.has_value () {
        let last_t = terms.get (n - 1);
        if last_t.typ.has_value () {
          let lt = last_t.typ.get_value ();
          let tt = term.typ.get_value ();
          subtype_res (&cur_ctx, &lt, &tt)?;
        }
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    const_t lit => {
      if lit.is_rune () {
        if term.typ.has_value () {
          let typ = IrType::new_name (String::from_view (ctx.mod_reg, "i8"));
          let tt = term.typ.get_value ();
          subtype_res (ctx, &typ, &tt)?;
        }
      } else if lit.is_str () {
        if term.typ.has_value () {
          let typ = IrType::new_name (String::from_view (ctx.mod_reg, "StringView"));
          let tt = term.typ.get_value ();
          subtype_res (ctx, &typ, &tt)?;
        }
      } else {
        if term.typ.has_value () {
          let tt = term.typ.get_value ();
          let kres = infer_kind (ctx, &tt);
          if !(kres.0.has_value ()) {
            return Result::err [Context 'm 'r, String 'r] kres.1;
          }
          let k = kres.0.get_value ();
          if !(k.is_type_kind ()) {
            return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected type to have kind *"));
          }
        }
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    injection c => {
      let reduced = reduce_whnf (ctx, &(c.variant_type));
      let vt = unfold_mu_type (ctx.mod_reg, &reduced);
      match vt.data {
        variant_t tags => {
          let kres = infer_kind (ctx, &vt);
          if !(kres.0.has_value ()) {
            return Result::err [Context 'm 'r, String 'r] kres.1;
          }
          let k = kres.0.get_value ();
          if !(k.is_type_kind ()) {
            return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected variant type to have kind *"));
          }
          let found = false;
          let tag_type = IrType::new_name (String::from_view (ctx.mod_reg, ""));
          let n = tags.size ();
          let i = 0;
          for i < n && !found {
            let tag = tags.get i;
            if tag.id.view () == c.tag.view () {
              tag_type <- *(tag.typ.as_raw ());
              found <- true;
            }
            i <- i + 1;
          }
          if !found {
            let err = StringBuilder::mk ctx.reg;
            err.append "tag ";
            err.append (c.tag.view ());
            err.append " not found in variant";
            return Result::err [Context 'm 'r, String 'r] (err.freeze ());
          }
          typecheck_term_res (ctx, expect_returns, c.value.as_raw ())?;
          let val_ptr = c.value.as_raw ();
          if val_ptr.typ.has_value () {
            let val_t = val_ptr.typ.get_value ();
            subtype_res (ctx, &val_t, &tag_type)?;
          }
          if term.typ.has_value () {
            let tt = term.typ.get_value ();
            subtype_res (ctx, &vt, &tt)?;
          }
          Result::ok [Context 'm 'r, String 'r] (*ctx)
        },
        _ => Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected variant type"))
      }
    },
    lambda c => {
      let kres = infer_kind (ctx, &(c.arg.typ));
      if !(kres.0.has_value ()) {
        return Result::err [Context 'm 'r, String 'r] kres.1;
      }
      let k = kres.0.get_value ();
      if !(k.is_type_kind ()) {
        return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected lambda argument to have kind *"));
      }
      let empty_tps = Vec::empty ['m, TypeParam 'm (IrType 'm)] ();
      let args = Vec::mk ['m, FunctionArg 'm] ctx.mod_reg;
      args.push c.arg;
      let fn_ctx = ctx.enter_function (&empty_tps, &args);

      let body_ptr = c.body.as_raw ();
      let lambda_ret = IrType::new_unit ();
      if term.typ.has_value () {
        let tt = term.typ.get_value ();
        match tt.data {
          fun_t ft => { lambda_ret <- *(ft.ret.as_raw ()); () },
          _ => {
            if body_ptr.typ.has_value () {
              lambda_ret <- body_ptr.typ.get_value ();
            }
          }
        }
      } else if body_ptr.typ.has_value () {
        lambda_ret <- body_ptr.typ.get_value ();
      }

      expect_returns.push lambda_ret;
      let r = typecheck_term_res (&fn_ctx, expect_returns, body_ptr);
      expect_returns.pop_back ();
      r?;

      let last = Vec::mk ['r, IrTerm 'm] ctx.reg;
      collect_last_terms (body_ptr, &last);
      let ln = last.size ();
      let li = 0;
      for li < ln {
        let lt = last.get li;
        match lt.data {
          return_t _ => {
            return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "redundant 'return' statement as the last term of a function"));
          },
          _ => ()
        }
        if lt.typ.has_value () && body_ptr.typ.has_value () {
          let bt = body_ptr.typ.get_value ();
          let ltt = lt.typ.get_value ();
          subtype_res (&fn_ctx, &bt, &ltt)?;
        }
        li <- li + 1;
      }

      if body_ptr.typ.has_value () && term.typ.has_value () {
        let ft = IrType::new_fun (ctx.mod_reg, c.arg.typ, body_ptr.typ.get_value ());
        let tt = term.typ.get_value ();
        subtype_res (&fn_ctx, &ft, &tt)?;
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    let_t c => {
      let val_ptr = c.value.as_raw ();
      let var_type = if c.var_type.has_value () {
        c.var_type.get_value ()
      } else if val_ptr.typ.has_value () {
        val_ptr.typ.get_value ()
      } else {
        IrType::new_unit ()
      };

      if c.var_type.has_value () {
        let vt = c.var_type.get_value ();
        is_wellformed_type_res (ctx, &vt)?;
        let kres = infer_kind (ctx, &vt);
        if !(kres.0.has_value ()) {
          return Result::err [Context 'm 'r, String 'r] kres.1;
        }
        let k = kres.0.get_value ();
        if !(k.is_type_kind ()) {
          return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected let variable to have kind *"));
        }
      }

      let is_wildcard = c.var.view () == "_";
      if !is_wildcard && ctx.contains_term_def_in_scope (&(c.var)) {
        let err = StringBuilder::mk ctx.reg;
        err.append "Context is not wellformed: term \"";
        err.append (c.var.view ());
        err.append "\" is already defined";
        return Result::err [Context 'm 'r, String 'r] (err.freeze ());
      }

      let next_ctx = if is_wildcard {
        *ctx
      } else {
        ctx.add_bind_unchecked (Binding::new_term_def (c.var, var_type))
      };
      typecheck_term_res (&next_ctx, expect_returns, val_ptr)?;

      if val_ptr.typ.has_value () && c.var_type.has_value () {
        let val_t = val_ptr.typ.get_value ();
        let vt = c.var_type.get_value ();
        subtype_res (&next_ctx, &val_t, &vt)?;
      }
      if term.typ.has_value () && val_ptr.typ.has_value () {
        let val_t = val_ptr.typ.get_value ();
        let tt = term.typ.get_value ();
        subtype_res (&next_ctx, &val_t, &tt)?;
      }
      Result::ok [Context 'm 'r, String 'r] next_ctx
    },
    match_t c => {
      let scr_ptr = c.term.as_raw ();
      typecheck_term_res (ctx, expect_returns, scr_ptr)?;
      if !(scr_ptr.typ.has_value ()) {
        return Result::ok [Context 'm 'r, String 'r] (*ctx);
      }
      let scr_t = scr_ptr.typ.get_value ();
      let reduced = reduce_whnf (ctx, &scr_t);
      let vt = unfold_mu_type (ctx.mod_reg, &reduced);
      match vt.data {
        variant_t tags => {
          let tn = tags.size ();
          let seen = Set::mk ['r, i64] ctx.reg;
          let remaining = tn;
          let has_wildcard = false;
          let match_type = Optional::none [IrType 'm] ();

          let an = c.arms.size ();
          let ai = 0;
          for ai < an {
            let arm = c.arms.get ai;
            if has_wildcard {
              return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "unreachable match arm after wildcard \"_\""));
            }
            let arm_ctx = *ctx;
            if arm.tag.view () == "_" {
              if arm.index.has_value () {
                return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "wildcard match arm must not have a tag index"));
              }
              has_wildcard <- true;
            } else {
              if !(arm.index.has_value ()) {
                let msg = StringBuilder::mk ctx.reg;
                msg.append "invalid tag index for match arm \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return Result::err [Context 'm 'r, String 'r] (msg.freeze ());
              }
              let idx = arm.index.get_value ();
              if idx < 0 || idx >= tn {
                let msg = StringBuilder::mk ctx.reg;
                msg.append "invalid tag index for match arm \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return Result::err [Context 'm 'r, String 'r] (msg.freeze ());
              }
              let tag = tags.get idx;
              if tag.id.view () != arm.tag.view () {
                let msg = StringBuilder::mk ctx.reg;
                msg.append "invalid tag index for match arm \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return Result::err [Context 'm 'r, String 'r] (msg.freeze ());
              }
              if seen.contains (&idx) {
                let msg = StringBuilder::mk ctx.reg;
                msg.append "duplicate match arm for tag \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return Result::err [Context 'm 'r, String 'r] (msg.freeze ());
              }
              seen.insert idx;
              remaining <- remaining - 1;
              arm_ctx <- arm_ctx.add_bind_unchecked (Binding::new_term_def (arm.arg, *(tag.typ.as_raw ())));
            }

            let ab_ptr = arm.body.as_raw ();
            typecheck_term_res (&arm_ctx, expect_returns, ab_ptr)?;
            let is_ret = match ab_ptr.data {
              return_t _ => true,
              _ => false
            };
            if !is_ret && !(match_type.has_value ()) && ab_ptr.typ.has_value () {
              match_type <- Optional::make_optional [IrType 'm] (ab_ptr.typ.get_value ());
            } else if !is_ret && match_type.has_value () && ab_ptr.typ.has_value () {
              let mt = match_type.get_value ();
              let abt = ab_ptr.typ.get_value ();
              subtype_res (&arm_ctx, &abt, &mt)?;
            }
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
                msg.append "\" of variant type";
                return Result::err [Context 'm 'r, String 'r] (msg.freeze ());
              }
              ti <- ti + 1;
            }
          }

          if match_type.has_value () && term.typ.has_value () {
            let mt = match_type.get_value ();
            let tt = term.typ.get_value ();
            subtype_res (ctx, &mt, &tt)?;
          }
          Result::ok [Context 'm 'r, String 'r] (*ctx)
        },
        _ => Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "expected variant type in match"))
      }
    },
    projection c => typecheck_term_res (ctx, expect_returns, c.term.as_raw ()),
    try_t expr => typecheck_term_res (ctx, expect_returns, expr.as_raw ()),
    return_t expr => {
      let en = expect_returns.size ();
      if en == 0 {
        return Result::err [Context 'm 'r, String 'r] (String::from_view (ctx.reg, "return statement must be inside a function or lambda"));
      }
      let expr_ptr = expr.as_raw ();
      typecheck_term_res (ctx, expect_returns, expr_ptr)?;
      if expr_ptr.typ.has_value () {
        let expected = expect_returns.get (en - 1);
        let et = expr_ptr.typ.get_value ();
        subtype_res (ctx, &expected, &et)?;
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    loop_t body => {
      typecheck_term_res (ctx, expect_returns, body.as_raw ())?;
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    region_t r => {
      if !(ctx.is_region_in_scope (&(r.parent))) {
        let msg = StringBuilder::mk ctx.reg;
        msg.append "unknown parent region \"";
        msg.append (r.parent.view ());
        msg.append "\"";
        return Result::err [Context 'm 'r, String 'r] (msg.freeze ());
      }
      let reg_ctx = ctx.add_bind_unchecked (Binding::new_region (r.name, r.parent));
      let handle_ty = IrType::new_app (ctx.mod_reg, 
        IrType::new_name (String::from_view (ctx.mod_reg, "RegionHandle")),
        IrType::new_name r.name
      );
      reg_ctx <- reg_ctx.add_bind_unchecked (Binding::new_term_def (r.name, handle_ty));
      let body_ptr = r.body.as_raw ();
      typecheck_term_res (&reg_ctx, expect_returns, body_ptr)?;
      // Escape check: body's result type must be well-formed in the OUTER ctx (cannot mention r.name).
      if body_ptr.typ.has_value () {
        let bt = body_ptr.typ.get_value ();
        is_wellformed_type_res (ctx, &bt)?;
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    break_t _ => Result::ok [Context 'm 'r, String 'r] (*ctx),
    continue_t _ => Result::ok [Context 'm 'r, String 'r] (*ctx),
    struct_t values => {
      let n = values.size ();
      let i = 0;
      for i < n {
        let lv = values.get i;
        typecheck_term_res (ctx, expect_returns, lv.value.as_raw ())?;
        i <- i + 1;
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    tuple_t elems => {
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        typecheck_term_res (ctx, expect_returns, &e)?;
        i <- i + 1;
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    type_abs c => {
      let tps = Vec::mk ['m, TypeParam 'm (IrType 'm)] ctx.mod_reg;
      tps.push c.param;
      let empty_args = Vec::empty ['m, FunctionArg 'm] ();
      let abs_ctx = ctx.enter_function (&tps, &empty_args);
      let body_ptr = c.body.as_raw ();
      typecheck_term_res (&abs_ctx, expect_returns, body_ptr)?;
      if body_ptr.typ.has_value () && term.typ.has_value () {
        let ft = IrType::new_forall (ctx.mod_reg, c.param, body_ptr.typ.get_value ());
        let tt = term.typ.get_value ();
        subtype_res (&abs_ctx, &ft, &tt)?;
      }
      Result::ok [Context 'm 'r, String 'r] (*ctx)
    },
    var_t id => {
      let opt_t = ctx.lookup_term (&id);
      if opt_t.has_value () {
        if term.typ.has_value () {
          let vt = opt_t.get_value ();
          let tt = term.typ.get_value ();
          subtype_res (ctx, &vt, &tt)?;
        }
        return Result::ok [Context 'm 'r, String 'r] (*ctx);
      }
      let err = StringBuilder::mk ctx.reg;
      err.append "variable \"";
      err.append (id.view ());
      err.append "\" is undefined";
      Result::err [Context 'm 'r, String 'r] (err.freeze ())
    }
  }
}

fn typecheck_function_res(ctx: &Context 'm 'r, f: &IrFunction 'm) -> Result (Context 'm 'r) (String 'r) {
  let arg_types = Vec::mk ['m, IrType 'm] ctx.mod_reg;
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

  let expect_returns = Vec::mk ['r, IrType 'm] ctx.reg;
  expect_returns.push f.ret_type;

  typecheck_term_res (&fn_ctx, &expect_returns, &(f.body))?;

  let last = Vec::mk ['r, IrTerm 'm] ctx.reg;
  collect_last_terms (&(f.body), &last);
  let ln = last.size ();
  let li = 0;
  for li < ln {
    let lt = last.get li;
    match lt.data {
      return_t _ => {
        let msg = prepend_pos (ctx.reg, &(lt.pos), " redundant 'return' statement as the last term of a function");
        return Result::err [Context 'm 'r, String 'r] msg;
      },
      _ => ()
    }
    if lt.typ.has_value () {
      let ltt = lt.typ.get_value ();
      match subtype_res (&fn_ctx, &(f.ret_type), &ltt) {
        ok _ => (),
        err e => {
          return Result::err [Context 'm 'r, String 'r] (prepend_pos (ctx.reg, &(lt.pos), e.view ()));
        }
      }
    }
    li <- li + 1;
  }

  match f.body.data {
    block _ => {
      if ln == 0 {
        let err = prepend_pos (ctx.reg, &(f.body.pos), "expected non-empty function block");
        return Result::err [Context 'm 'r, String 'r] err;
      }
    },
    _ => ()
  }

  Result::ok [Context 'm 'r, String 'r] out_ctx
}

pub fn typecheck_function(ctx: &Context 'm 'r, f: &IrFunction 'm) -> (Optional stl::string, Context 'm 'r) {
  match typecheck_function_res (ctx, f) {
    ok out_ctx => (Optional::none [stl::string] (), out_ctx),
    err msg => (Optional::make_optional [stl::string] (stl::string::from_view (msg.view ())), *ctx)
  }
}
}
