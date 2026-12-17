implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.compiler.ir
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

scope ['m: Region](mod_reg: RegionHandle 'm) {
fn gen_name_type(
  typ: IrType 'm,
  export_flag: bool,
  anonymous_types: &Map 'm (String 'm) (AnonymousType 'm),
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

  match anonymous_types.get (&hash) {
    some cur => {
      if export_flag && !cur.alias_decl.export_flag {
        let updated_decl = struct {
          data = cur.alias_decl.data,
          module_id = cur.alias_decl.module_id,
          export_flag = true,
          pos = cur.alias_decl.pos
        };
        anonymous_types.insert (hash, struct {
          name_type = cur.name_type,
          alias_decl = updated_decl
        });
        ()
      }
    },
    none _ => {
      let new_decl = IrDecl::new_alias (name, decl_kind, decl_type, export_flag);
      anonymous_types.insert (hash, struct {
        name_type = IrType::new_name name,
        alias_decl = new_decl
      });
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
  anonymous_types: &Map 'm (String 'm) (AnonymousType 'm),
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
  anonymous_types: &Map 'm (String 'm) (AnonymousType 'm),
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
  anonymous_types: &Map 'm (String 'm) (AnonymousType 'm)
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
        pos = d.pos
      }
    },
    _ => {
      let r = *d;
      r
    }
  }
}

fn topo_sort_alias_decls(decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let n = decls.size ();
  let nodes_by_name = Map::mk mod_reg;
  let decl_refs = Vec::mk mod_reg;
  let adj = Vec::mk mod_reg;
  let in_degree = Vec::mk mod_reg;

  let i = 0;
  for i < n {
    let d = decls.get i;
    let refs = Set::mk mod_reg;
    match d.data {
      alias_decl ad => {
        nodes_by_name.insert (ad.id, i);
        ad.typ.get_free_names (&refs);
      },
      _ => {
        nodes_by_name.insert ("", i);
        ()
      }
    }
    decl_refs.push refs;
    adj.push (Vec::mk mod_reg);
    in_degree.push 0;
    i <- i + 1;
  }

  let j = 0;
  for j < n {
    let d = decls.get j;
    match d.data {
      alias_decl ad => {
        let is_anonym = ad.id.starts_with "anonymous::__anonym_";
        let refs_set = decl_refs.get j;
        let ref_names = refs_set.values ();
        let rn = ref_names.size ();
        let ri = 0;
        for ri < rn {
          let ref_name = ref_names.get ri;
          match nodes_by_name.get (&ref_name) {
            some target_idx => {
              if target_idx != j {
                let skip = false;
                if is_anonym {
                  let target_decl = decls.get target_idx;
                  match target_decl.data {
                    alias_decl tad => {
                      if tad.typ.is_mu_alias () {
                        let target_refs = decl_refs.get target_idx;
                        if target_refs.contains (&(ad.id)) {
                          skip <- true;
                        }
                      }
                      ()
                    },
                    _ => ()
                  }
                }
                if !skip {
                  let target_adj = adj.get target_idx;
                  target_adj.push j;
                  in_degree.set (j, in_degree.get j + 1);
                }
              }
            },
            none _ => ()
          }
          ri <- ri + 1;
        }
      },
      _ => ()
    }
    j <- j + 1;
  }

  let zero_queue = Vec::mk mod_reg;
  let k = 0;
  for k < n {
    if in_degree.get k == 0 {
      zero_queue.push k;
      ()
    }
    k <- k + 1;
  }

  let sorted = Vec::mk mod_reg;
  let q_len = zero_queue.size ();
  for q_len > 0 {
    q_len <- q_len - 1;
    let u = zero_queue.get q_len;
    sorted.push (decls.get u);
    let neighbors = adj.get u;
    let nn = neighbors.size ();
    let ni = 0;
    for ni < nn {
      let v = neighbors.get ni;
      let deg = in_degree.get v - 1;
      in_degree.set (v, deg);
      if deg == 0 {
        if q_len < zero_queue.size () {
          zero_queue.set (q_len, v);
        } else {
          zero_queue.push v;
          ()
        }
        q_len <- q_len + 1;
      }
      ni <- ni + 1;
    }
  }

  if sorted.size () != n {
    return *decls;
  }
  sorted
}

fn topo_sort_decls(decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let name_decls = Vec::mk mod_reg;
  let alias_decls = Vec::mk mod_reg;
  let trait_decls = Vec::mk mod_reg;
  let term_decls = Vec::mk mod_reg;

  let n = decls.size ();
  let i = 0;
  for i < n {
    let d = decls.get i;
    match d.data {
      name_decl _ => { name_decls.push d; () },
      alias_decl _ => { alias_decls.push d; () },
      trait_decl _ => { trait_decls.push d; () },
      term_decl _ => { term_decls.push d; () },
      impl_decl _ => ()
    }
    i <- i + 1;
  }

  let sorted_aliases = topo_sort_alias_decls (mod_reg, &alias_decls);
  let out = Vec::mk mod_reg;
  let idx = 0;
  for idx < name_decls.size () {
    out.push (name_decls.get idx);
    idx <- idx + 1;
  }
  idx <- 0;
  for idx < sorted_aliases.size () {
    out.push (sorted_aliases.get idx);
    idx <- idx + 1;
  }
  idx <- 0;
  for idx < trait_decls.size () {
    out.push (trait_decls.get idx);
    idx <- idx + 1;
  }
  idx <- 0;
  for idx < term_decls.size () {
    out.push (term_decls.get idx);
    idx <- idx + 1;
  }
  out
}

fn rewrite_decl_for_anonym(
  d: &IrDecl 'm,
  anonymous_types: &Map 'm (String 'm) (AnonymousType 'm),
  empty_mu: &Map 'm (String 'm) (IrType 'm)
) -> IrDecl 'm {
  match d.data {
    term_decl td => IrDecl::new_term (
      td.id,
      record_anonymous_types (mod_reg, &(td.typ), d.export_flag, anonymous_types, empty_mu, &(Set::mk mod_reg)),
      d.export_flag,
      d.pos
    ),
    alias_decl _ => record_anonymous_types_in_alias (mod_reg, d, anonymous_types),
    trait_decl td => {
      let new_methods = Vec::mk ['m, IrSignature 'm] mod_reg;
      let td_methods = td.methods;
      let mn = td_methods.size ();
      let mi = 0;
      for mi < mn {
        let m = td_methods.get mi;
        let new_args = Vec::mk mod_reg;
        let m_args = m.args;
        let an = m_args.size ();
        let ai = 0;
        for ai < an {
          let a = m_args.get ai;
          new_args.push (struct {
            id = a.id,
            typ = record_anonymous_types (mod_reg, &(a.typ), d.export_flag, anonymous_types, empty_mu, &(Set::mk mod_reg))
          });
          ai <- ai + 1;
        }
        let new_ret = record_anonymous_types (mod_reg, &(m.ret_type), d.export_flag, anonymous_types, empty_mu, &(Set::mk mod_reg));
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
      out
    },
    _ => {
      let r = *d;
      r
    }
  }
}

pub fn record_anonymous_types_from_module(mod_in: &IrTypedModule 'm) -> IrTypedModule 'm {
  let anonymous_types = Map::mk mod_reg;
  let empty_mu = Map::mk mod_reg;

  let new_decls = Vec::mk mod_reg;
  let mod_decls = mod_in.decls;
  let dn = mod_decls.size ();
  let di = 0;
  for di < dn {
    let d = mod_decls.get di;
    new_decls.push (rewrite_decl_for_anonym (mod_reg, &d, &anonymous_types, &empty_mu));
    di <- di + 1;
  }

  let new_functions = Vec::mk ['m, IrFunction 'm] mod_reg;
  let mod_functions = mod_in.functions;
  let fn_len = mod_functions.size ();
  let fi = 0;
  for fi < fn_len {
    let f = mod_functions.get fi;
    let new_args = Vec::mk mod_reg;
    let f_args = f.args;
    let an = f_args.size ();
    let ai = 0;
    for ai < an {
      let a = f_args.get ai;
      new_args.push (struct {
        id = a.id,
        typ = record_anonymous_types (mod_reg, &(a.typ), f.export_flag, &anonymous_types, &empty_mu, &(Set::mk mod_reg))
      });
      ai <- ai + 1;
    }
    let new_ret = record_anonymous_types (mod_reg, &(f.ret_type), f.export_flag, &anonymous_types, &empty_mu, &(Set::mk mod_reg));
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
      let new_args = Vec::mk mod_reg;
      let m_args = m.args;
      let an = m_args.size ();
      let ai = 0;
      for ai < an {
        let a = m_args.get ai;
        new_args.push (struct {
          id = a.id,
          typ = record_anonymous_types (mod_reg, &(a.typ), m.export_flag, &anonymous_types, &empty_mu, &(Set::mk mod_reg))
        });
        ai <- ai + 1;
      }
      let new_ret = record_anonymous_types (mod_reg, &(m.ret_type), m.export_flag, &anonymous_types, &empty_mu, &(Set::mk mod_reg));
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
      pos = ti.pos
    });
    tii <- tii + 1;
  }

  let anon_keys = anonymous_types.keys ();
  anon_keys.sort ();
  let akn = anon_keys.size ();
  let aki = 0;
  for aki < akn {
    let k = anon_keys.get aki;
    match anonymous_types.get (&k) {
      some a => {
        new_decls.push a.alias_decl;
        ()
      },
      none _ => ()
    }
    aki <- aki + 1;
  }

  let sorted_decls = topo_sort_decls (mod_reg, &new_decls);
  struct {
    module_id = mod_in.module_id,
    mod_imports = mod_in.mod_imports,
    mod_impls = mod_in.mod_impls,
    mod_flags = mod_in.mod_flags,
    import_decls = mod_in.import_decls,
    ffi_decls = mod_in.ffi_decls,
    decls = sorted_decls,
    trait_impls = new_trait_impls,
    functions = new_functions
  }
}
}
