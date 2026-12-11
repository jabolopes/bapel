implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


scope ['m: Region, 'r: Region] {
pub fn infer_kind(ctx: &Context 'm 'r, typ: &IrType 'm) -> (Optional (IrKind 'm), stl::string) {
  match typ.data {
    app_t a => {
      let f_res: (Optional (IrKind 'm), stl::string) = infer_kind (ctx, a.fun.as_raw ());
      if !(f_res.0.has_value ()) { return f_res; }
      let a_res: (Optional (IrKind 'm), stl::string) = infer_kind (ctx, a.arg.as_raw ());
      if !(a_res.0.has_value ()) { return a_res; }
      let fk: IrKind 'm = f_res.0.get_value ();
      let ak: IrKind 'm = a_res.0.get_value ();
      match fk {
        arrow_kind arr => {
          let lk: IrKind 'm = arr.left.get ();
          if !ir_kind_equals (&lk, &ak) {
            let err: stl::string = stl::string::from_view "expected argument in type application (";
            let aks: stl::string = ak.to_string ();
            err.append (aks.view ());
            err.append ") to match function argument (";
            let lks: stl::string = lk.to_string ();
            err.append (lks.view ());
            err.append ")";
            return (Optional::none [IrKind 'm] (), err);
          }
          (Optional::make_optional [IrKind 'm] (arr.right.get ()), stl::string::from_view "")
        },
        _ => (
          Optional::none [IrKind 'm] (),
          stl::string::from_view "expected arrow kind (∗ -> ∗) in type application"
        )
      }
    },
    array_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), stl::string::from_view ""),
    exist_var_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), stl::string::from_view ""),
    forall_t _ => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      let b_res: (Optional (IrKind 'm), stl::string) = infer_kind (&new_ctx, &body);
      if !(b_res.0.has_value ()) { return b_res; }
      let bk: IrKind 'm = b_res.0.get_value ();
      if !(bk.is_type_kind ()) {
        let err: stl::string = stl::string::from_view "expected type ";
        let ts: stl::string = typ.to_string ();
        err.append (ts.view ());
        err.append " to have kind ∗, but got kind ";
        let bks: stl::string = bk.to_string ();
        err.append (bks.view ());
        return (Optional::none [IrKind 'm] (), err);
      }
      (Optional::make_optional [IrKind 'm] bk, stl::string::from_view "")
    },
    fun_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), stl::string::from_view ""),
    lambda_t l => {
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      let b_res: (Optional (IrKind 'm), stl::string) = infer_kind (&new_ctx, &body);
      if !(b_res.0.has_value ()) { return b_res; }
      let rk: IrKind 'm = b_res.0.get_value ();
      (Optional::make_optional [IrKind 'm] (IrKind::new_arrow (ctx.mod_reg, l.kind, rk)), stl::string::from_view "")
    },
    mu_t m => {
      if !(m.kind.is_type_kind ()) {
        return (Optional::none [IrKind 'm] (), stl::string::from_view "recursive mu type must have kind *");
      }
      let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type typ;
      let new_ctx: Context 'm 'r = res.0;
      let body: IrType 'm = res.2;
      let b_res: (Optional (IrKind 'm), stl::string) = infer_kind (&new_ctx, &body);
      if !(b_res.0.has_value ()) { return b_res; }
      let bk: IrKind 'm = b_res.0.get_value ();
      if !(bk.is_type_kind ()) {
        let err: stl::string = stl::string::from_view "expected mu type body ";
        let ts: stl::string = typ.to_string ();
        err.append (ts.view ());
        err.append " to have kind ∗, but got kind ";
        let bks: stl::string = bk.to_string ();
        err.append (bks.view ());
        return (Optional::none [IrKind 'm] (), err);
      }
      (Optional::make_optional [IrKind 'm] bk, stl::string::from_view "")
    },
    name_t name => {
      let ns: stl::string = stl::string::from_view (name.view ());
      let opt_a: Optional (AliasBindData 'm) = ctx.lookup_alias (&ns);
      if opt_a.has_value () {
        let ad: AliasBindData 'm = opt_a.get_value ();
        return infer_kind (ctx, &(ad.typ));
      }
      let opt_c: Optional (ConstBindData 'm) = ctx.lookup_const (&ns);
      if opt_c.has_value () {
        let cd: ConstBindData 'm = opt_c.get_value ();
        return (Optional::make_optional [IrKind 'm] cd.kind, stl::string::from_view "");
      }
      let err: stl::string = stl::string::from_view "type \"";
      err.append (name.view ());
      err.append "\" is undefined";
      (Optional::none [IrKind 'm] (), err)
    },
    struct_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), stl::string::from_view ""),
    tuple_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), stl::string::from_view ""),
    variant_t _ => (Optional::make_optional [IrKind 'm] (IrKind::new_type ()), stl::string::from_view ""),
    var_t v => {
      let vs: stl::string = stl::string::from_view (v.view ());
      let opt_tp: Optional (TypeParamBindData 'm) = ctx.lookup_type_param (&vs);
      if opt_tp.has_value () {
        let tp: TypeParamBindData 'm = opt_tp.get_value ();
        return (Optional::make_optional [IrKind 'm] tp.kind, stl::string::from_view "");
      }
      let err: stl::string = stl::string::from_view "type parameter \"";
      err.append (v.view ());
      err.append "\" is undefined";
      (Optional::none [IrKind 'm] (), err)
    }
  }
}
}
