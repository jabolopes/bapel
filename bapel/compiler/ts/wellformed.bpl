implements bapel.compiler.ts

imports {
  bapel.core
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
    }
    i <- i + 1;
  }
  dup
}

pub fn is_wellformed_type(ctx: &Context, t: &IrType) -> Optional String {
  match (*t).data {
    app_t a => {
      let e1: Optional String = is_wellformed_type (ctx, a.fun.get ());
      if e1.has_value () { return e1; }
      is_wellformed_type (ctx, a.arg.get ())
    },
    array_t arr => is_wellformed_type (ctx, arr.elem.get ()),
    exist_var_t _ => Optional::none [String] (),
    forall_t _ => {
      let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_type t;
      let new_ctx: Context = res.0;
      let body: IrType = res.2;
      is_wellformed_type (&new_ctx, &body)
    },
    fun_t f => {
      let e1: Optional String = is_wellformed_type (ctx, f.arg.get ());
      if e1.has_value () { return e1; }
      is_wellformed_type (ctx, f.ret.get ())
    },
    lambda_t _ => {
      let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_type t;
      let new_ctx: Context = res.0;
      let body: IrType = res.2;
      is_wellformed_type (&new_ctx, &body)
    },
    mu_t m => {
      if !(m.kind.is_type_kind ()) {
        return Optional::make_optional [String] (String::from_view "recursive mu type must have kind *");
      }
      let body_ptr: &IrType = m.body.get ();
      match (*body_ptr).data {
        var_t v => {
          if v == m.var {
            let err: String = String::from_view "non-contractive recursive type: ";
            let ts: String = t.to_string ();
            err.append (ts.view ());
            return Optional::make_optional [String] err;
          }
        },
        _ => ()
      }
      let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_type t;
      let new_ctx: Context = res.0;
      let body: IrType = res.2;
      is_wellformed_type (&new_ctx, &body)
    },
    name_t name => {
      if ctx.contains_alias (&name) || ctx.contains_const (&name) || ctx.contains_trait (&name) {
        return Optional::none [String] ();
      }
      let err: String = String::from_view "type \"";
      err.append (name.view ());
      err.append "\" is undefined";
      Optional::make_optional [String] err
    },
    struct_t fields => {
      let ids: Vector String = Vector::mk [String] ();
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType IrType = fields.get i;
        ids.push_back f.id;
        i <- i + 1;
      }
      if has_duplicate_strings (&ids) {
        let err: String = String::from_view "struct type ";
        let ts: String = t.to_string ();
        err.append (ts.view ());
        err.append " contains duplicate fields";
        return Optional::make_optional [String] err;
      }
      let j: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for j < n && !(err.has_value ()) {
        let f: NamedType IrType = fields.get j;
        err <- is_wellformed_type (ctx, f.typ.get ());
        j <- j + 1;
      }
      err
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for i < n && !(err.has_value ()) {
        let elem: IrType = elems.get i;
        err <- is_wellformed_type (ctx, &elem);
        i <- i + 1;
      }
      err
    },
    variant_t tags => {
      let ids: Vector String = Vector::mk [String] ();
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType IrType = tags.get i;
        ids.push_back tag.id;
        i <- i + 1;
      }
      if has_duplicate_strings (&ids) {
        let err: String = String::from_view "variant type ";
        let ts: String = t.to_string ();
        err.append (ts.view ());
        err.append " contains duplicate tags";
        return Optional::make_optional [String] err;
      }
      let j: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for j < n && !(err.has_value ()) {
        let tag: NamedType IrType = tags.get j;
        err <- is_wellformed_type (ctx, tag.typ.get ());
        j <- j + 1;
      }
      err
    },
    var_t v => {
      if ctx.contains_type_param (&v) {
        return Optional::none [String] ();
      }
      let err: String = String::from_view "\"";
      let ts: String = t.to_string ();
      err.append (ts.view ());
      err.append "\" is undefined";
      Optional::make_optional [String] err
    }
  }
}

pub fn is_wellformed_decl(ctx: &Context, d: &IrDecl) -> Optional String {
  match (*d).data {
    alias_decl ad => is_wellformed_type (ctx, &(ad.typ)),
    name_decl _ => Optional::none [String] (),
    term_decl td => is_wellformed_type (ctx, &(td.typ)),
    trait_decl td => {
      let tp_ids: Vector String = Vector::mk [String] ();
      let tn: i64 = td.type_params.size ();
      let ti: i64 = 0;
      for ti < tn {
        let tp: TypeParam IrType = td.type_params.get ti;
        tp_ids.push_back tp.var;
        ti <- ti + 1;
      }
      if has_duplicate_strings (&tp_ids) {
        let err: String = String::from_view "trait \"";
        err.append (td.id.view ());
        err.append "\" contains duplicate type parameters";
        return Optional::make_optional [String] err;
      }
      let m_ids: Vector String = Vector::mk [String] ();
      let mn: i64 = td.methods.size ();
      let mi: i64 = 0;
      for mi < mn {
        let m: IrSignature = td.methods.get mi;
        m_ids.push_back m.id;
        mi <- mi + 1;
      }
      if has_duplicate_strings (&m_ids) {
        let err: String = String::from_view "trait \"";
        err.append (td.id.view ());
        err.append "\" contains duplicate methods";
        return Optional::make_optional [String] err;
      }
      let trait_ctx: Context = ctx.enter_scope ();
      trait_ctx <- trait_ctx.add_tvar (String::from_view "Self");
      let ti2: i64 = 0;
      for ti2 < tn {
        let tp: TypeParam IrType = td.type_params.get ti2;
        trait_ctx <- trait_ctx.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        ti2 <- ti2 + 1;
      }
      let mi2: i64 = 0;
      let err: Optional String = Optional::none [String] ();
      for mi2 < mn && !(err.has_value ()) {
        let m: IrSignature = td.methods.get mi2;
        let an: i64 = m.args.size ();
        let ai: i64 = 0;
        for ai < an && !(err.has_value ()) {
          let a: FunctionArg = m.args.get ai;
          err <- is_wellformed_type (&trait_ctx, &(a.typ));
          ai <- ai + 1;
        }
        if !(err.has_value ()) {
          err <- is_wellformed_type (&trait_ctx, &(m.ret_type));
        }
        mi2 <- mi2 + 1;
      }
      err
    },
    impl_decl _ => Optional::none [String] ()
  }
}
