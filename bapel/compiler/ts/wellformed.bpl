implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn has_duplicate_strings ['r: Region](ids: &Vec 'r stl::string) -> bool {
  region tmp : Global {
    let seen: Set tmp stl::string = Set::mk [tmp, stl::string] tmp;
    let n: i64 = ids.size ();
    let i: i64 = 0;
    let dup: bool = false;
    for i < n && !dup {
      let s: stl::string = ids.get i;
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
fn is_wellformed_type_res(ctx: &Context 'm 'r, t: &IrType 'm) -> Result () stl::string {
  match t.data {
    app_t a => {
      is_wellformed_type_res (ctx, a.fun.as_raw ())?;
      is_wellformed_type_res (ctx, a.arg.as_raw ())
    },
    array_t arr => is_wellformed_type_res (ctx, arr.elem.as_raw ()),
    exist_var_t _ => Result::ok [(), stl::string] (),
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
        return Result::err [(), stl::string] (stl::string::from_view "recursive mu type must have kind *");
      }
      let body_ptr: &IrType 'm = m.body.as_raw ();
      match body_ptr.data {
        var_t v => {
          if v == m.var {
            let err: stl::string = stl::string::from_view "non-contractive recursive type: ";
            let ts: stl::string = t.to_string ();
            err.append (ts.view ());
            return Result::err [(), stl::string] err;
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
      let ns: stl::string = stl::string::from_view (name.view ());
      if ctx.contains_alias (&ns) || ctx.contains_const (&ns) || ctx.contains_trait (&ns) {
        return Result::ok [(), stl::string] ();
      }
      let err: stl::string = stl::string::from_view "type \"";
      err.append (name.view ());
      err.append "\" is undefined";
      Result::err [(), stl::string] err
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
        let err: stl::string = stl::string::from_view "struct type ";
        let ts: stl::string = t.to_string ();
        err.append (ts.view ());
        err.append " contains duplicate fields";
        return Result::err [(), stl::string] err;
      }
      let j: i64 = 0;
      for j < n {
        let f: NamedType 'm (IrType 'm) = fields.get j;
        is_wellformed_type_res (ctx, f.typ.as_raw ())?;
        j <- j + 1;
      }
      Result::ok [(), stl::string] ()
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let elem: IrType 'm = elems.get i;
        is_wellformed_type_res (ctx, &elem)?;
        i <- i + 1;
      }
      Result::ok [(), stl::string] ()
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
        let err: stl::string = stl::string::from_view "variant type ";
        let ts: stl::string = t.to_string ();
        err.append (ts.view ());
        err.append " contains duplicate tags";
        return Result::err [(), stl::string] err;
      }
      let j: i64 = 0;
      for j < n {
        let tag: NamedType 'm (IrType 'm) = tags.get j;
        is_wellformed_type_res (ctx, tag.typ.as_raw ())?;
        j <- j + 1;
      }
      Result::ok [(), stl::string] ()
    },
    var_t v => {
      let vs: stl::string = stl::string::from_view (v.view ());
      if ctx.contains_type_param (&vs) {
        return Result::ok [(), stl::string] ();
      }
      let err: stl::string = stl::string::from_view "\"";
      let ts: stl::string = t.to_string ();
      err.append (ts.view ());
      err.append "\" is undefined";
      Result::err [(), stl::string] err
    }
  }
}

pub fn is_wellformed_type(ctx: &Context 'm 'r, t: &IrType 'm) -> Optional stl::string {
  match is_wellformed_type_res (ctx, t) {
    ok _ => Optional::none [stl::string] (),
    err msg => Optional::make_optional [stl::string] msg
  }
}

fn is_wellformed_decl_res(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Result () stl::string {
  match d.data {
    alias_decl ad => is_wellformed_type_res (ctx, &(ad.typ)),
    name_decl _ => Result::ok [(), stl::string] (),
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
        let err: stl::string = stl::string::from_view "trait \"";
        err.append (td.id.view ());
        err.append "\" contains duplicate type parameters";
        return Result::err [(), stl::string] err;
      }
      let m_ids: Vec 'r stl::string = Vec::mk ['r, stl::string] ctx.reg;
      let mn: i64 = td.methods.size ();
      let mi: i64 = 0;
      for mi < mn {
        let m: IrSignature 'm = td.methods.get mi;
        m_ids.push m.id;
        mi <- mi + 1;
      }
      if has_duplicate_strings (&m_ids) {
        let err: stl::string = stl::string::from_view "trait \"";
        err.append (td.id.view ());
        err.append "\" contains duplicate methods";
        return Result::err [(), stl::string] err;
      }
      let trait_ctx: Context 'm 'r = ctx.enter_scope ();
      trait_ctx <- trait_ctx.add_tvar (stl::string::from_view "Self");
      let ti2: i64 = 0;
      for ti2 < tn {
        let tp: TypeParam 'm (IrType 'm) = td.type_params.get ti2;
        trait_ctx <- trait_ctx.add_bind_unchecked (Binding::new_type_param (stl::string::from_view (tp.var.view ()), tp.kind, tp.bounds));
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
      Result::ok [(), stl::string] ()
    },
    impl_decl _ => Result::ok [(), stl::string] ()
  }
}

pub fn is_wellformed_decl(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Optional stl::string {
  match is_wellformed_decl_res (ctx, d) {
    ok _ => Optional::none [stl::string] (),
    err msg => Optional::make_optional [stl::string] msg
  }
}
}
