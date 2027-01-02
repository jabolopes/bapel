implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}


fn prepend_pos ['r: Region](reg: RegionHandle 'r, pos: &Pos, err: String) -> String 'r {
  if err.starts_with "in \"" || pos.is_empty () {
    return err.clone_into reg;
  }
  let s = StringBuilder.mk reg;
  format (&s, "{*pos}: {err}");
  s.freeze ()
}

scope ['m: Region, 'r: Region] {
impl Context 'm 'r {
fn resolve_trait_method_app(self: &Self, term: &IrTerm 'm) -> (bool, String 'm, Vec 'r (IrType 'm)) {
  let rev_args = Vec.mk self.reg;
  let curr = *term;
  for {
    match curr.data {
      app_type at => {
        rev_args.push at.arg;
        curr <- at.fun.get ();
      },
      _ => {
        break;
      }
    }
  }
  let type_args = Vec.mk self.reg;
  let n = rev_args.size ();
  let i = n - 1;
  for i >= 0 {
    type_args.push (rev_args.get i);
    i <- i - 1;
  }
  if curr.data is var_t sym {
    let vid = sym.name;
    let pos = vid.find ("::", 0);
    if pos >= 0 {
      let trait_name = vid.substr (0, pos);
      if self.contains_trait &trait_name {
        return (true, trait_name, type_args);
      }
    }
  }
  let empty_s: String 'm = "";
  (false, empty_s, type_args)
}

fn typecheck_term_res(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  match self.typecheck_term_impl (expect_returns, term) {
    ok out_ctx => Result.ok out_ctx,
    err msg => Result.err (prepend_pos (self.reg, &term.pos, msg))
  }
}

fn typecheck_app_term(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  fun_ptr: &IrTerm 'm,
  arg_ptr: &IrTerm 'm,
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  self.typecheck_term_res (expect_returns, fun_ptr)?;
  self.typecheck_term_res (expect_returns, arg_ptr)?;
  let ft = match fun_ptr.typ {
    some v => v,
    none _ => { return Result.err "expected term to have function type"; }
  };
  match ft.data {
    fun_t fun_type => {
      if arg_ptr.typ is some at {
        subtype (self, &at, fun_type.arg.as_raw ())?;
      }
      if term.typ is some tt {
        subtype (self, fun_type.ret.as_raw (), &tt)?;
      }
      Result.ok (*self)
    },
    _ => Result.err "expected term to have function type"
  }
}

fn typecheck_app_type(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  fun_ptr: &IrTerm 'm,
  arg_type: &IrType 'm,
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  self.typecheck_term_res (expect_returns, fun_ptr)?;
  let ft = match fun_ptr.typ {
    some v => v,
    none _ => { return Result.err "expected term to have forall type"; }
  };
  match ft.data {
    forall_t forall_type => {
      self.is_wellformed_type_res arg_type?;
      let arg_kind = self.infer_kind_res arg_type?;
      if !forall_type.param.kind.equals &arg_kind {
        return Result.err "expected argument in type application to match forall type's kind";
      }
      for b in forall_type.param.bounds {
        let sb = IrType.substitute_var (&b, self.mod_reg, forall_type.param.var, arg_type);
        if self.satisfies_bound (arg_type, &sb) is some msg {
          return Result.err msg;
        }
      }

      let (is_tm, trait_name, targs) = self.resolve_trait_method_app term;
      if is_tm && self.lookup_trait &trait_name is some tb {
        let expected_args = tb.type_params.size () + 1;
        if targs.size () == expected_args {
          let self_type = targs.get 0;
          let trait_type = IrType.new_name trait_name;
          for i in Range.mk (1, expected_args) {
            trait_type <- IrType.new_app (self.mod_reg, trait_type, targs.get i);
          }
          if self.satisfies_bound (&self_type, &trait_type) is some msg {
            return Result.err msg;
          }
        }
      }

      let typ = IrType.substitute_var (forall_type.body.as_raw (), self.mod_reg, forall_type.param.var, arg_type);
      if term.typ is some tt {
        subtype (self, &typ, &tt)?;
      }
      Result.ok (*self)
    },
    _ => Result.err "expected term to have forall type"
  }
}

fn typecheck_block(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  terms: &Vec 'm (IrTerm 'm),
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  let cur_ctx = self.enter_scope ();
  let n = terms.size ();
  for t in terms {
    cur_ctx <- cur_ctx.typecheck_term_res (expect_returns, &t)?;
  }
  if n > 0 && term.typ is some tt {
    let last_t = terms.get (n - 1);
    if last_t.typ is some lt {
      subtype (&cur_ctx, &lt, &tt)?;
    }
  }
  Result.ok (*self)
}

fn typecheck_const(
  self: &Self,
  lit: &IrLiteral 'm,
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  if lit.is_rune () {
    if term.typ is some tt {
      let typ: IrType 'm = IrType.new_name "i8";
      subtype (self, &typ, &tt)?;
    }
  } else if lit.is_str () {
    if term.typ is some tt {
      let typ = IrType.new_app (self.mod_reg, IrType.new_name "String", IrType.new_name "Static");
      subtype (self, &typ, &tt)?;
    }
  } else {
    if term.typ is some tt {
      let k = self.infer_kind_res &tt?;
      if !k.is_type_kind () {
        return Result.err "expected type to have kind *";
      }
    }
  }
  Result.ok (*self)
}

fn typecheck_injection(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  variant_type: &IrType 'm,
  tag_name: &String 'm,
  val_ptr: &IrTerm 'm,
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  let reduced = self.reduce_whnf variant_type;
  let vt = reduced.unfold_mu self.mod_reg;
  match vt.data {
    variant_t tags => {
      let k = self.infer_kind_res &vt?;
      if !k.is_type_kind () {
        return Result.err "expected variant type to have kind *";
      }
      let found = false;
      let tag_type: IrType 'm = IrType.new_name "";
      for tag in tags {
        if tag.id == *tag_name {
          tag_type <- tag.typ.get ();
          found <- true;
          break;
        }
      }
      if !found {
        let err = StringBuilder.mk self.reg;
        format (&err, "tag {*tag_name} not found in variant");
        return Result.err (err.freeze ());
      }
      self.typecheck_term_res (expect_returns, val_ptr)?;
      if val_ptr.typ is some val_t {
        subtype (self, &val_t, &tag_type)?;
      }
      if term.typ is some tt {
        subtype (self, &vt, &tt)?;
      }
      Result.ok (*self)
    },
    _ => Result.err "expected variant type"
  }
}

fn typecheck_lambda(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  arg: FunctionArg 'm,
  body_ptr: &IrTerm 'm,
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  let k = self.infer_kind_res &arg.typ?;
  if !k.is_type_kind () {
    return Result.err "expected lambda argument to have kind *";
  }
  let empty_tps = Vec.empty ();
  let args = Vec.mk self.mod_reg;
  args.push arg;
  let fn_ctx = self.enter_function (&empty_tps, &args);

  let lambda_ret = IrType.new_unit ();
  match term.typ {
    some tt => {
      match tt.data {
        fun_t ft => { lambda_ret <- ft.ret.get (); () },
        _ => {
          match body_ptr.typ {
            some bt => { lambda_ret <- bt; },
            none _ => ()
          }
        }
      }
    },
    none _ => {
      match body_ptr.typ {
        some bt => { lambda_ret <- bt; },
        none _ => ()
      }
    }
  }

  expect_returns.push lambda_ret;
  let r = fn_ctx.typecheck_term_res (expect_returns, body_ptr);
  expect_returns.pop_back ();
  r?;

  let last = Vec.mk self.reg;
  body_ptr.collect_last_terms &last;
  for lt in last {
    if lt.data is return_t {
      return Result.err "redundant 'return' statement as the last term of a function";
    }
    if lt.typ is some ltt && body_ptr.typ is some bt {
      subtype (&fn_ctx, &bt, &ltt)?;
    }
  }

  if body_ptr.typ is some bt && term.typ is some tt {
    let ft = IrType.new_fun (self.mod_reg, arg.typ, bt);
    subtype (&fn_ctx, &ft, &tt)?;
  }
  Result.ok (*self)
}

fn typecheck_let(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  var_name: String 'm,
  var_type_opt: Optional (IrType 'm),
  val_ptr: &IrTerm 'm,
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  let var_type = match var_type_opt {
    some vt => vt,
    none _ => match val_ptr.typ {
      some vt => vt,
      none _ => IrType.new_unit ()
    }
  };

  if var_type_opt is some vt {
    self.is_wellformed_type_res &vt?;
    let k = self.infer_kind_res &vt?;
    if !k.is_type_kind () {
      return Result.err "expected let variable to have kind *";
    }
  }

  let is_wildcard = var_name == "_";
  if !is_wildcard && self.contains_term_def_in_scope &var_name {
    let err = StringBuilder.mk self.reg;
    format (&err, "Context is not wellformed: term \"{var_name}\" is already defined");
    return Result.err (err.freeze ());
  }

  let next_ctx = if is_wildcard {
    *self
  } else {
    self.add_bind_unchecked (Binding.new_term_def (var_name, var_type))
  };
  next_ctx.typecheck_term_res (expect_returns, val_ptr)?;

  if val_ptr.typ is some val_t {
    if var_type_opt is some vt {
      subtype (&next_ctx, &val_t, &vt)?;
    }
    if term.typ is some tt {
      subtype (&next_ctx, &val_t, &tt)?;
    }
  }
  Result.ok next_ctx
}

fn typecheck_match(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  scr_ptr: &IrTerm 'm,
  arms: &Vec 'm (MatchArm 'm (IrTerm 'm)),
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  self.typecheck_term_res (expect_returns, scr_ptr)?;
  let scr_t = match scr_ptr.typ {
    some v => v,
    none _ => { return Result.ok (*self); }
  };
  let reduced = self.reduce_whnf &scr_t;
  let vt = reduced.unfold_mu self.mod_reg;
  match vt.data {
    variant_t tags => {
      let tn = tags.size ();
      let seen = Set.mk self.reg;
      let remaining = tn;
      let has_wildcard = false;
      let match_type = term.typ;

      for arm in arms {
        if has_wildcard {
          return Result.err "unreachable match arm after wildcard \"_\"";
        }
        let arm_ctx = *self;
        if arm.tag == "_" {
          if arm.index is some {
            return Result.err "wildcard match arm must not have a tag index";
          }
          has_wildcard <- true;
        } else {
          let idx = match arm.index {
            some v => v,
            none _ => {
              let msg = StringBuilder.mk self.reg;
              format (&msg, "invalid tag index for match arm \"{arm.tag}\"");
              return Result.err (msg.freeze ());
            }
          };
          if idx < 0 || idx >= tn {
            let msg = StringBuilder.mk self.reg;
            format (&msg, "invalid tag index for match arm \"{arm.tag}\"");
            return Result.err (msg.freeze ());
          }
          let tag = tags.get idx;
          if tag.id != arm.tag {
            let msg = StringBuilder.mk self.reg;
            format (&msg, "invalid tag index for match arm \"{arm.tag}\"");
            return Result.err (msg.freeze ());
          }
          if seen.contains &idx {
            let msg = StringBuilder.mk self.reg;
            format (&msg, "duplicate match arm for tag \"{arm.tag}\"");
            return Result.err (msg.freeze ());
          }
          seen.insert idx;
          remaining <- remaining - 1;
          let bind_type = if arm.by_ref {
            IrType.new_app (self.mod_reg, IrType.new_name "Ptr", tag.typ.get ())
          } else {
            tag.typ.get ()
          };
          arm_ctx <- arm_ctx.add_bind_unchecked (Binding.new_term_def (arm.arg, bind_type));
        }

        let ab_ptr = arm.body.as_raw ();
        arm_ctx.typecheck_term_res (expect_returns, ab_ptr)?;
        if !(ab_ptr.data is return_t) && ab_ptr.typ is some abt {
          match match_type {
            none _ => { match_type <- Optional.some abt; },
            some mt => { subtype (&arm_ctx, &abt, &mt)?; }
          }
        }
      }

      if !has_wildcard && remaining > 0 {
        for ti in Range.mk (0, tn) {
          if !seen.contains &ti {
            let tag = tags.get ti;
            let msg = StringBuilder.mk self.reg;
            format (&msg, "non-exhaustive match: missing tag \"{tag.id}\" of variant type");
            return Result.err (msg.freeze ());
          }
        }
      }

      if match_type is some mt && term.typ is some tt {
        subtype (self, &mt, &tt)?;
      }
      Result.ok (*self)
    },
    _ => Result.err "expected variant type in match"
  }
}

fn typecheck_region(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  name: String 'm,
  parent: String 'm,
  body_ptr: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  if !self.is_region_in_scope &parent {
    let msg = StringBuilder.mk self.reg;
    format (&msg, "unknown parent region \"{parent}\"");
    return Result.err (msg.freeze ());
  }
  let reg_ctx = self.add_bind_unchecked (Binding.new_region (name, parent));
  let handle_ty = IrType.new_app (self.mod_reg, 
    IrType.new_name "RegionHandle",
    IrType.new_name name
  );
  reg_ctx <- reg_ctx.add_bind_unchecked (Binding.new_term_def (name, handle_ty));
  reg_ctx.typecheck_term_res (expect_returns, body_ptr)?;
  // Escape check: body's result type must be well-formed in the OUTER ctx (cannot mention name).
  if body_ptr.typ is some bt {
    self.is_wellformed_type_res &bt?;
  }
  Result.ok (*self)
}

fn typecheck_term_impl(
  self: &Self,
  expect_returns: &Vec 'r (IrType 'm),
  term: &IrTerm 'm
) -> Result (Context 'm 'r) (String 'r) {
  match term.data {
    app_term c => self.typecheck_app_term (expect_returns, c.fun.as_raw (), c.arg.as_raw (), term),
    app_type c => self.typecheck_app_type (expect_returns, c.fun.as_raw (), &c.arg, term),
    assign a => {
      let ret_ptr = a.ret.as_raw ();
      let arg_ptr = a.arg.as_raw ();
      self.typecheck_term_res (expect_returns, ret_ptr)?;
      self.typecheck_term_res (expect_returns, arg_ptr)?;
      if ret_ptr.typ is some rt && arg_ptr.typ is some at {
        subtype (self, &at, &rt)?;
      }
      Result.ok (*self)
    },
    block terms => self.typecheck_block (expect_returns, &terms, term),
    const_t lit => self.typecheck_const (&lit, term),
    injection c => self.typecheck_injection (expect_returns, &c.variant_type, &c.tag, c.value.as_raw (), term),
    lambda c => self.typecheck_lambda (expect_returns, c.arg, c.body.as_raw (), term),
    let_t c => self.typecheck_let (expect_returns, c.var, c.var_type, c.value.as_raw (), term),
    match_t c => self.typecheck_match (expect_returns, c.term.as_raw (), &c.arms, term),
    projection c => self.typecheck_term_res (expect_returns, c.term.as_raw ()),
    return_t expr => {
      let en = expect_returns.size ();
      if en == 0 {
        return Result.err "return statement must be inside a function or lambda";
      }
      let expr_ptr = expr.as_raw ();
      self.typecheck_term_res (expect_returns, expr_ptr)?;
      if expr_ptr.typ is some et {
        let expected = expect_returns.get (en - 1);
        subtype (self, &et, &expected)?;
      }
      Result.ok (*self)
    },
    loop_t body => {
      self.typecheck_term_res (expect_returns, body.as_raw ())?;
      Result.ok (*self)
    },
    region_t r => self.typecheck_region (expect_returns, r.name, r.parent, r.body.as_raw ()),
    break_t _ => Result.ok (*self),
    continue_t _ => Result.ok (*self),
    struct_t s => {
      for lv in s.values {
        self.typecheck_term_res (expect_returns, lv.value.as_raw ())?;
      }
      Result.ok (*self)
    },
    tuple_t elems => {
      for e in elems {
        self.typecheck_term_res (expect_returns, &e)?;
      }
      Result.ok (*self)
    },
    type_abs c => {
      let tps = Vec.mk self.mod_reg;
      tps.push c.param;
      let empty_args = Vec.empty ();
      let abs_ctx = self.enter_function (&tps, &empty_args);
      let body_ptr = c.body.as_raw ();
      abs_ctx.typecheck_term_res (expect_returns, body_ptr)?;
      if body_ptr.typ is some bt && term.typ is some tt {
        let ft = IrType.new_forall (self.mod_reg, c.param, bt);
        subtype (&abs_ctx, &ft, &tt)?;
      }
      Result.ok (*self)
    },
    var_t sym => {
      if self.lookup_term_sym &sym is some vt {
        if term.typ is some tt {
          subtype (self, &vt, &tt)?;
        }
        return Result.ok (*self);
      }
      let err = StringBuilder.mk self.reg;
      format (&err, "variable \"{sym.name}\" is undefined");
      Result.err (err.freeze ())
    }
  }
}

fn typecheck_function_res(self: &Self, f: &IrFunction 'm) -> Result (Context 'm 'r) (String 'r) {
  let arg_types = Vec.mk self.mod_reg;
  let an = f.args.size ();
  for a in f.args {
    arg_types.push a.typ;
  }
  let arg_t = if an == 1 {
    arg_types.get 0
  } else {
    IrType.new_tuple arg_types
  };
  let fn_type = IrType.new_fun (self.mod_reg, arg_t, f.ret_type);
  let tn = f.type_params.size ();
  let ti = tn - 1;
  for ti >= 0 {
    let tp = f.type_params.get ti;
    fn_type <- IrType.new_forall (self.mod_reg, tp, fn_type);
    ti <- ti - 1;
  }

  let out_ctx = self.add_bind_unchecked (Binding.new_term_def (f.id, fn_type));
  let fn_ctx = out_ctx.enter_function (&f.type_params, &f.args);

  let expect_returns = Vec.mk self.reg;
  expect_returns.push f.ret_type;

  fn_ctx.typecheck_term_res (&expect_returns, &f.body)?;

  let last = Vec.mk self.reg;
  f.body.collect_last_terms &last;
  let ln = last.size ();
  for lt in last {
    if lt.data is return_t {
      let msg = prepend_pos (self.reg, &lt.pos, " redundant 'return' statement as the last term of a function");
      return Result.err msg;
    }
    if lt.typ is some ltt {
      if subtype (&fn_ctx, &f.ret_type, &ltt) is err e {
        return Result.err (prepend_pos (self.reg, &lt.pos, e));
      }
    }
  }

  if f.body.data is block && ln == 0 {
    let err = prepend_pos (self.reg, &f.body.pos, "expected non-empty function block");
    return Result.err err;
  }

  Result.ok out_ctx
}
}

pub fn typecheck_function(ctx: &Context 'm 'r, f: &IrFunction 'm) -> (Optional (String 'r), Context 'm 'r) {
  match ctx.typecheck_function_res f {
    ok out_ctx => (Optional.none (), out_ctx),
    err msg => (Optional.some msg, *ctx)
  }
}
}
