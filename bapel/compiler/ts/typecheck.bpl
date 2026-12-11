implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn format_pos(pos: &Pos) -> stl::string {
  if pos.filename.empty () {
    return stl::string::from_view "";
  }
  let s: stl::string = stl::string::from_view "in \"";
  s.append (pos.filename.view ());
  s.append "\" in ";
  if pos.begin_line == pos.end_line {
    s.append "line ";
    let ls: stl::string = i64_to_string pos.begin_line;
    s.append (ls.view ());
  } else {
    s.append "lines ";
    let sl: stl::string = i64_to_string pos.begin_line;
    s.append (sl.view ());
    s.append "-";
    let el: stl::string = i64_to_string pos.end_line;
    s.append (el.view ());
  }
  s
}

fn prepend_pos(pos: &Pos, err: stl::string) -> stl::string {
  let s: stl::string = format_pos pos;
  s.append ":\n";
  s.append (err.view ());
  s
}

fn collect_last_terms ['m: Region, 'r: Region](term: &IrTerm 'm, out: &Vec 'r (IrTerm 'm)) -> () {
  match term.data {
    block terms => {
      let n: i64 = terms.size ();
      if n > 0 {
        let last: IrTerm 'm = terms.get (n - 1);
        collect_last_terms (&last, out);
      }
    },
    _ => {
      out.push (*term); ()
    }
  }
}

scope ['m: Region, 'r: Region] {
fn resolve_trait_method_app(ctx: &Context 'm 'r, term: &IrTerm 'm) -> (bool, stl::string, Vec 'r (IrType 'm)) {
  let rev_args: Vec 'r (IrType 'm) = Vec::mk ['r, IrType 'm] ctx.reg;
  let curr: IrTerm 'm = *term;
  let looping: bool = true;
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
  let type_args: Vec 'r (IrType 'm) = Vec::mk ['r, IrType 'm] ctx.reg;
  let n: i64 = rev_args.size ();
  let i: i64 = n - 1;
  for i >= 0 {
    type_args.push (rev_args.get i);
    i <- i - 1;
  }
  match curr.data {
    var_t vid => {
      let pos: i64 = vid.find ("::", 0);
      if pos >= 0 {
        let trait_name_r: String 'm = vid.substr (0, pos);
        let trait_name: stl::string = stl::string::from_view (trait_name_r.view ());
        if ctx.contains_trait (&trait_name) {
          return (true, trait_name, type_args);
        }
      }
    },
    _ => ()
  }
  (false, stl::string::from_view "", type_args)
}

fn typecheck_term_res(
  ctx: &Context 'm 'r,
  expect_returns: &Vec 'r (IrType 'm),
  term: &IrTerm 'm
) -> Result (Context 'm 'r) stl::string {
  match typecheck_term_impl (ctx, expect_returns, term) {
    ok out_ctx => Result::ok [Context 'm 'r, stl::string] out_ctx,
    err msg => Result::err [Context 'm 'r, stl::string] (prepend_pos (&(term.pos), msg))
  }
}

fn typecheck_term_impl(
  ctx: &Context 'm 'r,
  expect_returns: &Vec 'r (IrType 'm),
  term: &IrTerm 'm
) -> Result (Context 'm 'r) stl::string {
  match term.data {
    app_term c => {
      typecheck_term_res (ctx, expect_returns, c.fun.as_raw ())?;
      typecheck_term_res (ctx, expect_returns, c.arg.as_raw ())?;
      let fun_ptr: &IrTerm 'm = c.fun.as_raw ();
      if !(fun_ptr.typ.has_value ()) {
        return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected term to have function type");
      }
      let ft: IrType 'm = fun_ptr.typ.get_value ();
      match ft.data {
        fun_t fun_type => {
          let arg_ptr: &IrTerm 'm = c.arg.as_raw ();
          if arg_ptr.typ.has_value () {
            let at: IrType 'm = arg_ptr.typ.get_value ();
            subtype_res (ctx, &at, fun_type.arg.as_raw ())?;
          }
          if term.typ.has_value () {
            let tt: IrType 'm = term.typ.get_value ();
            subtype_res (ctx, fun_type.ret.as_raw (), &tt)?;
          }
          Result::ok [Context 'm 'r, stl::string] (*ctx)
        },
        _ => Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected term to have function type")
      }
    },
    app_type c => {
      typecheck_term_res (ctx, expect_returns, c.fun.as_raw ())?;
      let fun_ptr: &IrTerm 'm = c.fun.as_raw ();
      if !(fun_ptr.typ.has_value ()) {
        return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected term to have forall type");
      }
      let ft: IrType 'm = fun_ptr.typ.get_value ();
      match ft.data {
        forall_t forall_type => {
          let wfe: Optional stl::string = is_wellformed_type (ctx, &(c.arg));
          if wfe.has_value () { return Result::err [Context 'm 'r, stl::string] (wfe.get_value ()); }
          let kres: (Optional (IrKind 'm), stl::string) = infer_kind (ctx, &(c.arg));
          if !(kres.0.has_value ()) {
            return Result::err [Context 'm 'r, stl::string] kres.1;
          }
          let arg_kind: IrKind 'm = kres.0.get_value ();
          if !ir_kind_equals (&(forall_type.param.kind), &arg_kind) {
            return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected argument in type application to match forall type's kind");
          }
          let be: Optional stl::string = satisfies_bounds (ctx, &(c.arg), &(forall_type.param.bounds));
          if be.has_value () { return Result::err [Context 'm 'r, stl::string] (be.get_value ()); }

          let tm_res: (bool, stl::string, Vec 'r (IrType 'm)) = resolve_trait_method_app (ctx, term);
          if tm_res.0 {
            let opt_tb: Optional (TraitBindData 'm) = ctx.lookup_trait (&(tm_res.1));
            if opt_tb.has_value () {
              let tb: TraitBindData 'm = opt_tb.get_value ();
              let expected_args: i64 = tb.type_params.size () + 1;
              let targs: Vec 'r (IrType 'm) = tm_res.2;
              if targs.size () == expected_args {
                let self_type: IrType 'm = targs.get 0;
                let trait_type: IrType 'm = IrType::new_name (String::from_view (ctx.mod_reg, tm_res.1.view ()));
                let i: i64 = 1;
                for i < expected_args {
                  trait_type <- IrType::new_app (ctx.mod_reg, trait_type, targs.get i);
                  i <- i + 1;
                }
                let tbe: Optional stl::string = satisfies_bound (ctx, &self_type, &trait_type);
                if tbe.has_value () { return Result::err [Context 'm 'r, stl::string] (tbe.get_value ()); }
              }
            }
          }

          let fav: stl::string = stl::string::from_view (forall_type.param.var.view ());
          let typ: IrType 'm = IrType::substitute_var (forall_type.body.as_raw (), ctx.mod_reg, &fav, &(c.arg));
          if term.typ.has_value () {
            let tt: IrType 'm = term.typ.get_value ();
            subtype_res (ctx, &typ, &tt)?;
          }
          Result::ok [Context 'm 'r, stl::string] (*ctx)
        },
        _ => Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected term to have forall type")
      }
    },
    assign a => {
      let ret_ptr: &IrTerm 'm = a.ret.as_raw ();
      let arg_ptr: &IrTerm 'm = a.arg.as_raw ();
      typecheck_term_res (ctx, expect_returns, ret_ptr)?;
      typecheck_term_res (ctx, expect_returns, arg_ptr)?;
      if ret_ptr.typ.has_value () && arg_ptr.typ.has_value () {
        let rt: IrType 'm = ret_ptr.typ.get_value ();
        let at: IrType 'm = arg_ptr.typ.get_value ();
        subtype_res (ctx, &rt, &at)?;
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    block terms => {
      let cur_ctx: Context 'm 'r = ctx.enter_scope ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm 'm = terms.get i;
        cur_ctx <- typecheck_term_res (&cur_ctx, expect_returns, &t)?;
        i <- i + 1;
      }
      if n > 0 && term.typ.has_value () {
        let last_t: IrTerm 'm = terms.get (n - 1);
        if last_t.typ.has_value () {
          let lt: IrType 'm = last_t.typ.get_value ();
          let tt: IrType 'm = term.typ.get_value ();
          subtype_res (&cur_ctx, &lt, &tt)?;
        }
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    const_t lit => {
      if lit.is_rune () {
        if term.typ.has_value () {
          let typ: IrType 'm = IrType::new_name (String::from_view (ctx.mod_reg, "i8"));
          let tt: IrType 'm = term.typ.get_value ();
          subtype_res (ctx, &typ, &tt)?;
        }
      } else if lit.is_str () {
        if term.typ.has_value () {
          let typ: IrType 'm = IrType::new_name (String::from_view (ctx.mod_reg, "StringView"));
          let tt: IrType 'm = term.typ.get_value ();
          subtype_res (ctx, &typ, &tt)?;
        }
      } else {
        if term.typ.has_value () {
          let tt: IrType 'm = term.typ.get_value ();
          let kres: (Optional (IrKind 'm), stl::string) = infer_kind (ctx, &tt);
          if !(kres.0.has_value ()) {
            return Result::err [Context 'm 'r, stl::string] kres.1;
          }
          let k: IrKind 'm = kres.0.get_value ();
          if !(k.is_type_kind ()) {
            return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected type to have kind *");
          }
        }
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    injection c => {
      let reduced: IrType 'm = reduce_whnf (ctx, &(c.variant_type));
      let vt: IrType 'm = unfold_mu_type (ctx.mod_reg, &reduced);
      match vt.data {
        variant_t tags => {
          let kres: (Optional (IrKind 'm), stl::string) = infer_kind (ctx, &vt);
          if !(kres.0.has_value ()) {
            return Result::err [Context 'm 'r, stl::string] kres.1;
          }
          let k: IrKind 'm = kres.0.get_value ();
          if !(k.is_type_kind ()) {
            return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected variant type to have kind *");
          }
          let found: bool = false;
          let tag_type: IrType 'm = IrType::new_name (String::from_view (ctx.mod_reg, ""));
          let n: i64 = tags.size ();
          let i: i64 = 0;
          for i < n && !found {
            let tag: NamedType 'm (IrType 'm) = tags.get i;
            if tag.id.view () == c.tag.view () {
              tag_type <- *(tag.typ.as_raw ());
              found <- true;
            }
            i <- i + 1;
          }
          if !found {
            let err: stl::string = stl::string::from_view "tag ";
            err.append (c.tag.view ());
            err.append " not found in variant";
            return Result::err [Context 'm 'r, stl::string] err;
          }
          typecheck_term_res (ctx, expect_returns, c.value.as_raw ())?;
          let val_ptr: &IrTerm 'm = c.value.as_raw ();
          if val_ptr.typ.has_value () {
            let val_t: IrType 'm = val_ptr.typ.get_value ();
            subtype_res (ctx, &val_t, &tag_type)?;
          }
          if term.typ.has_value () {
            let tt: IrType 'm = term.typ.get_value ();
            subtype_res (ctx, &vt, &tt)?;
          }
          Result::ok [Context 'm 'r, stl::string] (*ctx)
        },
        _ => Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected variant type")
      }
    },
    lambda c => {
      let kres: (Optional (IrKind 'm), stl::string) = infer_kind (ctx, &(c.arg.typ));
      if !(kres.0.has_value ()) {
        return Result::err [Context 'm 'r, stl::string] kres.1;
      }
      let k: IrKind 'm = kres.0.get_value ();
      if !(k.is_type_kind ()) {
        return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected lambda argument to have kind *");
      }
      let empty_tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::empty ['m, TypeParam 'm (IrType 'm)] ();
      let args: Vec 'm (FunctionArg 'm) = Vec::mk ['m, FunctionArg 'm] ctx.mod_reg;
      args.push c.arg;
      let fn_ctx: Context 'm 'r = ctx.enter_function (&empty_tps, &args);

      let body_ptr: &IrTerm 'm = c.body.as_raw ();
      let lambda_ret: IrType 'm = IrType::new_unit ();
      if term.typ.has_value () {
        let tt: IrType 'm = term.typ.get_value ();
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
      let r: Result (Context 'm 'r) stl::string = typecheck_term_res (&fn_ctx, expect_returns, body_ptr);
      expect_returns.pop_back ();
      r?;

      let last: Vec 'r (IrTerm 'm) = Vec::mk ['r, IrTerm 'm] ctx.reg;
      collect_last_terms (body_ptr, &last);
      let ln: i64 = last.size ();
      let li: i64 = 0;
      for li < ln {
        let lt: IrTerm 'm = last.get li;
        match lt.data {
          return_t _ => {
            return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "redundant 'return' statement as the last term of a function");
          },
          _ => ()
        }
        if lt.typ.has_value () && body_ptr.typ.has_value () {
          let bt: IrType 'm = body_ptr.typ.get_value ();
          let ltt: IrType 'm = lt.typ.get_value ();
          subtype_res (&fn_ctx, &bt, &ltt)?;
        }
        li <- li + 1;
      }

      if body_ptr.typ.has_value () && term.typ.has_value () {
        let ft: IrType 'm = IrType::new_fun (ctx.mod_reg, c.arg.typ, body_ptr.typ.get_value ());
        let tt: IrType 'm = term.typ.get_value ();
        subtype_res (&fn_ctx, &ft, &tt)?;
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    let_t c => {
      let val_ptr: &IrTerm 'm = c.value.as_raw ();
      let var_type: IrType 'm = if c.var_type.has_value () {
        c.var_type.get_value ()
      } else if val_ptr.typ.has_value () {
        val_ptr.typ.get_value ()
      } else {
        IrType::new_unit ()
      };

      if c.var_type.has_value () {
        let vt: IrType 'm = c.var_type.get_value ();
        let wfe: Optional stl::string = is_wellformed_type (ctx, &vt);
        if wfe.has_value () { return Result::err [Context 'm 'r, stl::string] (wfe.get_value ()); }
        let kres: (Optional (IrKind 'm), stl::string) = infer_kind (ctx, &vt);
        if !(kres.0.has_value ()) {
          return Result::err [Context 'm 'r, stl::string] kres.1;
        }
        let k: IrKind 'm = kres.0.get_value ();
        if !(k.is_type_kind ()) {
          return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected let variable to have kind *");
        }
      }

      let is_wildcard: bool = c.var.view () == "_";
      let cvar_s: stl::string = stl::string::from_view (c.var.view ());
      if !is_wildcard && ctx.contains_term_def_in_scope (&cvar_s) {
        let err: stl::string = stl::string::from_view "Context is not wellformed: term \"";
        err.append (c.var.view ());
        err.append "\" is already defined";
        return Result::err [Context 'm 'r, stl::string] err;
      }

      let next_ctx: Context 'm 'r = if is_wildcard {
        *ctx
      } else {
        ctx.add_bind_unchecked (Binding::new_term_def (cvar_s, var_type))
      };
      typecheck_term_res (&next_ctx, expect_returns, val_ptr)?;

      if val_ptr.typ.has_value () && c.var_type.has_value () {
        let val_t: IrType 'm = val_ptr.typ.get_value ();
        let vt: IrType 'm = c.var_type.get_value ();
        subtype_res (&next_ctx, &val_t, &vt)?;
      }
      if term.typ.has_value () && val_ptr.typ.has_value () {
        let val_t: IrType 'm = val_ptr.typ.get_value ();
        let tt: IrType 'm = term.typ.get_value ();
        subtype_res (&next_ctx, &val_t, &tt)?;
      }
      Result::ok [Context 'm 'r, stl::string] next_ctx
    },
    match_t c => {
      let scr_ptr: &IrTerm 'm = c.term.as_raw ();
      typecheck_term_res (ctx, expect_returns, scr_ptr)?;
      if !(scr_ptr.typ.has_value ()) {
        return Result::ok [Context 'm 'r, stl::string] (*ctx);
      }
      let scr_t: IrType 'm = scr_ptr.typ.get_value ();
      let reduced: IrType 'm = reduce_whnf (ctx, &scr_t);
      let vt: IrType 'm = unfold_mu_type (ctx.mod_reg, &reduced);
      match vt.data {
        variant_t tags => {
          let tn: i64 = tags.size ();
          let seen: Set 'r i64 = Set::mk ['r, i64] ctx.reg;
          let remaining: i64 = tn;
          let has_wildcard: bool = false;
          let match_type: Optional (IrType 'm) = Optional::none [IrType 'm] ();

          let an: i64 = c.arms.size ();
          let ai: i64 = 0;
          for ai < an {
            let arm: MatchArm 'm (IrTerm 'm) = c.arms.get ai;
            if has_wildcard {
              return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "unreachable match arm after wildcard \"_\"");
            }
            let arm_ctx: Context 'm 'r = *ctx;
            if arm.tag.view () == "_" {
              if arm.index.has_value () {
                return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "wildcard match arm must not have a tag index");
              }
              has_wildcard <- true;
            } else {
              if !(arm.index.has_value ()) {
                let msg: stl::string = stl::string::from_view "invalid tag index for match arm \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return Result::err [Context 'm 'r, stl::string] msg;
              }
              let idx: i64 = arm.index.get_value ();
              if idx < 0 || idx >= tn {
                let msg: stl::string = stl::string::from_view "invalid tag index for match arm \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return Result::err [Context 'm 'r, stl::string] msg;
              }
              let tag: NamedType 'm (IrType 'm) = tags.get idx;
              if tag.id.view () != arm.tag.view () {
                let msg: stl::string = stl::string::from_view "invalid tag index for match arm \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return Result::err [Context 'm 'r, stl::string] msg;
              }
              if seen.contains (&idx) {
                let msg: stl::string = stl::string::from_view "duplicate match arm for tag \"";
                msg.append (arm.tag.view ());
                msg.append "\"";
                return Result::err [Context 'm 'r, stl::string] msg;
              }
              seen.insert idx;
              remaining <- remaining - 1;
              arm_ctx <- arm_ctx.add_bind_unchecked (Binding::new_term_def (stl::string::from_view (arm.arg.view ()), *(tag.typ.as_raw ())));
            }

            let ab_ptr: &IrTerm 'm = arm.body.as_raw ();
            typecheck_term_res (&arm_ctx, expect_returns, ab_ptr)?;
            let is_ret: bool = match ab_ptr.data {
              return_t _ => true,
              _ => false
            };
            if !is_ret && !(match_type.has_value ()) && ab_ptr.typ.has_value () {
              match_type <- Optional::make_optional [IrType 'm] (ab_ptr.typ.get_value ());
            } else if !is_ret && match_type.has_value () && ab_ptr.typ.has_value () {
              let mt: IrType 'm = match_type.get_value ();
              let abt: IrType 'm = ab_ptr.typ.get_value ();
              subtype_res (&arm_ctx, &abt, &mt)?;
            }
            ai <- ai + 1;
          }

          if !has_wildcard && remaining > 0 {
            let ti: i64 = 0;
            for ti < tn {
              if !(seen.contains (&ti)) {
                let tag: NamedType 'm (IrType 'm) = tags.get ti;
                let msg: stl::string = stl::string::from_view "non-exhaustive match: missing tag \"";
                msg.append (tag.id.view ());
                msg.append "\" of variant type";
                return Result::err [Context 'm 'r, stl::string] msg;
              }
              ti <- ti + 1;
            }
          }

          if match_type.has_value () && term.typ.has_value () {
            let mt: IrType 'm = match_type.get_value ();
            let tt: IrType 'm = term.typ.get_value ();
            subtype_res (ctx, &mt, &tt)?;
          }
          Result::ok [Context 'm 'r, stl::string] (*ctx)
        },
        _ => Result::err [Context 'm 'r, stl::string] (stl::string::from_view "expected variant type in match")
      }
    },
    projection c => typecheck_term_res (ctx, expect_returns, c.term.as_raw ()),
    try_t expr => typecheck_term_res (ctx, expect_returns, expr.as_raw ()),
    return_t expr => {
      let en: i64 = expect_returns.size ();
      if en == 0 {
        return Result::err [Context 'm 'r, stl::string] (stl::string::from_view "return statement must be inside a function or lambda");
      }
      let expr_ptr: &IrTerm 'm = expr.as_raw ();
      typecheck_term_res (ctx, expect_returns, expr_ptr)?;
      if expr_ptr.typ.has_value () {
        let expected: IrType 'm = expect_returns.get (en - 1);
        let et: IrType 'm = expr_ptr.typ.get_value ();
        subtype_res (ctx, &expected, &et)?;
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    loop_t body => {
      typecheck_term_res (ctx, expect_returns, body.as_raw ())?;
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    region_t r => {
      let rname_s: stl::string = stl::string::from_view (r.name.view ());
      let rparent_s: stl::string = stl::string::from_view (r.parent.view ());
      if !(ctx.is_region_in_scope (&rparent_s)) {
        let msg: stl::string = stl::string::from_view "unknown parent region \"";
        msg.append (r.parent.view ());
        msg.append "\"";
        return Result::err [Context 'm 'r, stl::string] msg;
      }
      let reg_ctx: Context 'm 'r = ctx.add_bind_unchecked (Binding::new_region (rname_s, rparent_s));
      let handle_ty: IrType 'm = IrType::new_app (ctx.mod_reg, 
        IrType::new_name (String::from_view (ctx.mod_reg, "RegionHandle")),
        IrType::new_name r.name
      );
      reg_ctx <- reg_ctx.add_bind_unchecked (Binding::new_term_def (rname_s, handle_ty));
      let body_ptr: &IrTerm 'm = r.body.as_raw ();
      typecheck_term_res (&reg_ctx, expect_returns, body_ptr)?;
      // Escape check: body's result type must be well-formed in the OUTER ctx (cannot mention r.name).
      if body_ptr.typ.has_value () {
        let bt: IrType 'm = body_ptr.typ.get_value ();
        is_wellformed_type_res (ctx, &bt)?;
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    break_t _ => Result::ok [Context 'm 'r, stl::string] (*ctx),
    continue_t _ => Result::ok [Context 'm 'r, stl::string] (*ctx),
    struct_t values => {
      let n: i64 = values.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue 'm (IrTerm 'm) = values.get i;
        typecheck_term_res (ctx, expect_returns, lv.value.as_raw ())?;
        i <- i + 1;
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm 'm = elems.get i;
        typecheck_term_res (ctx, expect_returns, &e)?;
        i <- i + 1;
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    type_abs c => {
      let tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] ctx.mod_reg;
      tps.push c.param;
      let empty_args: Vec 'm (FunctionArg 'm) = Vec::empty ['m, FunctionArg 'm] ();
      let abs_ctx: Context 'm 'r = ctx.enter_function (&tps, &empty_args);
      let body_ptr: &IrTerm 'm = c.body.as_raw ();
      typecheck_term_res (&abs_ctx, expect_returns, body_ptr)?;
      if body_ptr.typ.has_value () && term.typ.has_value () {
        let ft: IrType 'm = IrType::new_forall (ctx.mod_reg, c.param, body_ptr.typ.get_value ());
        let tt: IrType 'm = term.typ.get_value ();
        subtype_res (&abs_ctx, &ft, &tt)?;
      }
      Result::ok [Context 'm 'r, stl::string] (*ctx)
    },
    var_t id => {
      let id_s: stl::string = stl::string::from_view (id.view ());
      let opt_t: Optional (IrType 'm) = ctx.lookup_term (&id_s);
      if opt_t.has_value () {
        if term.typ.has_value () {
          let vt: IrType 'm = opt_t.get_value ();
          let tt: IrType 'm = term.typ.get_value ();
          subtype_res (ctx, &vt, &tt)?;
        }
        return Result::ok [Context 'm 'r, stl::string] (*ctx);
      }
      let err: stl::string = stl::string::from_view "variable \"";
      err.append (id.view ());
      err.append "\" is undefined";
      Result::err [Context 'm 'r, stl::string] err
    }
  }
}

fn typecheck_function_res(ctx: &Context 'm 'r, f: &IrFunction 'm) -> Result (Context 'm 'r) stl::string {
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

  let out_ctx: Context 'm 'r = ctx.add_bind_unchecked (Binding::new_term_def (stl::string::from_view (f.id.view ()), fn_type));
  let fn_ctx: Context 'm 'r = out_ctx.enter_function (&(f.type_params), &(f.args));

  let expect_returns: Vec 'r (IrType 'm) = Vec::mk ['r, IrType 'm] ctx.reg;
  expect_returns.push f.ret_type;

  typecheck_term_res (&fn_ctx, &expect_returns, &(f.body))?;

  let last: Vec 'r (IrTerm 'm) = Vec::mk ['r, IrTerm 'm] ctx.reg;
  collect_last_terms (&(f.body), &last);
  let ln: i64 = last.size ();
  let li: i64 = 0;
  for li < ln {
    let lt: IrTerm 'm = last.get li;
    match lt.data {
      return_t _ => {
        let msg: stl::string = prepend_pos (&(lt.pos), stl::string::from_view " redundant 'return' statement as the last term of a function");
        return Result::err [Context 'm 'r, stl::string] msg;
      },
      _ => ()
    }
    if lt.typ.has_value () {
      let ltt: IrType 'm = lt.typ.get_value ();
      match subtype_res (&fn_ctx, &(f.ret_type), &ltt) {
        ok _ => (),
        err e => {
          return Result::err [Context 'm 'r, stl::string] (prepend_pos (&(lt.pos), e));
        }
      }
    }
    li <- li + 1;
  }

  match f.body.data {
    block _ => {
      if ln == 0 {
        let err: stl::string = prepend_pos (&(f.body.pos), stl::string::from_view "expected non-empty function block");
        return Result::err [Context 'm 'r, stl::string] err;
      }
    },
    _ => ()
  }

  Result::ok [Context 'm 'r, stl::string] out_ctx
}

pub fn typecheck_function(ctx: &Context 'm 'r, f: &IrFunction 'm) -> (Optional stl::string, Context 'm 'r) {
  match typecheck_function_res (ctx, f) {
    ok out_ctx => (Optional::none [stl::string] (), out_ctx),
    err msg => (Optional::make_optional [stl::string] msg, *ctx)
  }
}
}
