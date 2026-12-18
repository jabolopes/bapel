implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}


type VarSubst ['m: Region] = struct {
  var: String 'm,
  val: IrType 'm
}

fn apply_substs ['m: Region, 'r: Region](
  mod_reg: RegionHandle 'm,
  typ: &IrType 'm,
  substs: &Vec 'r (VarSubst 'm)
) -> IrType 'm {
  let out = *typ;
  let n = substs.size ();
  let i = 0;
  for i < n {
    let s = substs.get i;
    out <- IrType::substitute_var (&out, mod_reg, s.var, &(s.val));
    i <- i + 1;
  }
  out
}

scope ['m: Region, 'r: Region] {
pub fn reduce_whnf(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  match typ.data {
    app_t a => {
      let fun = reduce_whnf (ctx, a.fun.as_raw ());
      match fun.data {
        lambda_t l => {
          let sub = IrType::substitute_var (l.body.as_raw (), ctx.mod_reg, l.var, a.arg.as_raw ());
          reduce_whnf (ctx, &sub)
        },
        _ => IrType::new_app (ctx.mod_reg, fun, a.arg.get ())
      }
    },
    name_t sym => {
      match ctx.lookup_alias_sym (&sym) {
        some ad => reduce_whnf (ctx, &(ad.typ)),
        none _ => *typ
      }
    },
    _ => *typ
  }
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
      let nf = Vec::mk ctx.mod_reg;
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
      let ne = Vec::mk ctx.mod_reg;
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
      let nt = Vec::mk ctx.mod_reg;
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
  let tvars = Vec::mk ctx.reg;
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

pub fn resolve_head_unfolded(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  let red = reduce_whnf (ctx, typ);
  red.unfold_mu ctx.mod_reg
}

// Peels aliases, type applications, and mu binders down to the head structural type
// WITHOUT substituting type arguments into the whole body; instead records (var -> arg)
// substitutions in `substs` so callers can substitute ONLY into the single field/tag they need.
fn peel_to_head(
  ctx: &Context 'm 'r,
  typ: &IrType 'm,
  substs: &Vec 'r (VarSubst 'm)
) -> IrType 'm {
  let cur = *typ;
  let alias_self = Optional::none ();
  let args = Vec::mk ctx.reg;
  for {
    match cur.data {
      app_t a => {
        args.push (a.arg.get ());
        cur <- a.fun.get ();
      },
      name_t sym => {
        match ctx.lookup_alias_sym (&sym) {
          some ad => {
            match alias_self {
              none _ => { alias_self <- Optional::some (*typ); },
              some _ => ()
            }
            cur <- ad.typ;
          },
          none _ => { break; }
        }
      },
      lambda_t l => {
        let an = args.size ();
        if an > 0 {
          let arg_val = args.get (an - 1);
          args.pop_back ();
          let resolved_arg = apply_substs (ctx.mod_reg, &arg_val, substs);
          substs.push (struct { var = l.var, val = resolved_arg });
          cur <- l.body.get ();
        } else {
          break;
        }
      },
      mu_t m => {
        let mu_val = match alias_self {
          some at => at,
          none _ => apply_substs (ctx.mod_reg, &cur, substs)
        };
        substs.push (struct { var = m.var, val = mu_val });
        cur <- m.body.get ();
      },
      _ => { break; }
    }
  }
  cur
}

pub fn lookup_field_type(ctx: &Context 'm 'r, typ: &IrType 'm, label: &String 'm) -> Optional (IrType 'm) {
  let substs = Vec::mk ctx.reg;
  let head = peel_to_head (ctx, typ, &substs);
  match head.lookup_projection_field label {
    some ft => Optional::some (apply_substs (ctx.mod_reg, &ft, &substs)),
    none _ => Optional::none ()
  }
}

pub fn lookup_variant_tag_type(ctx: &Context 'm 'r, typ: &IrType 'm, tag_name: &String 'm) -> (i64, IrType 'm) {
  let substs = Vec::mk ctx.reg;
  let head = peel_to_head (ctx, typ, &substs);
  match head.data {
    variant_t tags => {
      let tn = tags.size ();
      let ti = 0;
      for ti < tn {
        let tag = tags.get ti;
        if tag.id == *tag_name {
          let tt = tag.typ.get ();
          return (ti, apply_substs (ctx.mod_reg, &tt, &substs));
        }
        ti <- ti + 1;
      }
      (0 - 1, IrType::new_unit ())
    },
    _ => (0 - 2, IrType::new_unit ())
  }
}
}
