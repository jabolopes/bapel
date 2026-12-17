implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.compiler.ir
}


scope ['m: Region, 'r: Region] {
pub fn infer_kind(ctx: &Context 'm 'r, typ: &IrType 'm) -> (Optional (IrKind 'm), String 'r) {
  let empty_s: String 'r = "";
  match typ.data {
    app_t a => {
      let f_res = infer_kind (ctx, a.fun.as_raw ());
      let fk = match f_res.0 {
        some k => k,
        none _ => return f_res
      };
      let a_res = infer_kind (ctx, a.arg.as_raw ());
      let ak = match a_res.0 {
        some k => k,
        none _ => return a_res
      };
      match fk {
        arrow_kind arr => {
          let lk: IrKind 'm = arr.left.get ();
          if !lk.equals &ak {
            let err = StringBuilder::mk ctx.reg;
            err.append "expected argument in type application (";
            ak.write_bpl &err;
            err.append ") to match function argument (";
            lk.write_bpl &err;
            err.append ")";
            return (Optional::none (), err.freeze ());
          }
          (Optional::some (arr.right.get ()), empty_s)
        },
        _ => (
          Optional::none (),
          "expected arrow kind (∗ -> ∗) in type application"
        )
      }
    },
    array_t _ => (Optional::some (IrKind::new_type ()), empty_s),
    exist_var_t _ => (Optional::some (IrKind::new_type ()), empty_s),
    forall_t _ => {
      let res = ctx.add_fresh_type typ;
      let new_ctx = res.0;
      let body = res.2;
      let b_res = infer_kind (&new_ctx, &body);
      let bk = match b_res.0 {
        some k => k,
        none _ => return b_res
      };
      if !(bk.is_type_kind ()) {
        let err = StringBuilder::mk ctx.reg;
        err.append "expected type ";
        ir_type_write ['m, 'r] (&err, typ);
        err.append " to have kind ∗, but got kind ";
        bk.write_bpl &err;
        return (Optional::none (), err.freeze ());
      }
      (Optional::some bk, empty_s)
    },
    fun_t _ => (Optional::some (IrKind::new_type ()), empty_s),
    lambda_t l => {
      let res = ctx.add_fresh_type typ;
      let new_ctx = res.0;
      let body = res.2;
      let b_res = infer_kind (&new_ctx, &body);
      let rk = match b_res.0 {
        some k => k,
        none _ => return b_res
      };
      (Optional::some (IrKind::new_arrow (ctx.mod_reg, l.kind, rk)), empty_s)
    },
    mu_t m => {
      if !(m.kind.is_type_kind ()) {
        let msg: String 'r = "recursive mu type must have kind *";
        return (Optional::none (), msg);
      }
      let res = ctx.add_fresh_type typ;
      let new_ctx = res.0;
      let body = res.2;
      let b_res = infer_kind (&new_ctx, &body);
      let bk = match b_res.0 {
        some k => k,
        none _ => return b_res
      };
      if !(bk.is_type_kind ()) {
        let err = StringBuilder::mk ctx.reg;
        err.append "expected mu type body ";
        ir_type_write ['m, 'r] (&err, typ);
        err.append " to have kind ∗, but got kind ";
        bk.write_bpl &err;
        return (Optional::none (), err.freeze ());
      }
      (Optional::some bk, empty_s)
    },
    name_t sym => {
      let name = sym.name;
      match ctx.lookup_alias (&name) {
        some ad => return infer_kind (ctx, &(ad.typ)),
        none _ => ()
      }
      match ctx.lookup_const (&name) {
        some cd => return (Optional::some cd.kind, empty_s),
        none _ => ()
      }
      let err = StringBuilder::mk ctx.reg;
      err.append "type \"";
      err.append name;
      err.append "\" is undefined";
      (Optional::none (), err.freeze ())
    },
    struct_t _ => (Optional::some (IrKind::new_type ()), empty_s),
    tuple_t _ => (Optional::some (IrKind::new_type ()), empty_s),
    variant_t _ => (Optional::some (IrKind::new_type ()), empty_s),
    var_t v => {
      match ctx.lookup_type_param (&v) {
        some tp => return (Optional::some tp.kind, empty_s),
        none _ => ()
      }
      let err = StringBuilder::mk ctx.reg;
      err.append "type parameter \"";
      err.append v;
      err.append "\" is undefined";
      (Optional::none (), err.freeze ())
    }
  }
}
}
