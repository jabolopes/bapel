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
    let i = 0;
    for i < n {
      let si = ids.get i;
      let j = i + 1;
      for j < n {
        if si == ids.get j {
          return true;
        }
        j <- j + 1;
      }
      i <- i + 1;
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
      let n = fields.size ();
      let i = 0;
      for i < n {
        let f = fields.get i;
        ids.push f.id;
        i <- i + 1;
      }
      if has_duplicate_rstrings (&ids) {
        let err = StringBuilder::mk ctx.reg;
        err.append "struct type ";
        ir_type_write ['m, 'r] (&err, t);
        err.append " contains duplicate fields";
        return Result::err (err.freeze ());
      }
      let j = 0;
      for j < n {
        let f = fields.get j;
        is_wellformed_type_res (ctx, f.typ.as_raw ())?;
        j <- j + 1;
      }
      Result::ok ()
    },
    tuple_t elems => {
      let n = elems.size ();
      let i = 0;
      for i < n {
        let elem = elems.get i;
        is_wellformed_type_res (ctx, &elem)?;
        i <- i + 1;
      }
      Result::ok ()
    },
    variant_t tags => {
      let ids = Vec::mk ctx.reg;
      let n = tags.size ();
      let i = 0;
      for i < n {
        let tag = tags.get i;
        ids.push tag.id;
        i <- i + 1;
      }
      if has_duplicate_rstrings (&ids) {
        let err = StringBuilder::mk ctx.reg;
        err.append "variant type ";
        ir_type_write ['m, 'r] (&err, t);
        err.append " contains duplicate tags";
        return Result::err (err.freeze ());
      }
      let j = 0;
      for j < n {
        let tag = tags.get j;
        is_wellformed_type_res (ctx, tag.typ.as_raw ())?;
        j <- j + 1;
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
      let tn = td.type_params.size ();
      let ti = 0;
      for ti < tn {
        let tp = td.type_params.get ti;
        tp_ids.push tp.var;
        ti <- ti + 1;
      }
      if has_duplicate_rstrings (&tp_ids) {
        let err = StringBuilder::mk ctx.reg;
        err.append "trait \"";
        err.append td.id;
        err.append "\" contains duplicate type parameters";
        return Result::err (err.freeze ());
      }
      let m_ids = Vec::mk ctx.reg;
      let mn = td.methods.size ();
      let mi = 0;
      for mi < mn {
        let m = td.methods.get mi;
        m_ids.push m.id;
        mi <- mi + 1;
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
      let ti2 = 0;
      for ti2 < tn {
        let tp = td.type_params.get ti2;
        trait_ctx <- trait_ctx.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        ti2 <- ti2 + 1;
      }
      let mi2 = 0;
      for mi2 < mn {
        let m = td.methods.get mi2;
        let an = m.args.size ();
        let ai = 0;
        for ai < an {
          let a = m.args.get ai;
          is_wellformed_type_res (&trait_ctx, &(a.typ))?;
          ai <- ai + 1;
        }
        is_wellformed_type_res (&trait_ctx, &(m.ret_type))?;
        mi2 <- mi2 + 1;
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
