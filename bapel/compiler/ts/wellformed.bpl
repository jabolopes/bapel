implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}


fn has_duplicate_rstrings(ids: &Vec String) -> bool {
  let n = ids.size ();
  if n <= 1 {
    return false;
  }
  if n <= 16 {
    for i in Range.mk (0, n) {
      let si = ids.get i;
      for j in Range.mk (i + 1, n) {
        if si == ids.get j {
          return true;
        }
      }
    }
    return false;
  }
  region tmp : Global {
    let seen = Set.mk tmp;
    let dup = false;
    for s in ids {
      if seen.contains &s {
        dup <- true;
        break;
      }
      seen.insert s;
    }
    dup
  }
}

scope ['m: Region, 'r: Region] {
impl Context 'm 'r {
fn is_wellformed_type_res(self: &Self, t: &IrType 'm) -> Result () (String 'r) {
  self.is_wellformed_type_ex (t, true, false)
}

fn is_wellformed_type_ex(self: &Self, t: &IrType 'm, allow_top_struct: bool, reject_anon_struct: bool) -> Result () (String 'r) {
  match t.data {
    app_t a => {
      self.is_wellformed_type_ex (a.fun.as_raw (), false, reject_anon_struct)?;
      self.is_wellformed_type_ex (a.arg.as_raw (), false, reject_anon_struct)
    },
    array_t arr => self.is_wellformed_type_ex (arr.elem.as_raw (), false, reject_anon_struct),
    exist_var_t _ => Result.ok (),
    forall_t fa => {
      let new_ctx = self.add_bind_unchecked (Binding.new_type_param (fa.param.var, fa.param.kind, fa.param.bounds));
      new_ctx.is_wellformed_type_ex (fa.body.as_raw (), false, reject_anon_struct)
    },
    fun_t f => {
      self.is_wellformed_type_ex (f.arg.as_raw (), false, reject_anon_struct)?;
      self.is_wellformed_type_ex (f.ret.as_raw (), false, reject_anon_struct)
    },
    lambda_t l => {
      let empty_bounds = Vec.mk self.mod_reg;
      let new_ctx = self.add_bind_unchecked (Binding.new_type_param (l.var, l.kind, empty_bounds));
      new_ctx.is_wellformed_type_ex (l.body.as_raw (), allow_top_struct, reject_anon_struct)
    },
    mu_t m => {
      if !m.kind.is_type_kind () {
        return Result.err "recursive mu type must have kind *";
      }
      let body_ptr = m.body.as_raw ();
      if body_ptr.data is var_t v && v == m.var {
        let err = StringBuilder.mk self.reg;
        format (&err, "non-contractive recursive type: {*t}");
        return Result.err (err.freeze ());
      }
      let empty_bounds = Vec.mk self.mod_reg;
      let new_ctx = self.add_bind_unchecked (Binding.new_type_param (m.var, m.kind, empty_bounds));
      new_ctx.is_wellformed_type_ex (body_ptr, allow_top_struct, reject_anon_struct)
    },
    name_t sym => {
      if self.contains_alias_sym &sym || self.contains_const_sym &sym || self.contains_trait_sym &sym {
        return Result.ok ();
      }
      let err = StringBuilder.mk self.reg;
      err.append "type \"";
      err.append sym.name;
      err.append "\" is undefined";
      Result.err (err.freeze ())
    },
    struct_t fields => {
      if reject_anon_struct && !allow_top_struct {
        return Result.err "anonymous struct types are not allowed; define a named 'type Foo = struct { ... }' instead";
      }
      let ids = Vec.mk self.reg;
      for f in fields {
        ids.push f.id;
      }
      if has_duplicate_rstrings &ids {
        let err = StringBuilder.mk self.reg;
        format (&err, "struct type {*t} contains duplicate fields");
        return Result.err (err.freeze ());
      }
      for f in fields {
        self.is_wellformed_type_ex (f.typ.as_raw (), false, reject_anon_struct)?;
      }
      Result.ok ()
    },
    tuple_t elems => {
      for elem in elems {
        self.is_wellformed_type_ex (&elem, false, reject_anon_struct)?;
      }
      Result.ok ()
    },
    variant_t tags => {
      let ids = Vec.mk self.reg;
      for tag in tags {
        ids.push tag.id;
      }
      if has_duplicate_rstrings &ids {
        let err = StringBuilder.mk self.reg;
        format (&err, "variant type {*t} contains duplicate tags");
        return Result.err (err.freeze ());
      }
      for tag in tags {
        self.is_wellformed_type_res (tag.typ.as_raw ())?;
      }
      Result.ok ()
    },
    var_t v => {
      if self.contains_type_param &v {
        return Result.ok ();
      }
      let err = StringBuilder.mk self.reg;
      format (&err, "\"{*t}\" is undefined");
      Result.err (err.freeze ())
    }
  }
}

fn is_wellformed_type(self: &Self, t: &IrType 'm) -> Optional (String 'r) {
  match self.is_wellformed_type_res t {
    ok _ => Optional.none (),
    err msg => Optional.some msg
  }
}

fn is_wellformed_decl_res(self: &Self, d: &IrDecl 'm) -> Result () (String 'r) {
  match d.data {
    alias_decl ad => self.is_wellformed_type_ex (&ad.typ, true, true),
    name_decl _ => Result.ok (),
    term_decl td => self.is_wellformed_type_ex (&td.typ, false, true),
    trait_decl td => {
      let tp_ids = Vec.mk self.reg;
      for tp in td.type_params {
        tp_ids.push tp.var;
      }
      if has_duplicate_rstrings &tp_ids {
        let err = StringBuilder.mk self.reg;
        format (&err, "trait \"{td.id}\" contains duplicate type parameters");
        return Result.err (err.freeze ());
      }
      let m_ids = Vec.mk self.reg;
      for m in td.methods {
        m_ids.push m.id;
      }
      if has_duplicate_rstrings &m_ids {
        let err = StringBuilder.mk self.reg;
        format (&err, "trait \"{td.id}\" contains duplicate methods");
        return Result.err (err.freeze ());
      }
      let trait_ctx = self.enter_scope ();
      trait_ctx <- trait_ctx.add_tvar "Self";
      for tp in td.type_params {
        trait_ctx <- trait_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
      }
      for m in td.methods {
        let method_ctx = trait_ctx.enter_scope ();
        for tp in m.type_params {
          method_ctx <- method_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
        }
        for a in m.args {
          method_ctx.is_wellformed_type_res &a.typ?;
        }
        method_ctx.is_wellformed_type_res &m.ret_type?;
      }
      Result.ok ()
    },
    impl_decl _ => Result.ok ()
  }
}
}

pub fn is_wellformed_decl(ctx: &Context 'm 'r, d: &IrDecl 'm) -> Optional (String 'r) {
  match ctx.is_wellformed_decl_res d {
    ok _ => Optional.none (),
    err msg => Optional.some msg
  }
}
}
