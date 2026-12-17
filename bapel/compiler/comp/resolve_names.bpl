implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.compiler.ir
}

fn is_builtin_type ['r: Region](name: String 'r) -> bool {
  name == "bool" || name == "i8" || name == "i16" || name == "i32" ||
  name == "i64" || name == "f32" || name == "f64" || name == "void" ||
  name == "Static" || name == "Global" || name == "RegionHandle" ||
  name == "RegionPtr" || name == "RegionMutPtr" || name == "Self"
}

fn is_builtin_term ['r: Region](name: String 'r) -> bool {
  name == "true" || name == "false" ||
  name == "||" || name == "&&" || name == "!=" || name == "==" ||
  name == ">" || name == ">=" || name == "<" || name == "<=" ||
  name == "+" || name == "-" || name == "*" || name == "/" || name == "!" ||
  name == "ifthen" || name == "ifelse"
}

type ResolveEnv ['m: Region, 'r: Region] = struct {
  mod_reg: RegionHandle 'm,
  reg: RegionHandle 'r,
  cur_mod_id: String 'm,
  local_types: Map 'r (String 'r) bool,
  local_terms: Map 'r (String 'r) bool,
  imp_types: Map 'r (String 'r) (String 'm),
  imp_terms: Map 'r (String 'r) (String 'm),
  tscope: Vec 'r (String 'm),
  vscope: Vec 'r (String 'm)
}

fn scope_contains ['m: Region, 'r: Region](scope_vec: &Vec 'r (String 'm), name: String 'm) -> bool {
  let n = scope_vec.size ();
  let i = n - 1;
  for i >= 0 {
    if scope_vec.get i == name {
      return true;
    }
    i <- i - 1;
  }
  false
}

fn pop_scope_to ['m: Region, 'r: Region](scope_vec: &Vec 'r (String 'm), target_len: i64) -> () {
  for scope_vec.size () > target_len {
    scope_vec.pop_back ();
  }
}

fn resolve_type_symbol ['m: Region, 'r: Region](env: &ResolveEnv 'm 'r, sym: IrSymbol 'm) -> IrSymbol 'm {
  if !(sym.module_id.empty ()) {
    return sym;
  }
  if is_builtin_type sym.name || scope_contains (&(env.tscope), sym.name) {
    return sym;
  }
  let key = String::from_view (env.reg, sym.name);
  match env.local_types.get (&key) {
    some is_int => {
      return IrSymbol::resolved (env.cur_mod_id, sym.name, is_int);
    },
    none _ => ()
  }
  match env.imp_types.get (&key) {
    some imp_mod => {
      return IrSymbol::resolved (imp_mod, sym.name, false);
    },
    none _ => ()
  }
  IrSymbol::resolved ("__unresolved", sym.name, false)
}

fn resolve_term_symbol ['m: Region, 'r: Region](env: &ResolveEnv 'm 'r, sym: IrSymbol 'm) -> IrSymbol 'm {
  if !(sym.module_id.empty ()) {
    return sym;
  }
  if is_builtin_term sym.name || scope_contains (&(env.vscope), sym.name) {
    return sym;
  }
  let key = String::from_view (env.reg, sym.name);
  match env.local_terms.get (&key) {
    some is_int => {
      return IrSymbol::resolved (env.cur_mod_id, sym.name, is_int);
    },
    none _ => ()
  }
  match env.imp_terms.get (&key) {
    some imp_mod => {
      return IrSymbol::resolved (imp_mod, sym.name, false);
    },
    none _ => ()
  }
  IrSymbol::resolved ("__unresolved", sym.name, false)
}

fn resolve_type_param ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  tp: TypeParam 'm (IrType 'm)
) -> TypeParam 'm (IrType 'm) {
  let nb = tp.bounds.size ();
  if nb == 0 {
    return tp;
  }
  let new_bounds = Vec::mk env.mod_reg;
  let i = 0;
  for i < nb {
    new_bounds.push (resolve_type (env, tp.bounds.get i));
    i <- i + 1;
  }
  struct {
    var = tp.var,
    kind = tp.kind,
    bounds = new_bounds
  }
}

fn resolve_type ['m: Region, 'r: Region](env: &ResolveEnv 'm 'r, typ: IrType 'm) -> IrType 'm {
  let pos = typ.pos;
  match typ.data {
    name_t sym => {
      let rsym = resolve_type_symbol (env, sym);
      IrType::mk (variant { (IrTypeData 'm (IrType 'm)) name_t = rsym }, pos)
    },
    app_t a => {
      let rf = resolve_type (env, a.fun.get ());
      let ra = resolve_type (env, a.arg.get ());
      let out = IrType::new_app (env.mod_reg, rf, ra);
      IrType::mk (out.data, pos)
    },
    array_t a => {
      let re = resolve_type (env, a.elem.get ());
      let out = IrType::new_array (env.mod_reg, re, a.size);
      IrType::mk (out.data, pos)
    },
    fun_t f => {
      let ra = resolve_type (env, f.arg.get ());
      let rr = resolve_type (env, f.ret.get ());
      let out = IrType::new_fun (env.mod_reg, ra, rr);
      IrType::mk (out.data, pos)
    },
    forall_t f => {
      let rtp = resolve_type_param (env, f.param);
      let saved = env.tscope.size ();
      env.tscope.push rtp.var;
      let rb = resolve_type (env, f.body.get ());
      pop_scope_to (&(env.tscope), saved);
      let out = IrType::new_forall (env.mod_reg, rtp, rb);
      IrType::mk (out.data, pos)
    },
    lambda_t l => {
      let saved = env.tscope.size ();
      env.tscope.push l.var;
      let rb = resolve_type (env, l.body.get ());
      pop_scope_to (&(env.tscope), saved);
      let out = IrType::new_lambda (env.mod_reg, l.var, l.kind, rb);
      IrType::mk (out.data, pos)
    },
    mu_t m => {
      let saved = env.tscope.size ();
      env.tscope.push m.var;
      let rb = resolve_type (env, m.body.get ());
      pop_scope_to (&(env.tscope), saved);
      let out = IrType::new_mu (env.mod_reg, m.var, m.kind, rb);
      IrType::mk (out.data, pos)
    },
    struct_t fields => {
      let nf = fields.size ();
      let new_fields = Vec::mk ['m, NamedType 'm (IrType 'm)] env.mod_reg;
      let i = 0;
      for i < nf {
        let f = fields.get i;
        let rt = resolve_type (env, f.typ.get ());
        new_fields.push (struct { id = f.id, typ = env.mod_reg.alloc rt });
        i <- i + 1;
      }
      IrType::mk (variant { (IrTypeData 'm (IrType 'm)) struct_t = new_fields }, pos)
    },
    tuple_t elems => {
      let ne = elems.size ();
      let new_elems = Vec::mk env.mod_reg;
      let i = 0;
      for i < ne {
        new_elems.push (resolve_type (env, elems.get i));
        i <- i + 1;
      }
      IrType::mk (variant { (IrTypeData 'm (IrType 'm)) tuple_t = new_elems }, pos)
    },
    variant_t tags => {
      let nt = tags.size ();
      let new_tags = Vec::mk env.mod_reg;
      let i = 0;
      for i < nt {
        let t = tags.get i;
        let rt = resolve_type (env, t.typ.get ());
        new_tags.push (struct { id = t.id, typ = env.mod_reg.alloc rt });
        i <- i + 1;
      }
      IrType::mk (variant { (IrTypeData 'm (IrType 'm)) variant_t = new_tags }, pos)
    },
    _ => typ
  }
}

fn resolve_opt_type ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  opt: Optional (IrType 'm)
) -> Optional (IrType 'm) {
  match opt {
    some t => Optional::some (resolve_type (env, t)),
    none _ => Optional::none ()
  }
}

fn resolve_term ['m: Region, 'r: Region](env: &ResolveEnv 'm 'r, term: IrTerm 'm) -> IrTerm 'm {
  let rtyp = resolve_opt_type (env, term.typ);
  let pos = term.pos;
  match term.data {
    var_t sym => {
      let rsym = resolve_term_symbol (env, sym);
      struct {
        data = variant { (IrTermData 'm (IrTerm 'm)) var_t = rsym },
        typ = rtyp,
        pos = pos
      }
    },
    app_term a => {
      let rf = resolve_term (env, a.fun.get ());
      let ra = resolve_term (env, a.arg.get ());
      IrTerm::new_app_term (env.mod_reg, rf, ra, rtyp, pos)
    },
    app_type a => {
      let rf = resolve_term (env, a.fun.get ());
      let ra = resolve_type (env, a.arg);
      IrTerm::new_app_type (env.mod_reg, rf, ra, rtyp, pos)
    },
    assign a => {
      let ra = resolve_term (env, a.arg.get ());
      let rr = resolve_term (env, a.ret.get ());
      IrTerm::new_assign (env.mod_reg, ra, rr, rtyp, pos)
    },
    block terms => {
      let saved = env.vscope.size ();
      let nt = terms.size ();
      let new_terms = Vec::mk env.mod_reg;
      let i = 0;
      for i < nt {
        let t = terms.get i;
        let rt = resolve_term (env, t);
        match rt.data {
          let_t l => {
            env.vscope.push l.var;
            ()
          },
          _ => ()
        }
        new_terms.push rt;
        i <- i + 1;
      }
      pop_scope_to (&(env.vscope), saved);
      IrTerm::new_block (new_terms, rtyp, pos)
    },
    injection inj => {
      let rvt = resolve_type (env, inj.variant_type);
      let rv = resolve_term (env, inj.value.get ());
      IrTerm::new_injection (env.mod_reg, rvt, inj.tag, rv, inj.tag_index, rtyp, pos)
    },
    lambda l => {
      let rarg_t = resolve_type (env, l.arg.typ);
      let saved = env.vscope.size ();
      env.vscope.push l.arg.id;
      let rb = resolve_term (env, l.body.get ());
      pop_scope_to (&(env.vscope), saved);
      let arg: FunctionArg 'm = struct { id = l.arg.id, typ = rarg_t };
      IrTerm::new_lambda (env.mod_reg, arg, rb, rtyp, pos)
    },
    let_t l => {
      let rvt = resolve_opt_type (env, l.var_type);
      let rv = resolve_term (env, l.value.get ());
      IrTerm::new_let (env.mod_reg, l.var, rvt, rv, rtyp, pos)
    },
    match_t m => {
      let rt = resolve_term (env, m.term.get ());
      let na = m.arms.size ();
      let new_arms = Vec::mk ['m, MatchArm 'm (IrTerm 'm)] env.mod_reg;
      let i = 0;
      for i < na {
        let arm = m.arms.get i;
        let saved = env.vscope.size ();
        if arm.arg != "_" {
          env.vscope.push arm.arg;
          ()
        }
        let rb = resolve_term (env, arm.body.get ());
        pop_scope_to (&(env.vscope), saved);
        new_arms.push (struct {
          tag = arm.tag,
          arg = arm.arg,
          body = env.mod_reg.alloc rb,
          index = arm.index
        });
        i <- i + 1;
      }
      IrTerm::new_match (env.mod_reg, rt, new_arms, rtyp, pos)
    },
    projection p => {
      let rt = resolve_term (env, p.term.get ());
      let rred = resolve_opt_type (env, p.reduced_type);
      IrTerm::new_projection (env.mod_reg, rt, p.label, rred, rtyp, pos)
    },
    return_t r => {
      let rr = resolve_term (env, r.get ());
      IrTerm::new_return (env.mod_reg, rr, rtyp, pos)
    },
    loop_t b => {
      let rb = resolve_term (env, b.get ());
      IrTerm::new_loop (env.mod_reg, rb, rtyp, pos)
    },
    try_t t => {
      let rt = resolve_term (env, t.get ());
      IrTerm::new_try (env.mod_reg, rt, rtyp, pos)
    },
    region_t r => {
      let saved_t = env.tscope.size ();
      let saved_v = env.vscope.size ();
      env.tscope.push r.name;
      env.vscope.push r.name;
      let rb = resolve_term (env, r.body.get ());
      pop_scope_to (&(env.tscope), saved_t);
      pop_scope_to (&(env.vscope), saved_v);
      IrTerm::new_region (env.mod_reg, r.name, r.parent, rb, rtyp, pos)
    },
    struct_t fields => {
      let nf = fields.size ();
      let new_fields = Vec::mk ['m, LabelValue 'm (IrTerm 'm)] env.mod_reg;
      let i = 0;
      for i < nf {
        let f = fields.get i;
        let rv = resolve_term (env, f.value.get ());
        new_fields.push (struct { label = f.label, value = env.mod_reg.alloc rv });
        i <- i + 1;
      }
      IrTerm::new_struct (new_fields, rtyp, pos)
    },
    tuple_t elems => {
      let ne = elems.size ();
      let new_elems = Vec::mk env.mod_reg;
      let i = 0;
      for i < ne {
        new_elems.push (resolve_term (env, elems.get i));
        i <- i + 1;
      }
      let out = IrTerm::new_tuple new_elems;
      struct { data = out.data, typ = rtyp, pos = pos }
    },
    type_abs ta => {
      let rtp = resolve_type_param (env, ta.param);
      let saved = env.tscope.size ();
      env.tscope.push rtp.var;
      let rb = resolve_term (env, ta.body.get ());
      pop_scope_to (&(env.tscope), saved);
      IrTerm::new_type_abs (env.mod_reg, rtp, rb, rtyp, pos)
    },
    _ => struct { data = term.data, typ = rtyp, pos = pos }
  }
}

fn resolve_signature ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  sig: IrSignature 'm
) -> IrSignature 'm {
  let saved_t = env.tscope.size ();
  let ntp = sig.type_params.size ();
  let new_tps = Vec::mk env.mod_reg;
  let i = 0;
  for i < ntp {
    let tp = resolve_type_param (env, sig.type_params.get i);
    env.tscope.push tp.var;
    new_tps.push tp;
    i <- i + 1;
  }
  let na = sig.args.size ();
  let new_args = Vec::mk env.mod_reg;
  let ai = 0;
  for ai < na {
    let a = sig.args.get ai;
    new_args.push (struct { id = a.id, typ = resolve_type (env, a.typ) });
    ai <- ai + 1;
  }
  let rret = resolve_type (env, sig.ret_type);
  pop_scope_to (&(env.tscope), saved_t);
  struct {
    id = sig.id,
    type_params = new_tps,
    args = new_args,
    ret_type = rret
  }
}

fn resolve_function ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  fn_val: IrFunction 'm
) -> IrFunction 'm {
  let saved_t = env.tscope.size ();
  let saved_v = env.vscope.size ();
  let ntp = fn_val.type_params.size ();
  let new_tps = Vec::mk env.mod_reg;
  let i = 0;
  for i < ntp {
    let tp = resolve_type_param (env, fn_val.type_params.get i);
    env.tscope.push tp.var;
    new_tps.push tp;
    i <- i + 1;
  }
  let na = fn_val.args.size ();
  let new_args = Vec::mk env.mod_reg;
  let ai = 0;
  for ai < na {
    let a = fn_val.args.get ai;
    new_args.push (struct { id = a.id, typ = resolve_type (env, a.typ) });
    env.vscope.push a.id;
    ai <- ai + 1;
  }
  let rret = resolve_type (env, fn_val.ret_type);
  let rbody = resolve_term (env, fn_val.body);
  pop_scope_to (&(env.vscope), saved_v);
  pop_scope_to (&(env.tscope), saved_t);
  struct {
    id = fn_val.id,
    type_params = new_tps,
    args = new_args,
    ret_type = rret,
    body = rbody,
    export_flag = fn_val.export_flag,
    pos = fn_val.pos
  }
}

fn resolve_decl ['m: Region, 'r: Region](env: &ResolveEnv 'm 'r, d: IrDecl 'm) -> IrDecl 'm {
  match d.data {
    term_decl td => {
      let rt = resolve_type (env, td.typ);
      let out = IrDecl::new_term (td.id, rt, d.export_flag, d.pos);
      struct { data = out.data, module_id = d.module_id, export_flag = d.export_flag, pos = d.pos }
    },
    alias_decl ad => {
      let rt = resolve_type (env, ad.typ);
      let out = IrDecl::new_alias (ad.id, ad.kind, rt, d.export_flag);
      struct { data = out.data, module_id = d.module_id, export_flag = d.export_flag, pos = d.pos }
    },
    trait_decl td => {
      let saved_t = env.tscope.size ();
      let ntp = td.type_params.size ();
      let new_tps = Vec::mk env.mod_reg;
      let i = 0;
      for i < ntp {
        let tp = resolve_type_param (env, td.type_params.get i);
        env.tscope.push tp.var;
        new_tps.push tp;
        i <- i + 1;
      }
      let nm = td.methods.size ();
      let new_methods = Vec::mk env.mod_reg;
      let mi = 0;
      for mi < nm {
        new_methods.push (resolve_signature (env, td.methods.get mi));
        mi <- mi + 1;
      }
      pop_scope_to (&(env.tscope), saved_t);
      let out = IrDecl::new_trait (td.id, new_tps, new_methods, d.export_flag, d.pos);
      struct { data = out.data, module_id = d.module_id, export_flag = d.export_flag, pos = d.pos }
    },
    impl_decl id => {
      let saved_t = env.tscope.size ();
      let ntp = id.type_params.size ();
      let new_tps = Vec::mk env.mod_reg;
      let i = 0;
      for i < ntp {
        let tp = resolve_type_param (env, id.type_params.get i);
        env.tscope.push tp.var;
        new_tps.push tp;
        i <- i + 1;
      }
      let rtt = resolve_type (env, id.trait_type);
      let rtn = resolve_type (env, id.type_name);
      let nm = id.methods.size ();
      let new_methods = Vec::mk env.mod_reg;
      let mi = 0;
      for mi < nm {
        new_methods.push (resolve_signature (env, id.methods.get mi));
        mi <- mi + 1;
      }
      pop_scope_to (&(env.tscope), saved_t);
      let out = IrDecl::new_impl (id.case_val, new_tps, rtt, rtn, new_methods, d.pos);
      struct { data = out.data, module_id = d.module_id, export_flag = d.export_flag, pos = d.pos }
    },
    _ => d
  }
}

fn resolve_trait_impl ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  ti: IrTraitImpl 'm
) -> IrTraitImpl 'm {
  let saved_t = env.tscope.size ();
  let ntp = ti.type_params.size ();
  let new_tps = Vec::mk env.mod_reg;
  let i = 0;
  for i < ntp {
    let tp = resolve_type_param (env, ti.type_params.get i);
    env.tscope.push tp.var;
    new_tps.push tp;
    i <- i + 1;
  }
  let rtt = resolve_type (env, ti.trait_type);
  let rtn = resolve_type (env, ti.type_name);
  let nm = ti.methods.size ();
  let new_methods = Vec::mk env.mod_reg;
  let mi = 0;
  for mi < nm {
    new_methods.push (resolve_function (env, ti.methods.get mi));
    mi <- mi + 1;
  }
  pop_scope_to (&(env.tscope), saved_t);
  struct {
    case_val = ti.case_val,
    type_params = new_tps,
    trait_type = rtt,
    type_name = rtn,
    methods = new_methods,
    pos = ti.pos
  }
}

fn index_local_decl ['m: Region, 'r: Region](
  reg: RegionHandle 'r,
  d: &IrDecl 'm,
  local_types: &Map 'r (String 'r) bool,
  local_terms: &Map 'r (String 'r) bool
) -> () {
  let is_int = !(d.export_flag);
  match d.data {
    alias_decl ad => {
      local_types.insert (String::from_view (reg, ad.id), is_int);
      ()
    },
    name_decl nd => {
      local_types.insert (String::from_view (reg, nd.id), is_int);
      ()
    },
    term_decl td => {
      local_terms.insert (String::from_view (reg, td.id), is_int);
      ()
    },
    trait_decl td => {
      local_types.insert (String::from_view (reg, td.id), is_int);
      let nm = td.methods.size ();
      let i = 0;
      for i < nm {
        let m = td.methods.get i;
        let sb = StringBuilder::mk reg;
        sb.append td.id;
        sb.append "::";
        sb.append m.id;
        local_terms.insert (sb.freeze (), is_int);
        i <- i + 1;
      }
    },
    impl_decl id => {
      match id.case_val {
        inherent_impl _ => {
          let base = id.type_name.base_name ();
          if !(base.empty ()) {
            let nm = id.methods.size ();
            let i = 0;
            for i < nm {
              let m = id.methods.get i;
              let sb = StringBuilder::mk reg;
              sb.append base;
              sb.append "::";
              sb.append m.id;
              local_terms.insert (sb.freeze (), false);
              i <- i + 1;
            }
          }
        },
        _ => ()
      }
    }
  }
}

fn index_import_decl ['m: Region, 'r: Region](
  reg: RegionHandle 'r,
  d: &IrDecl 'm,
  imp_types: &Map 'r (String 'r) (String 'm),
  imp_terms: &Map 'r (String 'r) (String 'm)
) -> () {
  let mid = d.module_id;
  match d.data {
    alias_decl ad => {
      imp_types.insert (String::from_view (reg, ad.id), mid);
      ()
    },
    name_decl nd => {
      imp_types.insert (String::from_view (reg, nd.id), mid);
      ()
    },
    term_decl td => {
      imp_terms.insert (String::from_view (reg, td.id), mid);
      ()
    },
    trait_decl td => {
      imp_types.insert (String::from_view (reg, td.id), mid);
      let nm = td.methods.size ();
      let i = 0;
      for i < nm {
        let m = td.methods.get i;
        let sb = StringBuilder::mk reg;
        sb.append td.id;
        sb.append "::";
        sb.append m.id;
        imp_terms.insert (sb.freeze (), mid);
        i <- i + 1;
      }
    },
    impl_decl id => {
      match id.case_val {
        inherent_impl _ => {
          let base = id.type_name.base_name ();
          if !(base.empty ()) {
            let nm = id.methods.size ();
            let i = 0;
            for i < nm {
              let m = id.methods.get i;
              let sb = StringBuilder::mk reg;
              sb.append base;
              sb.append "::";
              sb.append m.id;
              imp_terms.insert (sb.freeze (), mid);
              i <- i + 1;
            }
          }
        },
        _ => ()
      }
    }
  }
}

fn comp_resolve_names ['m: Region](
  mod_reg: RegionHandle 'm,
  mod_in: &IrUnresolvedModule 'm
) -> IrModule 'm {
  let mod = *mod_in;
  region tmp : Global {
    let local_types = Map::mk [tmp, String tmp, bool] tmp;
    let local_terms = Map::mk [tmp, String tmp, bool] tmp;
    let nf = mod.files.size ();
    let fi = 0;
    for fi < nf {
      let f = mod.files.get fi;
      let nd = f.decls.size ();
      let di = 0;
      for di < nd {
        let d = f.decls.get di;
        index_local_decl (tmp, &d, &local_types, &local_terms);
        di <- di + 1;
      }
      let nfn = f.functions.size ();
      let fni = 0;
      for fni < nfn {
        let fn_val = f.functions.get fni;
        local_terms.insert (String::from_view (tmp, fn_val.id), !(fn_val.export_flag));
        fni <- fni + 1;
      }
      let nti = f.trait_impls.size ();
      let tii = 0;
      for tii < nti {
        let ti = f.trait_impls.get tii;
        match ti.case_val {
          inherent_impl _ => {
            let base = ti.type_name.base_name ();
            if !(base.empty ()) {
              let nm = ti.methods.size ();
              let mi = 0;
              for mi < nm {
                let m = ti.methods.get mi;
                let sb = StringBuilder::mk tmp;
                sb.append base;
                sb.append "::";
                sb.append m.id;
                local_terms.insert (sb.freeze (), false);
                mi <- mi + 1;
              }
            }
          },
          _ => ()
        }
        tii <- tii + 1;
      }
      fi <- fi + 1;
    }

    let deps_by_mod = Map::mk [tmp, String tmp, Vec tmp (ModuleID 'm)] tmp;
    let nmi = mod.mod_imports.size ();
    let mii = 0;
    for mii < nmi {
      let mi = mod.mod_imports.get mii;
      let dv = Vec::mk tmp;
      let ndep = mi.deps.size ();
      let dpi = 0;
      for dpi < ndep {
        dv.push (mi.deps.get dpi);
        dpi <- dpi + 1;
      }
      deps_by_mod.insert (String::from_view (tmp, mi.module_id.name), dv);
      mii <- mii + 1;
    }

    let decls_by_mod = Map::mk [tmp, String tmp, Vec tmp (IrDecl 'm)] tmp;
    let nid = mod.import_decls.size ();
    let idi = 0;
    for idi < nid {
      let d = mod.import_decls.get idi;
      let k = String::from_view (tmp, d.module_id);
      match decls_by_mod.get (&k) {
        some v => {
          v.push d;
          decls_by_mod.insert (k, v);
          ()
        },
        none _ => {
          let v = Vec::mk tmp;
          v.push d;
          decls_by_mod.insert (k, v);
          ()
        }
      }
      idi <- idi + 1;
    }

    let out_ffi_decls = Vec::mk mod_reg;
    let out_decls = Vec::mk mod_reg;
    let out_trait_impls = Vec::mk mod_reg;
    let out_functions = Vec::mk mod_reg;
    let fi2 = 0;
    for fi2 < nf {
      let f = mod.files.get fi2;
      let is_ffi = match f.case_val {
        file_ffi _ => true,
        _ => false
      };
      if is_ffi {
        let nd = f.decls.size ();
        let di = 0;
        for di < nd {
          out_ffi_decls.push (f.decls.get di);
          di <- di + 1;
        }
      } else {
        let imp_types = Map::mk [tmp, String tmp, String 'm] tmp;
        let imp_terms = Map::mk [tmp, String tmp, String 'm] tmp;
        let visited = Set::mk [tmp, String tmp] tmp;
        let queue = Vec::mk tmp;
        let nfi = f.file_imports.size ();
        let fii = 0;
        for fii < nfi {
          let imp = f.file_imports.get fii;
          let k = String::from_view (tmp, imp.module_id.name);
          if !(visited.contains (&k)) {
            visited.insert k;
            queue.push k;
            ()
          }
          fii <- fii + 1;
        }
        let qi = 0;
        for qi < queue.size () {
          let mname = queue.get qi;
          qi <- qi + 1;
          match decls_by_mod.get (&mname) {
            some md => {
              let mdn = md.size ();
              let mdi = 0;
              for mdi < mdn {
                let d = md.get mdi;
                index_import_decl (tmp, &d, &imp_types, &imp_terms);
                mdi <- mdi + 1;
              }
            },
            none _ => ()
          }
          match deps_by_mod.get (&mname) {
            some deps => {
              let dn = deps.size ();
              let di = 0;
              for di < dn {
                let dep = deps.get di;
                let dk = String::from_view (tmp, dep.name);
                if !(visited.contains (&dk)) {
                  visited.insert dk;
                  queue.push dk;
                  ()
                }
                di <- di + 1;
              }
            },
            none _ => ()
          }
        }

        let env: ResolveEnv 'm tmp = struct {
          mod_reg = mod_reg,
          reg = tmp,
          cur_mod_id = mod.module_id.name,
          local_types = local_types,
          local_terms = local_terms,
          imp_types = imp_types,
          imp_terms = imp_terms,
          tscope = Vec::mk tmp,
          vscope = Vec::mk tmp
        };

        let nd = f.decls.size ();
        let di = 0;
        for di < nd {
          out_decls.push (resolve_decl (&env, f.decls.get di));
          di <- di + 1;
        }
        let nti = f.trait_impls.size ();
        let tii = 0;
        for tii < nti {
          out_trait_impls.push (resolve_trait_impl (&env, f.trait_impls.get tii));
          tii <- tii + 1;
        }
        let nfn = f.functions.size ();
        let fni = 0;
        for fni < nfn {
          out_functions.push (resolve_function (&env, f.functions.get fni));
          fni <- fni + 1;
        }
      }
      fi2 <- fi2 + 1;
    }

    struct {
      module_id = mod.module_id,
      mod_imports = mod.mod_imports,
      mod_impls = mod.mod_impls,
      mod_flags = mod.mod_flags,
      import_decls = mod.import_decls,
      ffi_decls = out_ffi_decls,
      decls = out_decls,
      trait_impls = out_trait_impls,
      functions = out_functions
    }
  }
}
