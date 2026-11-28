implements bapel.compiler.ts

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

pub fn reduce_whnf(ctx: &Context, typ: &IrType) -> IrType {
  match (*typ).data {
    app_t a => {
      let fun: IrType = reduce_whnf (ctx, a.fun.get ());
      match fun.data {
        lambda_t l => {
          let sub: IrType = IrType::substitute_var (l.body.get (), &(l.var), a.arg.get ());
          reduce_whnf (ctx, &sub)
        },
        _ => IrType::new_app (fun, *(a.arg.get ()))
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

pub fn unfold_mu_type(typ: &IrType) -> IrType {
  match (*typ).data {
    mu_t m => {
      let unfolded: IrType = IrType::substitute_var (m.body.get (), &(m.var), typ);
      set unfolded { pos = (*typ).pos }
    },
    _ => *typ
  }
}
