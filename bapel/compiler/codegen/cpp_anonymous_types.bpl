implements bapel.compiler.codegen.cpp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}

pub type AnonymousType ['m: Region] = struct {
  name_type: IrType 'm,
  alias_decl: IrDecl 'm
}

fn collect_region_vars ['m: Region](mod_reg: RegionHandle 'm, typ: &IrType 'm, out: &Set 'm (String 'm)) -> () {
  match typ.data {
    app_t a => {
      let fun = typ.app_fun ();
      let args = typ.app_args mod_reg;
      let bn = fun.base_name ();
      if (bn == "RegionPtr" || bn == "RegionMutPtr" || bn == "RegionHandle") && args.size () >= 1 {
        let r0 = args.get 0;
        match r0.data {
          var_t rv => { out.insert rv; () },
          _ => ()
        }
      }
      collect_region_vars ['m] (mod_reg,a.fun.as_raw (), out);
      collect_region_vars ['m] (mod_reg,a.arg.as_raw (), out);
    },
    array_t arr => collect_region_vars ['m] (mod_reg,arr.elem.as_raw (), out),
    fun_t f => {
      collect_region_vars ['m] (mod_reg,f.arg.as_raw (), out);
      collect_region_vars ['m] (mod_reg,f.ret.as_raw (), out);
    },
    forall_t fa => collect_region_vars ['m] (mod_reg,fa.body.as_raw (), out),
    lambda_t l => collect_region_vars ['m] (mod_reg,l.body.as_raw (), out),
    mu_t m => collect_region_vars ['m] (mod_reg,m.body.as_raw (), out),
    struct_t fields => {
      let n = fields.size ();
      let i = 0;
      for i < n {
        let f = fields.get i;
        collect_region_vars ['m] (mod_reg,f.typ.as_raw (), out);
        i <- i + 1;
      }
    },
    tuple_t elems => {
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        collect_region_vars ['m] (mod_reg,&e, out);
        i <- i + 1;
      }
    },
    variant_t tags => {
      let n = tags.size ();
      let i = 0;
      for i < n {
        let tag = tags.get i;
        collect_region_vars ['m] (mod_reg,tag.typ.as_raw (), out);
        i <- i + 1;
      }
    },
    _ => ()
  }
}

fn write_type_for_hash ['m: Region](sb: &StringBuilder 'm, typ: &IrType 'm) -> () {
  match typ.data {
    name_t sym => {
      if !(sym.module_id.empty ()) {
        sb.append sym.module_id;
        sb.append "@";
        ()
      }
      sb.append sym.name;
      ()
    },
    var_t v => {
      sb.append "'";
      sb.append v;
      ()
    },
    app_t a => {
      sb.append "(";
      write_type_for_hash (sb, a.fun.as_raw ());
      sb.append " ";
      write_type_for_hash (sb, a.arg.as_raw ());
      sb.append ")";
      ()
    },
    array_t a => {
      sb.append "[";
      write_type_for_hash (sb, a.elem.as_raw ());
      sb.append ", ";
      sb.append_i64 a.size;
      sb.append "]";
      ()
    },
    fun_t f => {
      sb.append "(";
      write_type_for_hash (sb, f.arg.as_raw ());
      sb.append " -> ";
      write_type_for_hash (sb, f.ret.as_raw ());
      sb.append ")";
      ()
    },
    forall_t f => {
      sb.append "(forall ['";
      sb.append f.param.var;
      sb.append "] ";
      write_type_for_hash (sb, f.body.as_raw ());
      sb.append ")";
      ()
    },
    lambda_t l => {
      sb.append "(lambda '";
      sb.append l.var;
      sb.append ". ";
      write_type_for_hash (sb, l.body.as_raw ());
      sb.append ")";
      ()
    },
    mu_t m => {
      sb.append "(mu '";
      sb.append m.var;
      sb.append ". ";
      write_type_for_hash (sb, m.body.as_raw ());
      sb.append ")";
      ()
    },
    struct_t fields => {
      sb.append "struct{";
      let n = fields.size ();
      let i = 0;
      for i < n {
        if i > 0 { sb.append ", "; () }
        let f = fields.get i;
        sb.append f.id;
        sb.append ": ";
        write_type_for_hash (sb, f.typ.as_raw ());
        i <- i + 1;
      }
      sb.append "}";
      ()
    },
    tuple_t elems => {
      sb.append "(";
      let n = elems.size ();
      let i = 0;
      for i < n {
        if i > 0 { sb.append ", "; () }
        let e = elems.get i;
        write_type_for_hash (sb, &e);
        i <- i + 1;
      }
      sb.append ")";
      ()
    },
    variant_t tags => {
      sb.append "variant{";
      let n = tags.size ();
      let i = 0;
      for i < n {
        if i > 0 { sb.append ", "; () }
        let t = tags.get i;
        sb.append t.id;
        sb.append " ";
        write_type_for_hash (sb, t.typ.as_raw ());
        i <- i + 1;
      }
      sb.append "}";
      ()
    },
    exist_var_t id => {
      sb.append "^";
      sb.append_i64 id;
      ()
    }
  }
}

type AnonymState ['m: Region] = struct {
  types: Map 'm (String 'm) (AnonymousType 'm),
  order: Vec 'm (String 'm)
}

scope ['m: Region](mod_reg: RegionHandle 'm) {
fn gen_name_type(
  typ: IrType 'm,
  export_flag: bool,
  anonymous_types: &AnonymState 'm,
  outer_reg_vars: &Set 'm (String 'm)
) -> IrType 'm {
  let bound = Vec::mk mod_reg;
  let free_set = Set::mk mod_reg;
  typ.collect_free_vars (&bound, &free_set);
  let free_vars = free_set.values ();
  free_vars.sort ();
  let reg_vars = Set::mk mod_reg;
  collect_region_vars ['m] (mod_reg,&typ, &reg_vars);

  let decl_type = typ;
  let decl_kind = IrKind::new_type ();
  let n = free_vars.size ();
  let i = n - 1;
  for i >= 0 {
    let fv = free_vars.get i;
    let fk = if reg_vars.contains &fv || outer_reg_vars.contains &fv { IrKind::new_region () } else { IrKind::new_type () };
    decl_type <- IrType::new_lambda (mod_reg, fv, fk, decl_type);
    decl_kind <- IrKind::new_arrow (mod_reg, fk, decl_kind);
    i <- i - 1;
  }

  let type_sb = StringBuilder::mk mod_reg;
  write_type_for_hash (&type_sb, &decl_type);
  let hash = fnv1a_hash_str (mod_reg, type_sb.freeze ());
  let name_sb = StringBuilder::mk mod_reg;
  name_sb.append "anonymous::__anonym_";
  name_sb.append hash;
  let name = name_sb.freeze ();

  match anonymous_types.types.get (&hash) {
    some cur => {
      if export_flag && !cur.alias_decl.export_flag {
        let updated_decl = struct {
          data = cur.alias_decl.data,
          module_id = cur.alias_decl.module_id,
          export_flag = true,
          is_extern = cur.alias_decl.is_extern,
          pos = cur.alias_decl.pos
        };
        anonymous_types.types.insert (hash, struct {
          name_type = cur.name_type,
          alias_decl = updated_decl
        });
        ()
      }
    },
    none _ => {
      let new_decl = IrDecl::new_alias (name, decl_kind, decl_type, export_flag);
      anonymous_types.types.insert (hash, struct {
        name_type = IrType::new_name name,
        alias_decl = new_decl
      });
      anonymous_types.order.push hash;
      ()
    }
  }

  let ref_t = IrType::new_name name;
  let j = 0;
  for j < n {
    let fv = free_vars.get j;
    ref_t <- IrType::new_app (mod_reg, ref_t, IrType::new_var fv);
    j <- j + 1;
  }
  ref_t
}

fn map_type_for_anonym(
  typ: &IrType 'm,
  export_flag: bool,
  anonymous_types: &AnonymState 'm,
  mu_subst: &Map 'm (String 'm) (IrType 'm),
  reg_vars: &Set 'm (String 'm)
) -> IrType 'm {
  match typ.data {
    app_t a => IrType::new_app (mod_reg, 
      record_anonymous_types (mod_reg, a.fun.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars),
      record_anonymous_types (mod_reg, a.arg.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars)
    ),
    array_t arr => IrType::new_array (mod_reg, 
      record_anonymous_types (mod_reg, arr.elem.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars),
      arr.size
    ),
    fun_t fn_t => IrType::new_fun (mod_reg, 
      record_anonymous_types (mod_reg, fn_t.arg.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars),
      record_anonymous_types (mod_reg, fn_t.ret.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars)
    ),
    forall_t fa => {
      let new_bounds = Vec::mk mod_reg;
      let bn = fa.param.bounds.size ();
      let bi = 0;
      for bi < bn {
        let b = fa.param.bounds.get bi;
        new_bounds.push (record_anonymous_types (mod_reg, &b, export_flag, anonymous_types, mu_subst, reg_vars));
        bi <- bi + 1;
      }
      let new_param = struct {
        var = fa.param.var,
        kind = fa.param.kind,
        bounds = new_bounds
      };
      IrType::new_forall (mod_reg, new_param, record_anonymous_types (mod_reg, fa.body.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars))
    },
    lambda_t l => IrType::new_lambda (mod_reg, 
      l.var,
      l.kind,
      record_anonymous_types (mod_reg, l.body.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars)
    ),
    mu_t m => IrType::new_mu (mod_reg, 
      m.var,
      m.kind,
      record_anonymous_types (mod_reg, m.body.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars)
    ),
    struct_t fields => {
      let new_fields = Vec::mk mod_reg;
      let n = fields.size ();
      let i = 0;
      for i < n {
        let f = fields.get i;
        new_fields.push (struct {
          id = f.id,
          typ = mod_reg.alloc (record_anonymous_types (mod_reg, f.typ.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars))
        });
        i <- i + 1;
      }
      IrType::new_struct new_fields
    },
    tuple_t elems => {
      let new_elems = Vec::mk mod_reg;
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        new_elems.push (record_anonymous_types (mod_reg, &e, export_flag, anonymous_types, mu_subst, reg_vars));
        i <- i + 1;
      }
      IrType::new_tuple new_elems
    },
    variant_t tags => {
      let new_tags = Vec::mk mod_reg;
      let n = tags.size ();
      let i = 0;
      for i < n {
        let tag = tags.get i;
        new_tags.push (struct {
          id = tag.id,
          typ = mod_reg.alloc (record_anonymous_types (mod_reg, tag.typ.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars))
        });
        i <- i + 1;
      }
      IrType::new_variant new_tags
    },
    _ => *typ
  }
}

fn record_anonymous_types(typ: &IrType 'm,
  export_flag: bool,
  anonymous_types: &AnonymState 'm,
  mu_subst: &Map 'm (String 'm) (IrType 'm),
  reg_vars: &Set 'm (String 'm)
) -> IrType 'm {
  let mapped = map_type_for_anonym (mod_reg, typ, export_flag, anonymous_types, mu_subst, reg_vars);

  match mapped.data {
    struct_t _ => {
      let keys = mu_subst.keys ();
      let kn = keys.size ();
      let ki = 0;
      for ki < kn {
        let k = keys.get ki;
        match mu_subst.get (&k) {
          some target => {
            mapped <- mapped.substitute_var (mod_reg, k, &target);
          },
          none _ => ()
        }
        ki <- ki + 1;
      }
      gen_name_type (mod_reg, mapped, export_flag, anonymous_types, reg_vars)
    },
    _ => mapped
  }
}

fn record_anonymous_types_in_alias(
  d: &IrDecl 'm,
  anonymous_types: &AnonymState 'm
) -> IrDecl 'm {
  match d.data {
    alias_decl ad => {
      let lambda_vars = Vec::mk mod_reg;
      let lambda_kinds = Vec::mk mod_reg;
      let cur = ad.typ;
      let peeling = true;
      for peeling {
        match cur.data {
          lambda_t l => {
            lambda_vars.push l.var;
            lambda_kinds.push l.kind;
            cur <- l.body.get ();
          },
          _ => {
            peeling <- false;
          }
        }
      }

      let self_type = IrType::new_name ad.id;
      let ln = lambda_vars.size ();
      let li = 0;
      for li < ln {
        let lv = lambda_vars.get li;
        self_type <- IrType::new_app (mod_reg, self_type, IrType::new_var lv);
        li <- li + 1;
      }

      let reg_vars = Set::mk mod_reg;
      let rli = 0;
      for rli < ln {
        let lk = lambda_kinds.get rli;
        if lk.is_region_kind () {
          reg_vars.insert (lambda_vars.get rli);
          ()
        }
        rli <- rli + 1;
      }
      let mu_subst = Map::mk mod_reg;
      let has_mu = false;
      let mu_var: String 'm = "";
      let mu_kind = IrKind::new_type ();
      match cur.data {
        mu_t m => {
          has_mu <- true;
          mu_var <- m.var;
          mu_kind <- m.kind;
          mu_subst.insert (m.var, self_type);
          cur <- m.body.get ();
        },
        _ => ()
      }

      match cur.data {
        struct_t fields => {
          let new_fields = Vec::mk mod_reg;
          let fn_len = fields.size ();
          let fi = 0;
          for fi < fn_len {
            let f = fields.get fi;
            let mapped_ft = record_anonymous_types (mod_reg, f.typ.as_raw (), d.export_flag, anonymous_types, &mu_subst, &reg_vars);
            new_fields.push (struct {
              id = f.id,
              typ = mod_reg.alloc mapped_ft
            });
            fi <- fi + 1;
          }
          cur <- IrType::new_struct new_fields;
        },
        _ => {
          cur <- record_anonymous_types (mod_reg, &cur, d.export_flag, anonymous_types, &mu_subst, &reg_vars);
        }
      }

      if has_mu {
        cur <- IrType::new_mu (mod_reg, mu_var, mu_kind, cur);
      }
      let ri = ln - 1;
      for ri >= 0 {
        let lv = lambda_vars.get ri;
        let lk = lambda_kinds.get ri;
        cur <- IrType::new_lambda (mod_reg, lv, lk, cur);
        ri <- ri - 1;
      }
      let updated = IrDecl::new_alias (ad.id, ad.kind, cur, d.export_flag);
      struct {
        data = updated.data,
        module_id = d.module_id,
        export_flag = d.export_flag,
        is_extern = d.is_extern,
        pos = d.pos
      }
    },
    _ => {
      let r = *d;
      r
    }
  }
}

fn rewrite_args_for_anonym(
  args: &Vec 'm (FunctionArg 'm),
  export_flag: bool,
  anonymous_types: &AnonymState 'm,
  empty_mu: &Map 'm (String 'm) (IrType 'm),
  empty_reg_vars: &Set 'm (String 'm)
) -> Vec 'm (FunctionArg 'm) {
  let new_args = Vec::mk mod_reg;
  let an = args.size ();
  let ai = 0;
  for ai < an {
    let a = args.get ai;
    new_args.push (struct {
      id = a.id,
      typ = record_anonymous_types (mod_reg, &(a.typ), export_flag, anonymous_types, empty_mu, empty_reg_vars)
    });
    ai <- ai + 1;
  }
  new_args
}

fn rewrite_decl_for_anonym(
  d: &IrDecl 'm,
  anonymous_types: &AnonymState 'm,
  empty_mu: &Map 'm (String 'm) (IrType 'm),
  empty_reg_vars: &Set 'm (String 'm)
) -> IrDecl 'm {
  match d.data {
    term_decl td => {
      let out = IrDecl::new_term (
        td.id,
        record_anonymous_types (mod_reg, &(td.typ), d.export_flag, anonymous_types, empty_mu, empty_reg_vars),
        d.export_flag,
        d.pos
      );
      out.module_id <- d.module_id;
      out.is_extern <- d.is_extern;
      out
    },
    alias_decl _ => record_anonymous_types_in_alias (mod_reg, d, anonymous_types),
    trait_decl td => {
      let new_methods = Vec::mk ['m, IrSignature 'm] mod_reg;
      let td_methods = td.methods;
      let mn = td_methods.size ();
      let mi = 0;
      for mi < mn {
        let m = td_methods.get mi;
        let m_args = m.args;
        let new_args = rewrite_args_for_anonym (mod_reg, &m_args, d.export_flag, anonymous_types, empty_mu, empty_reg_vars);
        let new_ret = record_anonymous_types (mod_reg, &(m.ret_type), d.export_flag, anonymous_types, empty_mu, empty_reg_vars);
        new_methods.push (struct {
          id = m.id,
          type_params = m.type_params,
          args = new_args,
          ret_type = new_ret
        });
        mi <- mi + 1;
      }
      let out = IrDecl::new_trait (td.id, td.type_params, new_methods, d.export_flag, d.pos);
      out.module_id <- d.module_id;
      out.is_extern <- d.is_extern;
      out
    },
    _ => {
      let r = *d;
      r
    }
  }
}

pub fn record_anonymous_types_from_module(mod_in: &IrTypedModule 'm) -> IrTypedModule 'm {
  let empty_mu = Map::mk mod_reg;
  let empty_reg_vars = Set::mk mod_reg;

  let import_anons: AnonymState 'm = struct {
    types = Map::mk mod_reg,
    order = Vec::mk mod_reg
  };
  let new_import_decls = Vec::mk ['m, IrDecl 'm] mod_reg;
  let idn = mod_in.import_decls.size ();
  let idi = 0;
  for idi < idn {
    let d = mod_in.import_decls.get idi;
    new_import_decls.push (rewrite_decl_for_anonym (mod_reg, &d, &import_anons, &empty_mu, &empty_reg_vars));
    idi <- idi + 1;
  }
  let ian = import_anons.order.size ();
  let iai = 0;
  for iai < ian {
    let h = import_anons.order.get iai;
    match import_anons.types.get (&h) {
      some a => {
        new_import_decls.push a.alias_decl;
        ()
      },
      none _ => ()
    }
    iai <- iai + 1;
  }

  let anonymous_types: AnonymState 'm = struct {
    types = Map::mk mod_reg,
    order = Vec::mk mod_reg
  };

  let rewritten_decls = Vec::mk ['m, IrDecl 'm] mod_reg;
  let decl_anon_starts = Vec::mk ['m, i64] mod_reg;
  let decl_anon_ends = Vec::mk ['m, i64] mod_reg;
  let mod_decls = mod_in.decls;
  let dn = mod_decls.size ();
  let di = 0;
  for di < dn {
    let d = mod_decls.get di;
    let start_idx = anonymous_types.order.size ();
    rewritten_decls.push (rewrite_decl_for_anonym (mod_reg, &d, &anonymous_types, &empty_mu, &empty_reg_vars));
    let end_idx = anonymous_types.order.size ();
    decl_anon_starts.push start_idx;
    decl_anon_ends.push end_idx;
    di <- di + 1;
  }
  let after_decls_anon_count = anonymous_types.order.size ();

  let new_functions = Vec::mk ['m, IrFunction 'm] mod_reg;
  let mod_functions = mod_in.functions;
  let fn_len = mod_functions.size ();
  let fi = 0;
  for fi < fn_len {
    let f = mod_functions.get fi;
    let f_args = f.args;
    let new_args = rewrite_args_for_anonym (mod_reg, &f_args, f.export_flag, &anonymous_types, &empty_mu, &empty_reg_vars);
    let new_ret = record_anonymous_types (mod_reg, &(f.ret_type), f.export_flag, &anonymous_types, &empty_mu, &empty_reg_vars);
    new_functions.push (struct {
      id = f.id,
      type_params = f.type_params,
      args = new_args,
      ret_type = new_ret,
      body = f.body,
      export_flag = f.export_flag,
      pos = f.pos
    });
    fi <- fi + 1;
  }

  let new_trait_impls = Vec::mk ['m, IrTraitImpl 'm] mod_reg;
  let mod_trait_impls = mod_in.trait_impls;
  let tin = mod_trait_impls.size ();
  let tii = 0;
  for tii < tin {
    let ti = mod_trait_impls.get tii;
    let new_methods = Vec::mk ['m, IrFunction 'm] mod_reg;
    let ti_methods = ti.methods;
    let mn = ti_methods.size ();
    let mi = 0;
    for mi < mn {
      let m = ti_methods.get mi;
      let m_args = m.args;
      let new_args = rewrite_args_for_anonym (mod_reg, &m_args, m.export_flag, &anonymous_types, &empty_mu, &empty_reg_vars);
      let new_ret = record_anonymous_types (mod_reg, &(m.ret_type), m.export_flag, &anonymous_types, &empty_mu, &empty_reg_vars);
      new_methods.push (struct {
        id = m.id,
        type_params = m.type_params,
        args = new_args,
        ret_type = new_ret,
        body = m.body,
        export_flag = m.export_flag,
        pos = m.pos
      });
      mi <- mi + 1;
    }
    new_trait_impls.push (struct {
      case_val = ti.case_val,
      type_params = ti.type_params,
      trait_type = ti.trait_type,
      type_name = ti.type_name,
      methods = new_methods,
      is_extern = ti.is_extern,
      pos = ti.pos
    });
    tii <- tii + 1;
  }

  let final_decls = Vec::mk ['m, IrDecl 'm] mod_reg;
  let ri = 0;
  for ri < dn {
    let s = decl_anon_starts.get ri;
    let e = decl_anon_ends.get ri;
    let k = s;
    for k < e {
      let h = anonymous_types.order.get k;
      match anonymous_types.types.get (&h) {
        some a => {
          final_decls.push a.alias_decl;
          ()
        },
        none _ => ()
      }
      k <- k + 1;
    }
    final_decls.push (rewritten_decls.get ri);
    ri <- ri + 1;
  }
  let total_anons = anonymous_types.order.size ();
  let ak = after_decls_anon_count;
  for ak < total_anons {
    let h = anonymous_types.order.get ak;
    match anonymous_types.types.get (&h) {
      some a => {
        final_decls.push a.alias_decl;
        ()
      },
      none _ => ()
    }
    ak <- ak + 1;
  }

  struct {
    module_id = mod_in.module_id,
    mod_imports = mod_in.mod_imports,
    mod_impls = mod_in.mod_impls,
    mod_flags = mod_in.mod_flags,
    import_decls = new_import_decls,
    decls = final_decls,
    trait_impls = new_trait_impls,
    functions = new_functions
  }
}
}
