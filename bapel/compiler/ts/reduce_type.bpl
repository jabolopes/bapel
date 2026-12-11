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
      let fun = reduce_whnf (ctx, a.fun.as_raw ());
      match fun.data {
        lambda_t l => {
          let sub = IrType::substitute_var (l.body.as_raw (), ctx.mod_reg, l.var.view (), a.arg.as_raw ());
          reduce_whnf (ctx, &sub)
        },
        _ => IrType::new_app (ctx.mod_reg, fun, *(a.arg.as_raw ()))
      }
    },
    name_t name => {
      let opt_a = ctx.lookup_alias (&name);
      if opt_a.has_value () {
        let ad = opt_a.get_value ();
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
      let unfolded = IrType::substitute_var (m.body.as_raw (), mod_reg, m.var.view (), typ);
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
      let res = ctx.add_fresh_type typ;
      let new_ctx = res.0;
      tvars.push res.1;
      let body = res.2;
      predicate_impl (&new_ctx, &body, tvars)
    },
    lambda_t _ => {
      let res = ctx.add_fresh_type typ;
      let new_ctx = res.0;
      tvars.push res.1;
      let body = res.2;
      predicate_impl (&new_ctx, &body, tvars)
    },
    mu_t _ => {
      let res = ctx.add_fresh_type typ;
      let new_ctx = res.0;
      let tp = res.1;
      let body = res.2;
      let pr = predicate_impl (&new_ctx, &body, tvars);
      (IrType::new_mu (ctx.mod_reg, tp.var, tp.kind, pr.0), *ctx)
    },
    app_t a => {
      let r1 = predicate_impl (ctx, a.fun.as_raw (), tvars);
      let c1 = r1.1;
      let r2 = predicate_impl (&c1, a.arg.as_raw (), tvars);
      (IrType::new_app (ctx.mod_reg, r1.0, r2.0), r2.1)
    },
    array_t arr => {
      let r = predicate_impl (ctx, arr.elem.as_raw (), tvars);
      (IrType::new_array (ctx.mod_reg, r.0, arr.size), r.1)
    },
    fun_t f => {
      let r1 = predicate_impl (ctx, f.arg.as_raw (), tvars);
      let c1 = r1.1;
      let r2 = predicate_impl (&c1, f.ret.as_raw (), tvars);
      (IrType::new_fun (ctx.mod_reg, r1.0, r2.0), r2.1)
    },
    struct_t fields => {
      let nf = Vec::mk ['m, NamedType 'm (IrType 'm)] ctx.mod_reg;
      let cur_ctx = *ctx;
      let n = fields.size ();
      let i = 0;
      for i < n {
        let f = fields.get i;
        let r = predicate_impl (&cur_ctx, f.typ.as_raw (), tvars);
        cur_ctx <- r.1;
        nf.push (struct { id = f.id, typ = ctx.mod_reg.alloc r.0 });
        i <- i + 1;
      }
      (IrType::new_struct nf, cur_ctx)
    },
    tuple_t elems => {
      let ne = Vec::mk ['m, IrType 'm] ctx.mod_reg;
      let cur_ctx = *ctx;
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        let r = predicate_impl (&cur_ctx, &e, tvars);
        cur_ctx <- r.1;
        ne.push r.0;
        i <- i + 1;
      }
      (IrType::new_tuple ne, cur_ctx)
    },
    variant_t tags => {
      let nt = Vec::mk ['m, NamedType 'm (IrType 'm)] ctx.mod_reg;
      let cur_ctx = *ctx;
      let n = tags.size ();
      let i = 0;
      for i < n {
        let tag = tags.get i;
        let r = predicate_impl (&cur_ctx, tag.typ.as_raw (), tvars);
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
  let tvars = Vec::mk ['r, TypeParam 'm (IrType 'm)] ctx.reg;
  let res = predicate_impl (ctx, typ, &tvars);
  let out = res.0;
  out.pos <- typ.pos;
  let n = tvars.size ();
  let i = n - 1;
  for i >= 0 {
    let tp = tvars.get i;
    out <- IrType::new_forall (ctx.mod_reg, tp, out);
    i <- i - 1;
  }
  out
}

pub fn reduce_and_predicate_type(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  let red = reduce_whnf (ctx, typ);
  let pred = predicate_type (ctx, &red);
  unfold_mu_type (ctx.mod_reg, &pred)
}
}
