implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


scope ['m: Region, 'r: Region] {
pub fn reduce_whnf(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  match typ.data {
    app_t a => {
      let fun: IrType 'm = reduce_whnf (ctx, a.fun.as_raw ());
      match fun.data {
        lambda_t l => {
          let lv: stl::string = stl::string::from_view (l.var.view ());
          let sub: IrType 'm = IrType::substitute_var (l.body.as_raw (), ctx.mod_reg, &lv, a.arg.as_raw ());
          reduce_whnf (ctx, &sub)
        },
        _ => IrType::new_app (ctx.mod_reg, fun, *(a.arg.as_raw ()))
      }
    },
    name_t name => {
      let ns: stl::string = stl::string::from_view (name.view ());
      let opt_a: Optional (AliasBindData 'm) = ctx.lookup_alias (&ns);
      if opt_a.has_value () {
        let ad: AliasBindData 'm = opt_a.get_value ();
        return reduce_whnf (ctx, &(ad.typ));
      }
      *typ
    },
    _ => *typ
  }
}

}

pub fn unfold_mu_type ['m: Region](mod_reg: RegionHandle 'm, typ: &IrType 'm) -> IrType 'm {
  match typ.data {
    mu_t m => {
      let mv: stl::string = stl::string::from_view (m.var.view ());
      let unfolded: IrType 'm = IrType::substitute_var (m.body.as_raw (), mod_reg, &mv, typ);
      unfolded.pos <- typ.pos;
      unfolded
    },
    _ => *typ
  }
}

scope ['m: Region, 'r: Region] {
fn predicate_impl(
  ctx: &Context 'm 'r,
  typ: &IrType 'm,
  tvars: &Vec 'r (TypeParam 'm (IrType 'm))
) -> (IrType 'm, Context 'm 'r) {
  match typ.data {
    forall_t _ => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      tvars.push res.1;
      let body: IrType 'm = res.2;
      predicate_impl (&new_ctx, &body, tvars)
    },
    lambda_t _ => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      tvars.push res.1;
      let body: IrType 'm = res.2;
      predicate_impl (&new_ctx, &body, tvars)
    },
    mu_t _ => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      let tp: TypeParam 'm (IrType 'm) = res.1;
      let body: IrType 'm = res.2;
      let pr: (IrType 'm, Context 'm 'r) = predicate_impl (&new_ctx, &body, tvars);
      (IrType::new_mu (ctx.mod_reg, tp.var, tp.kind, pr.0), *ctx)
    },
    app_t a => {
      let r1: (IrType 'm, Context 'm 'r) = predicate_impl (ctx, a.fun.as_raw (), tvars);
      let c1: Context 'm 'r = r1.1;
      let r2: (IrType 'm, Context 'm 'r) = predicate_impl (&c1, a.arg.as_raw (), tvars);
      (IrType::new_app (ctx.mod_reg, r1.0, r2.0), r2.1)
    },
    array_t arr => {
      let r: (IrType 'm, Context 'm 'r) = predicate_impl (ctx, arr.elem.as_raw (), tvars);
      (IrType::new_array (ctx.mod_reg, r.0, arr.size), r.1)
    },
    fun_t f => {
      let r1: (IrType 'm, Context 'm 'r) = predicate_impl (ctx, f.arg.as_raw (), tvars);
      let c1: Context 'm 'r = r1.1;
      let r2: (IrType 'm, Context 'm 'r) = predicate_impl (&c1, f.ret.as_raw (), tvars);
      (IrType::new_fun (ctx.mod_reg, r1.0, r2.0), r2.1)
    },
    struct_t fields => {
      let nf: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] ctx.mod_reg;
      let cur_ctx: Context 'm 'r = *ctx;
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        let r: (IrType 'm, Context 'm 'r) = predicate_impl (&cur_ctx, f.typ.as_raw (), tvars);
        cur_ctx <- r.1;
        nf.push (struct { id = f.id, typ = ctx.mod_reg.alloc r.0 });
        i <- i + 1;
      }
      (IrType::new_struct nf, cur_ctx)
    },
    tuple_t elems => {
      let ne: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] ctx.mod_reg;
      let cur_ctx: Context 'm 'r = *ctx;
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        let r: (IrType 'm, Context 'm 'r) = predicate_impl (&cur_ctx, &e, tvars);
        cur_ctx <- r.1;
        ne.push r.0;
        i <- i + 1;
      }
      (IrType::new_tuple ne, cur_ctx)
    },
    variant_t tags => {
      let nt: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] ctx.mod_reg;
      let cur_ctx: Context 'm 'r = *ctx;
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        let r: (IrType 'm, Context 'm 'r) = predicate_impl (&cur_ctx, tag.typ.as_raw (), tvars);
        cur_ctx <- r.1;
        nt.push (struct { id = tag.id, typ = ctx.mod_reg.alloc r.0 });
        i <- i + 1;
      }
      (IrType::new_variant nt, cur_ctx)
    },
    _ => (*typ, *ctx)
  }
}

pub fn predicate_type(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  let tvars: Vec 'r (TypeParam 'm (IrType 'm)) = Vec::mk ['r, TypeParam 'm (IrType 'm)] ctx.reg;
  let res: (IrType 'm, Context 'm 'r) = predicate_impl (ctx, typ, &tvars);
  let out: IrType 'm = res.0;
  out.pos <- typ.pos;
  let n: i64 = tvars.size ();
  let i: i64 = n - 1;
  for i >= 0 {
    let tp: TypeParam 'm (IrType 'm) = tvars.get i;
    out <- IrType::new_forall (ctx.mod_reg, tp, out);
    i <- i - 1;
  }
  out
}

pub fn reduce_and_predicate_type(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  let red: IrType 'm = reduce_whnf (ctx, typ);
  let pred: IrType 'm = predicate_type (ctx, &red);
  unfold_mu_type (ctx.mod_reg, &pred)
}
}
