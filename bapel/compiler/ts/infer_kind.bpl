implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


scope ['m: Region, 'r: Region] {
pub fn infer_kind(ctx: &Context 'm 'r, typ: &IrType 'm) -> (Optional (IrKind 'm), String 'r) {
  let empty_s: String 'r = String::from_view (ctx.reg, "");
  match typ.data {
    app_t a => {
      let f_res: (Optional (IrKind 'm), String 'r) = infer_kind (ctx, a.fun.as_raw ());
      if !(f_res.0.has_value ()) { return f_res; }
      let a_res: (Optional (IrKind 'm), String 'r) = infer_kind (ctx, a.arg.as_raw ());
      if !(a_res.0.has_value ()) { return a_res; }
      let fk: IrKind 'm = f_res.0.get_value ();
      let ak: IrKind 'm = a_res.0.get_value ();
      match fk {
        arrow_kind arr => {
          let lk: IrKind 'm = arr.left.get ();
          if !ir_kind_equals (&lk, &ak) {
            let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
            err.append "expected argument in type application (";
            ak.write_bpl &err;
            err.append ") to match function argument (";
            lk.write_bpl &err;
            err.append ")";
            return (Optional::none [IrKind 'm] (), err.freeze ());
          }
          (Optional::make_optional [IrKind 'm] (arr.right.get ()), empty_s)
        },
        _ => (
          Optional::none [IrKind 'm] (),
          String::from_view (ctx.reg, "expected arrow kind (∗ -> ∗) in type application")
        )
      }
    },
    array_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), empty_s),
    exist_var_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), empty_s),
    forall_t _ => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      let b_res: (Optional (IrKind 'm), String 'r) = infer_kind (&new_ctx, &body);
      if !(b_res.0.has_value ()) { return b_res; }
      let bk: IrKind 'm = b_res.0.get_value ();
      if !(bk.is_type_kind ()) {
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "expected type ";
        ir_type_write ['m, 'r] (&err, typ);
        err.append " to have kind ∗, but got kind ";
        bk.write_bpl &err;
        return (Optional::none [IrKind 'm] (), err.freeze ());
      }
      (Optional::make_optional [IrKind 'm] bk, empty_s)
    },
    fun_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), empty_s),
    lambda_t l => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      let b_res: (Optional (IrKind 'm), String 'r) = infer_kind (&new_ctx, &body);
      if !(b_res.0.has_value ()) { return b_res; }
      let rk: IrKind 'm = b_res.0.get_value ();
      (Optional::make_optional [IrKind 'm] (IrKind::new_arrow (ctx.mod_reg, l.kind, rk)), empty_s)
    },
    mu_t m => {
      if !(m.kind.is_type_kind ()) {
        return (Optional::none [IrKind 'm] (), String::from_view (ctx.reg, "recursive mu type must have kind *"));
      }
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      let b_res: (Optional (IrKind 'm), String 'r) = infer_kind (&new_ctx, &body);
      if !(b_res.0.has_value ()) { return b_res; }
      let bk: IrKind 'm = b_res.0.get_value ();
      if !(bk.is_type_kind ()) {
        let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
        err.append "expected mu type body ";
        ir_type_write ['m, 'r] (&err, typ);
        err.append " to have kind ∗, but got kind ";
        bk.write_bpl &err;
        return (Optional::none [IrKind 'm] (), err.freeze ());
      }
      (Optional::make_optional [IrKind 'm] bk, empty_s)
    },
    name_t name => {
      let opt_a: Optional (AliasBindData 'm) = ctx.lookup_alias (&name);
      if opt_a.has_value () {
        let ad: AliasBindData 'm = opt_a.get_value ();
        return infer_kind (ctx, &(ad.typ));
      }
      let opt_c: Optional (ConstBindData 'm) = ctx.lookup_const (&name);
      if opt_c.has_value () {
        let cd: ConstBindData 'm = opt_c.get_value ();
        return (Optional::make_optional [IrKind 'm] cd.kind, empty_s);
      }
      let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
      err.append "type \"";
      err.append (name.view ());
      err.append "\" is undefined";
      (Optional::none [IrKind 'm] (), err.freeze ())
    },
    struct_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), empty_s),
    tuple_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), empty_s),
    variant_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), empty_s),
    var_t v => {
      let opt_tp: Optional (TypeParamBindData 'm) = ctx.lookup_type_param (&v);
      if opt_tp.has_value () {
        let tp: TypeParamBindData 'm = opt_tp.get_value ();
        return (Optional::make_optional [IrKind 'm] tp.kind, empty_s);
      }
      let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
      err.append "type parameter \"";
      err.append (v.view ());
      err.append "\" is undefined";
      (Optional::none [IrKind 'm] (), err.freeze ())
    }
  }
}
}
