implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


scope ['r: Region] {
pub fn reduce_whnf(ctx: &Context 'r, typ: &IrType) -> IrType {
  match typ.data {
    app_t a => {
      let fun: IrType = reduce_whnf (ctx, a.fun.as_raw ());
      match fun.data {
        lambda_t l => {
          let sub: IrType = IrType::substitute_var (l.body.as_raw (), &(l.var), a.arg.as_raw ());
          reduce_whnf (ctx, &sub)
        },
        _ => IrType::new_app (fun, *(a.arg.as_raw ()))
      }
    },
    name_t name => {
      let opt_a: Optional AliasBindData = ctx.lookup_alias (&name);
      if opt_a.has_value () {
        let ad: AliasBindData = opt_a.get_value ();
        return reduce_whnf (ctx, &(ad.typ));
      }
      *typ
    },
    _ => *typ
  }
}

}

pub fn unfold_mu_type(typ: &IrType) -> IrType {
  match typ.data {
    mu_t m => {
      let unfolded: IrType = IrType::substitute_var (m.body.as_raw (), &(m.var), typ);
      unfolded.pos <- typ.pos;
      unfolded
    },
    _ => *typ
  }
}

scope ['r: Region] {
fn predicate_impl(
  ctx: &Context 'r,
  typ: &IrType,
  tvars: &Vector (TypeParam IrType)
) -> (IrType, Context 'r) {
  match typ.data {
    forall_t _ => {
      let res: (Context 'r, TypeParam IrType, IrType) = ctx.add_fresh_type typ;
      let new_ctx: Context 'r = res.0;
      tvars.push_back res.1;
      let body: IrType = res.2;
      predicate_impl (&new_ctx, &body, tvars)
    },
    lambda_t _ => {
      let res: (Context 'r, TypeParam IrType, IrType) = ctx.add_fresh_type typ;
      let new_ctx: Context 'r = res.0;
      tvars.push_back res.1;
      let body: IrType = res.2;
      predicate_impl (&new_ctx, &body, tvars)
    },
    mu_t _ => {
      let res: (Context 'r, TypeParam IrType, IrType) = ctx.add_fresh_type typ;
      let new_ctx: Context 'r = res.0;
      let tp: TypeParam IrType = res.1;
      let body: IrType = res.2;
      let pr: (IrType, Context 'r) = predicate_impl (&new_ctx, &body, tvars);
      (IrType::new_mu (tp.var, tp.kind, pr.0), *ctx)
    },
    app_t a => {
      let r1: (IrType, Context 'r) = predicate_impl (ctx, a.fun.as_raw (), tvars);
      let c1: Context 'r = r1.1;
      let r2: (IrType, Context 'r) = predicate_impl (&c1, a.arg.as_raw (), tvars);
      (IrType::new_app (r1.0, r2.0), r2.1)
    },
    array_t arr => {
      let r: (IrType, Context 'r) = predicate_impl (ctx, arr.elem.as_raw (), tvars);
      (IrType::new_array (r.0, arr.size), r.1)
    },
    fun_t f => {
      let r1: (IrType, Context 'r) = predicate_impl (ctx, f.arg.as_raw (), tvars);
      let c1: Context 'r = r1.1;
      let r2: (IrType, Context 'r) = predicate_impl (&c1, f.ret.as_raw (), tvars);
      (IrType::new_fun (r1.0, r2.0), r2.1)
    },
    struct_t fields => {
      let nf: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let cur_ctx: Context 'r = *ctx;
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType IrType = fields.get i;
        let r: (IrType, Context 'r) = predicate_impl (&cur_ctx, f.typ.as_raw (), tvars);
        cur_ctx <- r.1;
        nf.push_back (struct { id = f.id, typ = Global::alloc [IrType] r.0 });
        i <- i + 1;
      }
      (IrType::new_struct nf, cur_ctx)
    },
    tuple_t elems => {
      let ne: Vector IrType = Vector::mk [IrType] ();
      let cur_ctx: Context 'r = *ctx;
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType = elems.get i;
        let r: (IrType, Context 'r) = predicate_impl (&cur_ctx, &e, tvars);
        cur_ctx <- r.1;
        ne.push_back r.0;
        i <- i + 1;
      }
      (IrType::new_tuple ne, cur_ctx)
    },
    variant_t tags => {
      let nt: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let cur_ctx: Context 'r = *ctx;
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType IrType = tags.get i;
        let r: (IrType, Context 'r) = predicate_impl (&cur_ctx, tag.typ.as_raw (), tvars);
        cur_ctx <- r.1;
        nt.push_back (struct { id = tag.id, typ = Global::alloc [IrType] r.0 });
        i <- i + 1;
      }
      (IrType::new_variant nt, cur_ctx)
    },
    _ => (*typ, *ctx)
  }
}

pub fn predicate_type(ctx: &Context 'r, typ: &IrType) -> IrType {
  let tvars: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
  let res: (IrType, Context 'r) = predicate_impl (ctx, typ, &tvars);
  let out: IrType = res.0;
  out.pos <- typ.pos;
  let n: i64 = tvars.size ();
  let i: i64 = n - 1;
  for i >= 0 {
    let tp: TypeParam IrType = tvars.get i;
    out <- IrType::new_forall (tp, out);
    i <- i - 1;
  }
  out
}

pub fn reduce_and_predicate_type(ctx: &Context 'r, typ: &IrType) -> IrType {
  let red: IrType = reduce_whnf (ctx, typ);
  let pred: IrType = predicate_type (ctx, &red);
  unfold_mu_type (&pred)
}
}
