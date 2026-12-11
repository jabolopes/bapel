implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn has_duplicate_rstrings ['m: Region, 'r: Region](ids: &Vec 'r (String 'm)) -> bool {
  region tmp : Global {
    let seen: Set tmp (String 'm) = Set::mk [tmp, String 'm] tmp;
    let n: i64 = ids.size ();
    let i: i64 = 0;
    let dup: bool = false;
    for i < n && !dup {
      let s: String 'm = ids.get i;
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
    exist_var_t _ => Result::ok [(), String 'r] (),
    forall_t _ => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type t;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      is_wellformed_type_res (&new_ctx, &body)
    },
    fun_t f => {
      is_wellformed_type_res (ctx, f.arg.as_raw ())?;
      is_wellformed_type_res (ctx, f.ret.as_raw ())
    },
    lambda_t _ => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type t;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      is_wellformed_type_res (&new_ctx, &body)
    },
    mu_t m => {
      if !(m.kind.is_type_kind ()) {
        return Result::err [(), String 'r] (String::from_view (ctx.reg, "recursive mu type must have kind *"));
      }
      let body_ptr: &IrType 'm = m.body.as_raw ();
      match body_ptr.data {
        var_t v => {
          if v == m.var {
            let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
            err.append "non-contractive recursive type: ";
            ir_type_write ['m, 'r] (&err, t);
            return Result::err [(), String 'r] (err.freeze ());
          }
        },
        _ => ()
      }
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type t;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      is_wellformed_type_res (&new_ctx, &body)
    },
    name_t name => {
      if ctx.contains_alias (&name) || ctx.contains_const (&name) || ctx.contains_trait (&name) {
        return Result::ok [(), String 'r] ();
      }
      let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
      err.append "type \"";
      err.append (name.view ());
      err.append "\" is undefined";
      Result::err [(), String 'r] (err.freeze ())
    },
    struct_t fields => {
      let ids: Vec 'r (String 'm) = Vec::mk ['r, String 'm] ctx.reg;
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        ids.push f.id;
        i <- i + 1;
      }
      if has_duplicate_rstrings (&ids) {
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "struct type ";
        ir_type_write ['m, 'r] (&err, t);
        err.append " contains duplicate fields";
        return Result::err [(), String 'r] (err.freeze ());
      }
      let j: i64 = 0;
      for j < n {
        let f: NamedType 'm (IrType 'm) = fields.get j;
        is_wellformed_type_res (ctx, f.typ.as_raw ())?;
        j <- j + 1;
      }
      Result::ok [(), String 'r] ()
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let elem: IrType 'm = elems.get i;
        is_wellformed_type_res (ctx, &elem)?;
        i <- i + 1;
      }
      Result::ok [(), String 'r] ()
    },
    variant_t tags => {
      let ids: Vec 'r (String 'm) = Vec::mk ['r, String 'm] ctx.reg;
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        ids.push tag.id;
        i <- i + 1;
      }
      if has_duplicate_rstrings (&ids) {
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "variant type ";
        ir_type_write ['m, 'r] (&err, t);
        err.append " contains duplicate tags";
        return Result::err [(), String 'r] (err.freeze ());
      }
      let j: i64 = 0;
      for j < n {
        let tag: NamedType 'm (IrType 'm) = tags.get j;
        is_wellformed_type_res (ctx, tag.typ.as_raw ())?;
        j <- j + 1;
      }
      Result::ok [(), String 'r] ()
    },
    var_t v => {
      if ctx.contains_type_param (&v) {
        return Result::ok [(), String 'r] ();
      }
      let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
      err.append "\"";
      ir_type_write ['m, 'r] (&err, t);
      err.append "\" is undefined";
      Result::err [(), String 'r] (err.freeze ())
    }
  }
}

pub fn is_wellformed_type(ctx: &Context 'm 'r, t: &IrType 'm) -> Optional stl::string {
  match is_wellformed_type_res (ctx, t) {
    ok _ => Optional::none [stl::string] (),
    err msg => Optional::make_optional [stl::string] (stl::string::from_view (msg.view ()))
  }
}

fn is_wellformed_decl_res(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Result () (String 'r) {
  match d.data {
    alias_decl ad => is_wellformed_type_res (ctx, &(ad.typ)),
    name_decl _ => Result::ok [(), String 'r] (),
    term_decl td => is_wellformed_type_res (ctx, &(td.typ)),
    trait_decl td => {
      let tp_ids: Vec 'r (String 'm) = Vec::mk ['r, String 'm] ctx.reg;
      let tn: i64 = td.type_params.size ();
      let ti: i64 = 0;
      for ti < tn {
        let tp: TypeParam 'm (IrType 'm) = td.type_params.get ti;
        tp_ids.push tp.var;
        ti <- ti + 1;
      }
      if has_duplicate_rstrings (&tp_ids) {
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "trait \"";
        err.append (td.id.view ());
        err.append "\" contains duplicate type parameters";
        return Result::err [(), String 'r] (err.freeze ());
      }
      let m_ids: Vec 'r (String 'm) = Vec::mk ['r, String 'm] ctx.reg;
      let mn: i64 = td.methods.size ();
      let mi: i64 = 0;
      for mi < mn {
        let m: IrSignature 'm = td.methods.get mi;
        m_ids.push m.id;
        mi <- mi + 1;
      }
      if has_duplicate_rstrings (&m_ids) {
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "trait \"";
        err.append (td.id.view ());
        err.append "\" contains duplicate methods";
        return Result::err [(), String 'r] (err.freeze ());
      }
      let trait_ctx: Context 'm 'r = ctx.enter_scope ();
      trait_ctx <- trait_ctx.add_tvar (String::from_view (ctx.mod_reg, "Self"));
      let ti2: i64 = 0;
      for ti2 < tn {
        let tp: TypeParam 'm (IrType 'm) = td.type_params.get ti2;
        trait_ctx <- trait_ctx.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        ti2 <- ti2 + 1;
      }
      let mi2: i64 = 0;
      for mi2 < mn {
        let m: IrSignature 'm = td.methods.get mi2;
        let an: i64 = m.args.size ();
        let ai: i64 = 0;
        for ai < an {
          let a: FunctionArg 'm = m.args.get ai;
          is_wellformed_type_res (&trait_ctx, &(a.typ))?;
          ai <- ai + 1;
        }
        is_wellformed_type_res (&trait_ctx, &(m.ret_type))?;
        mi2 <- mi2 + 1;
      }
      Result::ok [(), String 'r] ()
    },
    impl_decl _ => Result::ok [(), String 'r] ()
  }
}

pub fn is_wellformed_decl(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Optional stl::string {
  match is_wellformed_decl_res (ctx, d) {
    ok _ => Optional::none [stl::string] (),
    err msg => Optional::make_optional [stl::string] (stl::string::from_view (msg.view ()))
  }
}
}
