implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}


scope ['m: Region, 'r: Region] {
impl Context 'm 'r {
fn infer_kind_res(self: &Self, typ: &IrType 'm) -> Result (IrKind 'm) (String 'r) {
  match typ.data {
    app_t a => {
      let fk = self.infer_kind_res (a.fun.as_raw ())?;
      let ak = self.infer_kind_res (a.arg.as_raw ())?;
      match fk {
        arrow_kind arr => {
          let lk: IrKind 'm = arr.left.get ();
          if !lk.equals &ak {
            let err = StringBuilder.mk self.reg;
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
      let new_ctx = self.add_bind_unchecked (Binding.new_type_param (fa.param.var, fa.param.kind, fa.param.bounds));
      let bk = new_ctx.infer_kind_res (fa.body.as_raw ())?;
      if !bk.is_type_kind () {
        let err = StringBuilder.mk self.reg;
        format (&err, "expected type {*typ} to have kind ∗, but got kind ");
        bk.write_bpl &err;
        return Result.err (err.freeze ());
      }
      Result.ok bk
    },
    fun_t _ => Result.ok (IrKind.new_type ()),
    lambda_t l => {
      let empty_bounds = Vec.mk ['m, IrType 'm] self.mod_reg;
      let new_ctx = self.add_bind_unchecked (Binding.new_type_param (l.var, l.kind, empty_bounds));
      let rk = new_ctx.infer_kind_res (l.body.as_raw ())?;
      Result.ok (IrKind.new_arrow (self.mod_reg, l.kind, rk))
    },
    mu_t m => {
      if !m.kind.is_type_kind () {
        return Result.err "recursive mu type must have kind *";
      }
      let empty_bounds = Vec.mk ['m, IrType 'm] self.mod_reg;
      let new_ctx = self.add_bind_unchecked (Binding.new_type_param (m.var, m.kind, empty_bounds));
      let bk = new_ctx.infer_kind_res (m.body.as_raw ())?;
      if !bk.is_type_kind () {
        let err = StringBuilder.mk self.reg;
        format (&err, "expected mu type body {*typ} to have kind ∗, but got kind ");
        bk.write_bpl &err;
        return Result.err (err.freeze ());
      }
      Result.ok bk
    },
    name_t sym => {
      if self.lookup_alias_sym &sym is some ad {
        return self.infer_kind_res &ad.typ;
      }
      if self.lookup_const_sym &sym is some cd {
        return Result.ok cd.kind;
      }
      let err = StringBuilder.mk self.reg;
      err.append "type \"";
      err.append sym.name;
      err.append "\" is undefined";
      Result.err (err.freeze ())
    },
    struct_t _ => Result.ok (IrKind.new_type ()),
    tuple_t _ => Result.ok (IrKind.new_type ()),
    variant_t _ => Result.ok (IrKind.new_type ()),
    var_t v => {
      if self.lookup_type_param &v is some tp {
        return Result.ok tp.kind;
      }
      let err = StringBuilder.mk self.reg;
      err.append "type parameter \"";
      err.append v;
      err.append "\" is undefined";
      Result.err (err.freeze ())
    }
  }
}

fn infer_kind(self: &Self, typ: &IrType 'm) -> (Optional (IrKind 'm), String 'r) {
  let empty_s: String 'r = "";
  match self.infer_kind_res typ {
    ok k => (Optional.some k, empty_s),
    err msg => (Optional.none (), msg)
  }
}
}
}
