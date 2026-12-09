implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn has_duplicate_strings(ids: &Vector String) -> bool {
  let seen: Set String = Set::mk [String] ();
  let n: i64 = ids.size ();
  let i: i64 = 0;
  let dup: bool = false;
  for i < n && !dup {
    let s: String = ids.get i;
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

scope ['m: Region, 'r: Region] {
fn is_wellformed_type_res(ctx: &Context 'm 'r, t: &IrType 'm) -> Result () String {
  match t.data {
    app_t a => {
      is_wellformed_type_res (ctx, a.fun.as_raw ())?;
      is_wellformed_type_res (ctx, a.arg.as_raw ())
    },
    array_t arr => is_wellformed_type_res (ctx, arr.elem.as_raw ()),
    exist_var_t _ => Result::ok [(), String] (),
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
        return Result::err [(), String] (String::from_view "recursive mu type must have kind *");
      }
      let body_ptr: &IrType 'm = m.body.as_raw ();
      match body_ptr.data {
        var_t v => {
          if v == m.var {
            let err: String = String::from_view "non-contractive recursive type: ";
            let ts: String = t.to_string ();
            err.append (ts.view ());
            return Result::err [(), String] err;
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
        return Result::ok [(), String] ();
      }
      let err: String = String::from_view "type \"";
      err.append (name.view ());
      err.append "\" is undefined";
      Result::err [(), String] err
    },
    struct_t fields => {
      let ids: Vector String = Vector::mk [String] ();
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        ids.push_back f.id;
        i <- i + 1;
      }
      if has_duplicate_strings (&ids) {
        let err: String = String::from_view "struct type ";
        let ts: String = t.to_string ();
        err.append (ts.view ());
        err.append " contains duplicate fields";
        return Result::err [(), String] err;
      }
      let j: i64 = 0;
      for j < n {
        let f: NamedType 'm (IrType 'm) = fields.get j;
        is_wellformed_type_res (ctx, f.typ.as_raw ())?;
        j <- j + 1;
      }
      Result::ok [(), String] ()
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let elem: IrType 'm = elems.get i;
        is_wellformed_type_res (ctx, &elem)?;
        i <- i + 1;
      }
      Result::ok [(), String] ()
    },
    variant_t tags => {
      let ids: Vector String = Vector::mk [String] ();
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        ids.push_back tag.id;
        i <- i + 1;
      }
      if has_duplicate_strings (&ids) {
        let err: String = String::from_view "variant type ";
        let ts: String = t.to_string ();
        err.append (ts.view ());
        err.append " contains duplicate tags";
        return Result::err [(), String] err;
      }
      let j: i64 = 0;
      for j < n {
        let tag: NamedType 'm (IrType 'm) = tags.get j;
        is_wellformed_type_res (ctx, tag.typ.as_raw ())?;
        j <- j + 1;
      }
      Result::ok [(), String] ()
    },
    var_t v => {
      if ctx.contains_type_param (&v) {
        return Result::ok [(), String] ();
      }
      let err: String = String::from_view "\"";
      let ts: String = t.to_string ();
      err.append (ts.view ());
      err.append "\" is undefined";
      Result::err [(), String] err
    }
  }
}

pub fn is_wellformed_type(ctx: &Context 'm 'r, t: &IrType 'm) -> Optional String {
  match is_wellformed_type_res (ctx, t) {
    ok _ => Optional::none [String] (),
    err msg => Optional::make_optional [String] msg
  }
}

fn is_wellformed_decl_res(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Result () String {
  match d.data {
    alias_decl ad => is_wellformed_type_res (ctx, &(ad.typ)),
    name_decl _ => Result::ok [(), String] (),
    term_decl td => is_wellformed_type_res (ctx, &(td.typ)),
    trait_decl td => {
      let tp_ids: Vector String = Vector::mk [String] ();
      let tn: i64 = td.type_params.size ();
      let ti: i64 = 0;
      for ti < tn {
        let tp: TypeParam 'm (IrType 'm) = td.type_params.get ti;
        tp_ids.push_back tp.var;
        ti <- ti + 1;
      }
      if has_duplicate_strings (&tp_ids) {
        let err: String = String::from_view "trait \"";
        err.append (td.id.view ());
        err.append "\" contains duplicate type parameters";
        return Result::err [(), String] err;
      }
      let m_ids: Vector String = Vector::mk [String] ();
      let mn: i64 = td.methods.size ();
      let mi: i64 = 0;
      for mi < mn {
        let m: IrSignature 'm = td.methods.get mi;
        m_ids.push_back m.id;
        mi <- mi + 1;
      }
      if has_duplicate_strings (&m_ids) {
        let err: String = String::from_view "trait \"";
        err.append (td.id.view ());
        err.append "\" contains duplicate methods";
        return Result::err [(), String] err;
      }
      let trait_ctx: Context 'm 'r = ctx.enter_scope ();
      trait_ctx <- trait_ctx.add_tvar (String::from_view "Self");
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
      Result::ok [(), String] ()
    },
    impl_decl _ => Result::ok [(), String] ()
  }
}

pub fn is_wellformed_decl(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Optional String {
  match is_wellformed_decl_res (ctx, d) {
    ok _ => Optional::none [String] (),
    err msg => Optional::make_optional [String] msg
  }
}
}
