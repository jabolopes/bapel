implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

fn collect_region_vars ['m: Region](mod_reg: RegionHandle 'm, typ: &IrType 'm, out: &Set 'm stl::string) -> () {
  match typ.data {
    app_t a => {
      let fun: IrType 'm = typ.app_fun ();
      let args: Vec 'm (IrType 'm) = typ.app_args mod_reg;
      let bn: stl::string = fun.base_name ();
      if (bn.view () == "RegionPtr" || bn.view () == "RegionMutPtr" || bn.view () == "RegionHandle") && args.size () >= 1 {
        let r0: IrType 'm = args.get 0;
        match r0.data {
          var_t rv => { out.insert (stl::string::from_view (rv.view ())); () },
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
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        collect_region_vars ['m] (mod_reg,f.typ.as_raw (), out);
        i <- i + 1;
      }
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        collect_region_vars ['m] (mod_reg,&e, out);
        i <- i + 1;
      }
    },
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        collect_region_vars ['m] (mod_reg,tag.typ.as_raw (), out);
        i <- i + 1;
      }
    },
    _ => ()
  }
}

scope ['m: Region](mod_reg: RegionHandle 'm) {
pub fn gen_name_type(
  typ: IrType 'm,
  export_flag: bool,
  anonymous_types: &Map 'm stl::string (AnonymousType 'm),
  outer_reg_vars: &Set 'm stl::string
) -> IrType 'm {
  let bound: Vec 'm stl::string = Vec::mk ['m, stl::string] mod_reg;
  let free_set: Set 'm stl::string = Set::mk ['m, stl::string] mod_reg;
  typ.collect_free_vars (&bound, &free_set);
  let free_vars: Vec 'm stl::string = free_set.values ();
  free_vars.sort ();
  let reg_vars: Set 'm stl::string = Set::mk ['m, stl::string] mod_reg;
  collect_region_vars ['m] (mod_reg,&typ, &reg_vars);

  let decl_type: IrType 'm = typ;
  let decl_kind: IrKind 'm = IrKind::new_type ();
  let n: i64 = free_vars.size ();
  let i: i64 = n - 1;
  for i >= 0 {
    let fv: stl::string = free_vars.get i;
    let fk: IrKind 'm = if reg_vars.contains &fv || outer_reg_vars.contains &fv { IrKind::new_region () } else { IrKind::new_type () };
    decl_type <- IrType::new_lambda (mod_reg, String::from_view (mod_reg, fv.view ()), fk, decl_type);
    decl_kind <- IrKind::new_arrow (mod_reg, fk, decl_kind);
    i <- i - 1;
  }

  let type_str: stl::string = ir_type_to_string (&decl_type);
  let hash: stl::string = fnv1a_hash_str (type_str.view ());
  let name: stl::string = stl::string::from_view "__anonym_";
  name.append (hash.view ());

  let existing: Optional (AnonymousType 'm) = anonymous_types.get (&hash);
  if existing.has_value () {
    let cur: AnonymousType 'm = existing.get_value ();
    if export_flag && !cur.alias_decl.export_flag {
      let updated_decl: IrDecl 'm = struct {
        data = cur.alias_decl.data,
        export_flag = true,
        pos = cur.alias_decl.pos
      };
      anonymous_types.insert (hash, struct {
        name_type = cur.name_type,
        alias_decl = updated_decl
      });
      ()
    }
  } else {
    let new_decl: IrDecl 'm = IrDecl::new_alias (String::from_view (mod_reg, name.view ()), decl_kind, decl_type, export_flag);
    anonymous_types.insert (hash, struct {
      name_type = IrType::new_name (String::from_view (mod_reg, name.view ())),
      alias_decl = new_decl
    });
    ()
  }

  let ref_t: IrType 'm = IrType::new_name (String::from_view (mod_reg, name.view ()));
  let j: i64 = 0;
  for j < n {
    let fv: stl::string = free_vars.get j;
    ref_t <- IrType::new_app (mod_reg, ref_t, IrType::new_var (String::from_view (mod_reg, fv.view ())));
    j <- j + 1;
  }
  ref_t
}

fn map_type_for_anonym(
  typ: &IrType 'm,
  export_flag: bool,
  anonymous_types: &Map 'm stl::string (AnonymousType 'm),
  mu_subst: &Map 'm stl::string (IrType 'm),
  reg_vars: &Set 'm stl::string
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
      let new_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      for bi < bn {
        let b: IrType 'm = fa.param.bounds.get bi;
        new_bounds.push (record_anonymous_types (mod_reg, &b, export_flag, anonymous_types, mu_subst, reg_vars));
        bi <- bi + 1;
      }
      let new_param: TypeParam 'm (IrType 'm) = struct {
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
      let new_fields: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] mod_reg;
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        new_fields.push (struct {
          id = f.id,
          typ = mod_reg.alloc (record_anonymous_types (mod_reg, f.typ.as_raw (), export_flag, anonymous_types, mu_subst, reg_vars))
        });
        i <- i + 1;
      }
      IrType::new_struct new_fields
    },
    tuple_t elems => {
      let new_elems: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        new_elems.push (record_anonymous_types (mod_reg, &e, export_flag, anonymous_types, mu_subst, reg_vars));
        i <- i + 1;
      }
      IrType::new_tuple new_elems
    },
    variant_t tags => {
      let new_tags: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] mod_reg;
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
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

pub fn record_anonymous_types(typ: &IrType 'm,
  export_flag: bool,
  anonymous_types: &Map 'm stl::string (AnonymousType 'm),
  mu_subst: &Map 'm stl::string (IrType 'm),
  reg_vars: &Set 'm stl::string
) -> IrType 'm {
  let mapped: IrType 'm = map_type_for_anonym (mod_reg, typ, export_flag, anonymous_types, mu_subst, reg_vars);

  match mapped.data {
    struct_t _ => {
      let keys: Vec 'm stl::string = mu_subst.keys ();
      let kn: i64 = keys.size ();
      let ki: i64 = 0;
      for ki < kn {
        let k: stl::string = keys.get ki;
        let opt_t: Optional (IrType 'm) = mu_subst.get (&k);
        if opt_t.has_value () {
          let target: IrType 'm = opt_t.get_value ();
          mapped <- mapped.substitute_var (mod_reg, &k, &target);
        }
        ki <- ki + 1;
      }
      gen_name_type (mod_reg, mapped, export_flag, anonymous_types, reg_vars)
    },
    _ => mapped
  }
}

pub fn record_anonymous_types_in_alias(
  d: &IrDecl 'm,
  anonymous_types: &Map 'm stl::string (AnonymousType 'm)
) -> IrDecl 'm {
  match d.data {
    alias_decl ad => {
      let lambda_vars: Vec 'm stl::string = Vec::mk ['m, stl::string] mod_reg;
      let lambda_kinds: Vec 'm (IrKind 'm) = Vec::mk ['m, IrKind 'm] mod_reg;
      let cur: IrType 'm = ad.typ;
      let peeling: bool = true;
      for peeling {
        match cur.data {
          lambda_t l => {
            lambda_vars.push (stl::string::from_view (l.var.view ()));
            lambda_kinds.push l.kind;
            cur <- *(l.body.as_raw ());
          },
          _ => {
            peeling <- false;
          }
        }
      }

      let self_type: IrType 'm = IrType::new_name (String::from_view (mod_reg, ad.id.view ()));
      let ln: i64 = lambda_vars.size ();
      let li: i64 = 0;
      for li < ln {
        let lv: stl::string = lambda_vars.get li;
        self_type <- IrType::new_app (mod_reg, self_type, IrType::new_var (String::from_view (mod_reg, lv.view ())));
        li <- li + 1;
      }

      let reg_vars: Set 'm stl::string = Set::mk ['m, stl::string] mod_reg;
      let rli: i64 = 0;
      for rli < ln {
        let lk: IrKind 'm = lambda_kinds.get rli;
        if lk.is_region_kind () {
          reg_vars.insert (lambda_vars.get rli);
          ()
        }
        rli <- rli + 1;
      }
      let mu_subst: Map 'm stl::string (IrType 'm) = Map::mk ['m, stl::string, IrType 'm] mod_reg;
      let has_mu: bool = false;
      let mu_var: stl::string = stl::string::from_view "";
      let mu_kind: IrKind 'm = IrKind::new_type ();
      match cur.data {
        mu_t m => {
          has_mu <- true;
          mu_var <- stl::string::from_view (m.var.view ());
          mu_kind <- m.kind;
          mu_subst.insert (stl::string::from_view (m.var.view ()), self_type);
          cur <- *(m.body.as_raw ());
        },
        _ => ()
      }

      match cur.data {
        struct_t fields => {
          let new_fields: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] mod_reg;
          let fn_len: i64 = fields.size ();
          let fi: i64 = 0;
          for fi < fn_len {
            let f: NamedType 'm (IrType 'm) = fields.get fi;
            let mapped_ft: IrType 'm = record_anonymous_types (mod_reg, f.typ.as_raw (), d.export_flag, anonymous_types, &mu_subst, &reg_vars);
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
        cur <- IrType::new_mu (mod_reg, String::from_view (mod_reg, mu_var.view ()), mu_kind, cur);
      }
      let ri: i64 = ln - 1;
      for ri >= 0 {
        let lv: stl::string = lambda_vars.get ri;
        let lk: IrKind 'm = lambda_kinds.get ri;
        cur <- IrType::new_lambda (mod_reg, String::from_view (mod_reg, lv.view ()), lk, cur);
        ri <- ri - 1;
      }
      let updated: IrDecl 'm = IrDecl::new_alias (ad.id, ad.kind, cur, d.export_flag);
      struct {
        data = updated.data,
        export_flag = d.export_flag,
        pos = d.pos
      }
    },
    _ => {
      let r: IrDecl 'm = *d;
      r
    }
  }
}

pub fn topo_sort_alias_decls(decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let n: i64 = decls.size ();
  let nodes_by_name: Map 'm stl::string i64 = Map::mk ['m, stl::string, i64] mod_reg;
  let decl_refs: Vec 'm (Set 'm stl::string) = Vec::mk ['m, Set 'm stl::string] mod_reg;
  let adj: Vec 'm (Vec 'm i64) = Vec::mk ['m, Vec 'm i64] mod_reg;
  let in_degree: Vec 'm i64 = Vec::mk ['m, i64] mod_reg;

  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    let refs: Set 'm stl::string = Set::mk ['m, stl::string] mod_reg;
    match d.data {
      alias_decl ad => {
        nodes_by_name.insert (stl::string::from_view (ad.id.view ()), i);
        ad.typ.get_free_names (&refs);
      },
      _ => {
        nodes_by_name.insert (stl::string::from_view "", i);
        ()
      }
    }
    decl_refs.push refs;
    adj.push (Vec::mk ['m, i64] mod_reg);
    in_degree.push 0;
    i <- i + 1;
  }

  let j: i64 = 0;
  for j < n {
    let d: IrDecl 'm = decls.get j;
    match d.data {
      alias_decl ad => {
        let is_anonym: bool = ad.id.starts_with "__anonym_";
        let refs_set: Set 'm stl::string = decl_refs.get j;
        let ref_names: Vec 'm stl::string = refs_set.values ();
        let rn: i64 = ref_names.size ();
        let ri: i64 = 0;
        for ri < rn {
          let ref_name: stl::string = ref_names.get ri;
          let opt_idx: Optional i64 = nodes_by_name.get (&ref_name);
          if opt_idx.has_value () {
            let target_idx: i64 = opt_idx.get_value ();
            if target_idx != j {
              let skip: bool = false;
              if is_anonym {
                let target_decl: IrDecl 'm = decls.get target_idx;
                match target_decl.data {
                  alias_decl tad => {
                    if tad.typ.is_mu_alias () {
                      let target_refs: Set 'm stl::string = decl_refs.get target_idx;
                      let ad_id_s: stl::string = stl::string::from_view (ad.id.view ());
                      if target_refs.contains (&ad_id_s) {
                        skip <- true;
                      }
                    }
                    ()
                  },
                  _ => ()
                }
              }
              if !skip {
                let target_adj: Vec 'm i64 = adj.get target_idx;
                target_adj.push j;
                in_degree.set (j, in_degree.get j + 1);
              }
            }
          }
          ri <- ri + 1;
        }
      },
      _ => ()
    }
    j <- j + 1;
  }

  let zero_queue: Vec 'm i64 = Vec::mk ['m, i64] mod_reg;
  let k: i64 = 0;
  for k < n {
    if in_degree.get k == 0 {
      zero_queue.push k;
      ()
    }
    k <- k + 1;
  }

  let sorted: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let q_len: i64 = zero_queue.size ();
  for q_len > 0 {
    q_len <- q_len - 1;
    let u: i64 = zero_queue.get q_len;
    sorted.push (decls.get u);
    let neighbors: Vec 'm i64 = adj.get u;
    let nn: i64 = neighbors.size ();
    let ni: i64 = 0;
    for ni < nn {
      let v: i64 = neighbors.get ni;
      let deg: i64 = in_degree.get v - 1;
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

pub fn topo_sort_decls(decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let name_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let alias_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let trait_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let term_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;

  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    match d.data {
      name_decl _ => { name_decls.push d; () },
      alias_decl _ => { alias_decls.push d; () },
      trait_decl _ => { trait_decls.push d; () },
      term_decl _ => { term_decls.push d; () },
      impl_decl _ => ()
    }
    i <- i + 1;
  }

  let sorted_aliases: Vec 'm (IrDecl 'm) = topo_sort_alias_decls (mod_reg, &alias_decls);
  let out: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let idx: i64 = 0;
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
  anonymous_types: &Map 'm stl::string (AnonymousType 'm),
  empty_mu: &Map 'm stl::string (IrType 'm)
) -> IrDecl 'm {
  match d.data {
    term_decl td => IrDecl::new_term (
      td.id,
      record_anonymous_types (mod_reg, &(td.typ), d.export_flag, anonymous_types, empty_mu, &(Set::mk ['m, stl::string] mod_reg)),
      d.export_flag,
      d.pos
    ),
    alias_decl _ => record_anonymous_types_in_alias (mod_reg, d, anonymous_types),
    trait_decl td => {
      let new_methods: Vec 'm (IrSignature 'm) = Vec::mk ['m, IrSignature 'm] mod_reg;
      let td_methods: Vec 'm (IrSignature 'm) = td.methods;
      let mn: i64 = td_methods.size ();
      let mi: i64 = 0;
      for mi < mn {
        let m: IrSignature 'm = td_methods.get mi;
        let new_args: Vec 'm (FunctionArg 'm) = Vec::mk ['m, FunctionArg 'm] mod_reg;
        let m_args: Vec 'm (FunctionArg 'm) = m.args;
        let an: i64 = m_args.size ();
        let ai: i64 = 0;
        for ai < an {
          let a: FunctionArg 'm = m_args.get ai;
          new_args.push (struct {
            id = a.id,
            typ = record_anonymous_types (mod_reg, &(a.typ), d.export_flag, anonymous_types, empty_mu, &(Set::mk ['m, stl::string] mod_reg))
          });
          ai <- ai + 1;
        }
        let new_ret: IrType 'm = record_anonymous_types (mod_reg, &(m.ret_type), d.export_flag, anonymous_types, empty_mu, &(Set::mk ['m, stl::string] mod_reg));
        new_methods.push (struct {
          id = m.id,
          type_params = m.type_params,
          args = new_args,
          ret_type = new_ret
        });
        mi <- mi + 1;
      }
      IrDecl::new_trait (td.id, td.type_params, new_methods, d.export_flag, d.pos)
    },
    _ => {
      let r: IrDecl 'm = *d;
      r
    }
  }
}

pub fn record_anonymous_types_from_module(mod_in: &IrTypedModule 'm) -> IrTypedModule 'm {
  let anonymous_types: Map 'm stl::string (AnonymousType 'm) = Map::mk ['m, stl::string, AnonymousType 'm] mod_reg;
  let empty_mu: Map 'm stl::string (IrType 'm) = Map::mk ['m, stl::string, IrType 'm] mod_reg;

  let new_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let mod_decls: Vec 'm (IrDecl 'm) = mod_in.decls;
  let dn: i64 = mod_decls.size ();
  let di: i64 = 0;
  for di < dn {
    let d: IrDecl 'm = mod_decls.get di;
    new_decls.push (rewrite_decl_for_anonym (mod_reg, &d, &anonymous_types, &empty_mu));
    di <- di + 1;
  }

  let new_functions: Vec 'm (IrFunction 'm) = Vec::mk ['m, IrFunction 'm] mod_reg;
  let mod_functions: Vec 'm (IrFunction 'm) = mod_in.functions;
  let fn_len: i64 = mod_functions.size ();
  let fi: i64 = 0;
  for fi < fn_len {
    let f: IrFunction 'm = mod_functions.get fi;
    let new_args: Vec 'm (FunctionArg 'm) = Vec::mk ['m, FunctionArg 'm] mod_reg;
    let f_args: Vec 'm (FunctionArg 'm) = f.args;
    let an: i64 = f_args.size ();
    let ai: i64 = 0;
    for ai < an {
      let a: FunctionArg 'm = f_args.get ai;
      new_args.push (struct {
        id = a.id,
        typ = record_anonymous_types (mod_reg, &(a.typ), f.export_flag, &anonymous_types, &empty_mu, &(Set::mk ['m, stl::string] mod_reg))
      });
      ai <- ai + 1;
    }
    let new_ret: IrType 'm = record_anonymous_types (mod_reg, &(f.ret_type), f.export_flag, &anonymous_types, &empty_mu, &(Set::mk ['m, stl::string] mod_reg));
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

  let new_trait_impls: Vec 'm (IrTraitImpl 'm) = Vec::mk ['m, IrTraitImpl 'm] mod_reg;
  let mod_trait_impls: Vec 'm (IrTraitImpl 'm) = mod_in.trait_impls;
  let tin: i64 = mod_trait_impls.size ();
  let tii: i64 = 0;
  for tii < tin {
    let ti: IrTraitImpl 'm = mod_trait_impls.get tii;
    let new_methods: Vec 'm (IrFunction 'm) = Vec::mk ['m, IrFunction 'm] mod_reg;
    let ti_methods: Vec 'm (IrFunction 'm) = ti.methods;
    let mn: i64 = ti_methods.size ();
    let mi: i64 = 0;
    for mi < mn {
      let m: IrFunction 'm = ti_methods.get mi;
      let new_args: Vec 'm (FunctionArg 'm) = Vec::mk ['m, FunctionArg 'm] mod_reg;
      let m_args: Vec 'm (FunctionArg 'm) = m.args;
      let an: i64 = m_args.size ();
      let ai: i64 = 0;
      for ai < an {
        let a: FunctionArg 'm = m_args.get ai;
        new_args.push (struct {
          id = a.id,
          typ = record_anonymous_types (mod_reg, &(a.typ), m.export_flag, &anonymous_types, &empty_mu, &(Set::mk ['m, stl::string] mod_reg))
        });
        ai <- ai + 1;
      }
      let new_ret: IrType 'm = record_anonymous_types (mod_reg, &(m.ret_type), m.export_flag, &anonymous_types, &empty_mu, &(Set::mk ['m, stl::string] mod_reg));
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

  let anon_keys: Vec 'm stl::string = anonymous_types.keys ();
  anon_keys.sort ();
  let akn: i64 = anon_keys.size ();
  let aki: i64 = 0;
  for aki < akn {
    let k: stl::string = anon_keys.get aki;
    let opt_a: Optional (AnonymousType 'm) = anonymous_types.get (&k);
    if opt_a.has_value () {
      let a: AnonymousType 'm = opt_a.get_value ();
      new_decls.push a.alias_decl;
      ()
    }
    aki <- aki + 1;
  }

  let sorted_decls: Vec 'm (IrDecl 'm) = topo_sort_decls (mod_reg, &new_decls);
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
