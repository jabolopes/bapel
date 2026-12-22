implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}


scope ['m: Region, 'r: Region] {
fn infer_kind_res(ctx: &Context 'm 'r, typ: &IrType 'm) -> Result (IrKind 'm) (String 'r) {
  match typ.data {
    app_t a => {
      let fk = infer_kind_res (ctx, a.fun.as_raw ())?;
      let ak = infer_kind_res (ctx, a.arg.as_raw ())?;
      match fk {
        arrow_kind arr => {
          let lk: IrKind 'm = arr.left.get ();
          if !lk.equals &ak {
            let err = StringBuilder.mk ctx.reg;
            err.append "expected argument in type application (";
            ak.write_bpl &err;
            err.append ") to match function argument (";
            lk.write_bpl &err;
            err.append ")";
            return Result.err (err.freeze ());
          }
          Result.ok (arr.right.get ())
        },
        _ => Result.err "expected arrow kind (∗ -> ∗) in type application"
      }
    },
    array_t _ => Result.ok (IrKind.new_type ()),
    exist_var_t _ => Result.ok (IrKind.new_type ()),
    forall_t fa => {
      let new_ctx = ctx.add_bind_unchecked (Binding.new_type_param (fa.param.var, fa.param.kind, fa.param.bounds));
      let bk = infer_kind_res (&new_ctx, fa.body.as_raw ())?;
      if !bk.is_type_kind () {
        let err = StringBuilder.mk ctx.reg;
        format (&err, "expected type {*typ} to have kind ∗, but got kind ");
        bk.write_bpl &err;
        return Result.err (err.freeze ());
      }
      Result.ok bk
    },
    fun_t _ => Result.ok (IrKind.new_type ()),
    lambda_t l => {
      let empty_bounds = Vec.mk ['m, IrType 'm] ctx.mod_reg;
      let new_ctx = ctx.add_bind_unchecked (Binding.new_type_param (l.var, l.kind, empty_bounds));
      let rk = infer_kind_res (&new_ctx, l.body.as_raw ())?;
      Result.ok (IrKind.new_arrow (ctx.mod_reg, l.kind, rk))
    },
    mu_t m => {
      if !m.kind.is_type_kind () {
        return Result.err "recursive mu type must have kind *";
      }
      let empty_bounds = Vec.mk ['m, IrType 'm] ctx.mod_reg;
      let new_ctx = ctx.add_bind_unchecked (Binding.new_type_param (m.var, m.kind, empty_bounds));
      let bk = infer_kind_res (&new_ctx, m.body.as_raw ())?;
      if !bk.is_type_kind () {
        let err = StringBuilder.mk ctx.reg;
        format (&err, "expected mu type body {*typ} to have kind ∗, but got kind ");
        bk.write_bpl &err;
        return Result.err (err.freeze ());
      }
      Result.ok bk
    },
    name_t sym => {
      match ctx.lookup_alias_sym &sym {
        some ad => return infer_kind_res (ctx, &(ad.typ)),
        none _ => ()
      }
      match ctx.lookup_const_sym &sym {
        some cd => return Result.ok cd.kind,
        none _ => ()
      }
      let err = StringBuilder.mk ctx.reg;
      err.append "type \"";
      err.append sym.name;
      err.append "\" is undefined";
      Result.err (err.freeze ())
    },
    struct_t _ => Result.ok (IrKind.new_type ()),
    tuple_t _ => Result.ok (IrKind.new_type ()),
    variant_t _ => Result.ok (IrKind.new_type ()),
    var_t v => {
      match ctx.lookup_type_param &v {
        some tp => return Result.ok tp.kind,
        none _ => ()
      }
      let err = StringBuilder.mk ctx.reg;
      err.append "type parameter \"";
      err.append v;
      err.append "\" is undefined";
      Result.err (err.freeze ())
    }
  }
}

fn infer_kind(ctx: &Context 'm 'r, typ: &IrType 'm) -> (Optional (IrKind 'm), String 'r) {
  let empty_s: String 'r = "";
  match infer_kind_res (ctx, typ) {
    ok k => (Optional.some k, empty_s),
    err msg => (Optional.none (), msg)
  }
}
}
