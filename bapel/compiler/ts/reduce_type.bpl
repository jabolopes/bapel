implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}


scope ['m: Region] {
type VarSubst = struct {
  var: String 'm,
  val: IrType 'm
}
}

fn apply_substs ['m: Region, 'r: Region](
  mod_reg: RegionHandle 'm,
  typ: &IrType 'm,
  substs: &Vec 'r (VarSubst 'm)
) -> IrType 'm {
  let out = *typ;
  for s in substs {
    out <- IrType.substitute_var (&out, mod_reg, s.var, &s.val);
  }
  out
}

scope ['m: Region, 'r: Region] {
fn reduce_whnf(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  match typ.data {
    app_t a => {
      let fun = reduce_whnf (ctx, a.fun.as_raw ());
      match fun.data {
        lambda_t l => {
          let sub = IrType.substitute_var (l.body.as_raw (), ctx.mod_reg, l.var, a.arg.as_raw ());
          reduce_whnf (ctx, &sub)
        },
        _ => IrType.new_app (ctx.mod_reg, fun, a.arg.get ())
      }
    },
    name_t sym => {
      match ctx.lookup_alias_sym &sym {
        some ad => reduce_whnf (ctx, &ad.typ),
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
      let (new_ctx, tp, body) = ctx.add_fresh_type typ;
      tvars.push tp;
      predicate_impl (&new_ctx, &body, tvars)
    },
    lambda_t _ => {
      let (new_ctx, tp, body) = ctx.add_fresh_type typ;
      tvars.push tp;
      predicate_impl (&new_ctx, &body, tvars)
    },
    mu_t _ => {
      let (new_ctx, tp, body) = ctx.add_fresh_type typ;
      let (pr_ty, _) = predicate_impl (&new_ctx, &body, tvars);
      (IrType.new_mu (ctx.mod_reg, tp.var, tp.kind, pr_ty), *ctx)
    },
    app_t a => {
      let (t1, c1) = predicate_impl (ctx, a.fun.as_raw (), tvars);
      let (t2, c2) = predicate_impl (&c1, a.arg.as_raw (), tvars);
      (IrType.new_app (ctx.mod_reg, t1, t2), c2)
    },
    array_t arr => {
      let (t1, c1) = predicate_impl (ctx, arr.elem.as_raw (), tvars);
      (IrType.new_array (ctx.mod_reg, t1, arr.size), c1)
    },
    fun_t f => {
      let t1 = predicate_type (ctx, f.arg.as_raw ());
      let (t2, c2) = predicate_impl (ctx, f.ret.as_raw (), tvars);
      (IrType.new_fun (ctx.mod_reg, t1, t2), c2)
    },
    struct_t fields => {
      let nf = Vec.mk ctx.mod_reg;
      let cur_ctx = *ctx;
      for f in fields {
        let (ft, next_ctx) = predicate_impl (&cur_ctx, f.typ.as_raw (), tvars);
        cur_ctx <- next_ctx;
        nf.push (struct { id = f.id, typ = ctx.mod_reg.alloc ft });
      }
      (IrType.new_struct nf, cur_ctx)
    },
    tuple_t elems => {
      let ne = Vec.mk ctx.mod_reg;
      for e in elems {
        ne.push (predicate_type (ctx, &e));
      }
      (IrType.new_tuple ne, *ctx)
    },
    variant_t tags => {
      let nt = Vec.mk ctx.mod_reg;
      let cur_ctx = *ctx;
      for tag in tags {
        let (tt, next_ctx) = predicate_impl (&cur_ctx, tag.typ.as_raw (), tvars);
        cur_ctx <- next_ctx;
        nt.push (struct { id = tag.id, typ = ctx.mod_reg.alloc tt });
      }
      (IrType.new_variant nt, cur_ctx)
    },
    _ => (*typ, *ctx)
  }
}

fn type_has_forall(typ: &IrType 'm) -> bool {
  match typ.data {
    forall_t _ => true,
    lambda_t _ => true,
    app_t a => type_has_forall ['m, 'r] (a.fun.as_raw ()) || type_has_forall ['m, 'r] (a.arg.as_raw ()),
    fun_t f => type_has_forall ['m, 'r] (f.arg.as_raw ()) || type_has_forall ['m, 'r] (f.ret.as_raw ()),
    tuple_t elems => {
      for e in elems {
        if type_has_forall ['m, 'r] &e { return true; }
      }
      false
    },
    array_t arr => type_has_forall ['m, 'r] (arr.elem.as_raw ()),
    mu_t m => type_has_forall ['m, 'r] (m.body.as_raw ()),
    struct_t fields => {
      for f in fields {
        if type_has_forall ['m, 'r] (f.typ.as_raw ()) { return true; }
      }
      false
    },
    variant_t tags => {
      for t in tags {
        if type_has_forall ['m, 'r] (t.typ.as_raw ()) { return true; }
      }
      false
    },
    _ => false
  }
}

fn predicate_type(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  if !(type_has_forall ['m, 'r] typ) {
    return *typ;
  }
  let tvars = Vec.mk ctx.reg;
  let (out, _) = predicate_impl (ctx, typ, &tvars);
  out.pos <- typ.pos;
  let n = tvars.size ();
  let i = n - 1;
  for i >= 0 {
    let tp = tvars.get i;
    out <- IrType.new_forall (ctx.mod_reg, tp, out);
    i <- i - 1;
  }
  out
}

fn resolve_head_unfolded(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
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
  let alias_self = Optional.none ();
  let args = Vec.mk ctx.reg;
  for {
    match cur.data {
      app_t a => {
        args.push (a.arg.get ());
        cur <- a.fun.get ();
      },
      name_t sym => {
        match ctx.lookup_alias_sym &sym {
          some ad => {
            if alias_self is none {
              alias_self <- Optional.some (*typ);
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

fn lookup_field_type(ctx: &Context 'm 'r, typ: &IrType 'm, label: &String 'm) -> Optional (IrType 'm) {
  let substs = Vec.mk ctx.reg;
  let head = peel_to_head (ctx, typ, &substs);
  match head.lookup_projection_field label {
    some ft => Optional.some (apply_substs (ctx.mod_reg, &ft, &substs)),
    none _ => Optional.none ()
  }
}

fn lookup_variant_tag_type(ctx: &Context 'm 'r, typ: &IrType 'm, tag_name: &String 'm) -> (i64, IrType 'm) {
  let substs = Vec.mk ctx.reg;
  let head = peel_to_head (ctx, typ, &substs);
  match head.data {
    variant_t tags => {
      let tn = tags.size ();
      for ti in Range.mk (0, tn) {
        let tag = tags.get ti;
        if tag.id == *tag_name {
          let tt = tag.typ.get ();
          return (ti, apply_substs (ctx.mod_reg, &tt, &substs));
        }
      }
      (0 - 1, IrType.new_unit ())
    },
    _ => (0 - 2, IrType.new_unit ())
  }
}
}
