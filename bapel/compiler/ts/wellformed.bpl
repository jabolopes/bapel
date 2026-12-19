implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}


fn has_duplicate_rstrings ['m: Region, 'r: Region](ids: &Vec 'r (String 'm)) -> bool {
  let n = ids.size ();
  if n <= 1 {
    return false;
  }
  if n <= 16 {
    for i in Range::mk (0, n) {
      let si = ids.get i;
      for j in Range::mk (i + 1, n) {
        if si == ids.get j {
          return true;
        }
      }
    }
    return false;
  }
  region tmp : Global {
    let seen = Set::mk tmp;
    let i = 0;
    let dup = false;
    for i < n && !dup {
      let s = ids.get i;
      if seen.contains (&s) {
        dup <- true;
      } else {
        seen.insert s;
        ()
      }
      i <- i + 1;
    }
    dup
  }
}

scope ['m: Region, 'r: Region] {
fn is_wellformed_type_res(ctx: &Context 'm 'r, t: &IrType 'm) -> Result () (String 'r) {
  match t.data {
    app_t a => {
      is_wellformed_type_res (ctx, a.fun.as_raw ())?;
      is_wellformed_type_res (ctx, a.arg.as_raw ())
    },
    array_t arr => is_wellformed_type_res (ctx, arr.elem.as_raw ()),
    exist_var_t _ => Result::ok (),
    forall_t _ => {
      let res = ctx.add_fresh_type t;
      let new_ctx = res.0;
      let body = res.2;
      is_wellformed_type_res (&new_ctx, &body)
    },
    fun_t f => {
      is_wellformed_type_res (ctx, f.arg.as_raw ())?;
      is_wellformed_type_res (ctx, f.ret.as_raw ())
    },
    lambda_t _ => {
      let res = ctx.add_fresh_type t;
      let new_ctx = res.0;
      let body = res.2;
      is_wellformed_type_res (&new_ctx, &body)
    },
    mu_t m => {
      if !(m.kind.is_type_kind ()) {
        return Result::err "recursive mu type must have kind *";
      }
      let body_ptr = m.body.as_raw ();
      match body_ptr.data {
        var_t v => {
          if v == m.var {
            let err = StringBuilder::mk ctx.reg;
            err.append "non-contractive recursive type: ";
            ir_type_write ['m, 'r] (&err, t);
            return Result::err (err.freeze ());
          }
        },
        _ => ()
      }
      let res = ctx.add_fresh_type t;
      let new_ctx = res.0;
      let body = res.2;
      is_wellformed_type_res (&new_ctx, &body)
    },
    name_t sym => {
      if ctx.contains_alias_sym (&sym) || ctx.contains_const_sym (&sym) || ctx.contains_trait_sym (&sym) {
        return Result::ok ();
      }
      let err = StringBuilder::mk ctx.reg;
      err.append "type \"";
      err.append sym.name;
      err.append "\" is undefined";
      Result::err (err.freeze ())
    },
    struct_t fields => {
      let ids = Vec::mk ctx.reg;
      for f in fields {
        ids.push f.id;
      }
      if has_duplicate_rstrings (&ids) {
        let err = StringBuilder::mk ctx.reg;
        err.append "struct type ";
        ir_type_write ['m, 'r] (&err, t);
        err.append " contains duplicate fields";
        return Result::err (err.freeze ());
      }
      for f in fields {
        is_wellformed_type_res (ctx, f.typ.as_raw ())?;
      }
      Result::ok ()
    },
    tuple_t elems => {
      for elem in elems {
        is_wellformed_type_res (ctx, &elem)?;
      }
      Result::ok ()
    },
    variant_t tags => {
      let ids = Vec::mk ctx.reg;
      for tag in tags {
        ids.push tag.id;
      }
      if has_duplicate_rstrings (&ids) {
        let err = StringBuilder::mk ctx.reg;
        err.append "variant type ";
        ir_type_write ['m, 'r] (&err, t);
        err.append " contains duplicate tags";
        return Result::err (err.freeze ());
      }
      for tag in tags {
        is_wellformed_type_res (ctx, tag.typ.as_raw ())?;
      }
      Result::ok ()
    },
    var_t v => {
      if ctx.contains_type_param (&v) {
        return Result::ok ();
      }
      let err = StringBuilder::mk ctx.reg;
      err.append "\"";
      ir_type_write ['m, 'r] (&err, t);
      err.append "\" is undefined";
      Result::err (err.freeze ())
    }
  }
}

pub fn is_wellformed_type(ctx: &Context 'm 'r, t: &IrType 'm) -> Optional (String 'r) {
  match is_wellformed_type_res (ctx, t) {
    ok _ => Optional::none (),
    err msg => Optional::some msg
  }
}

fn is_wellformed_decl_res(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Result () (String 'r) {
  match d.data {
    alias_decl ad => is_wellformed_type_res (ctx, &(ad.typ)),
    name_decl _ => Result::ok (),
    term_decl td => is_wellformed_type_res (ctx, &(td.typ)),
    trait_decl td => {
      let tp_ids = Vec::mk ctx.reg;
      for tp in td.type_params {
        tp_ids.push tp.var;
      }
      if has_duplicate_rstrings (&tp_ids) {
        let err = StringBuilder::mk ctx.reg;
        err.append "trait \"";
        err.append td.id;
        err.append "\" contains duplicate type parameters";
        return Result::err (err.freeze ());
      }
      let m_ids = Vec::mk ctx.reg;
      for m in td.methods {
        m_ids.push m.id;
      }
      if has_duplicate_rstrings (&m_ids) {
        let err = StringBuilder::mk ctx.reg;
        err.append "trait \"";
        err.append td.id;
        err.append "\" contains duplicate methods";
        return Result::err (err.freeze ());
      }
      let trait_ctx = ctx.enter_scope ();
      trait_ctx <- trait_ctx.add_tvar "Self";
      for tp in td.type_params {
        trait_ctx <- trait_ctx.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
      }
      for m in td.methods {
        let method_ctx = trait_ctx.enter_scope ();
        for tp in m.type_params {
          method_ctx <- method_ctx.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        }
        for a in m.args {
          is_wellformed_type_res (&method_ctx, &(a.typ))?;
        }
        is_wellformed_type_res (&method_ctx, &(m.ret_type))?;
      }
      Result::ok ()
    },
    impl_decl _ => Result::ok ()
  }
}

pub fn is_wellformed_decl(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Optional (String 'r) {
  match is_wellformed_decl_res (ctx, d) {
    ok _ => Optional::none (),
    err msg => Optional::some msg
  }
}
}
