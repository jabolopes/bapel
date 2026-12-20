implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ast
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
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

fn is_term_in_scope ['m: Region, 'r: Region](env: &ResolveEnv 'm 'r, name: String 'm) -> bool {
  if is_builtin_term name || scope_contains (&env.vscope, name) {
    return true;
  }
  let key = String::from_view (env.reg, name);
  env.local_terms.contains &key || env.imp_terms.contains &key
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
  for b in tp.bounds {
    new_bounds.push (resolve_type (env, b));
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
      let new_fields = Vec::mk ['m, NamedType 'm (IrType 'm)] env.mod_reg;
      for f in fields {
        let rt = resolve_type (env, f.typ.get ());
        new_fields.push (struct { id = f.id, typ = env.mod_reg.alloc rt });
      }
      IrType::mk (variant { (IrTypeData 'm (IrType 'm)) struct_t = new_fields }, pos)
    },
    tuple_t elems => {
      let new_elems = Vec::mk env.mod_reg;
      for e in elems {
        new_elems.push (resolve_type (env, e));
      }
      IrType::mk (variant { (IrTypeData 'm (IrType 'm)) tuple_t = new_elems }, pos)
    },
    variant_t tags => {
      let new_tags = Vec::mk env.mod_reg;
      for t in tags {
        let rt = resolve_type (env, t.typ.get ());
        new_tags.push (struct { id = t.id, typ = env.mod_reg.alloc rt });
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
      let new_terms = Vec::mk env.mod_reg;
      for t in terms {
        let rt = resolve_term (env, t);
        match rt.data {
          let_t l => {
            env.vscope.push l.var;
            ()
          },
          _ => ()
        }
        new_terms.push rt;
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
      let new_arms = Vec::mk ['m, MatchArm 'm (IrTerm 'm)] env.mod_reg;
      for arm in m.arms {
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
      let new_fields = Vec::mk ['m, LabelValue 'm (IrTerm 'm)] env.mod_reg;
      for f in fields {
        let rv = resolve_term (env, f.value.get ());
        new_fields.push (struct { label = f.label, value = env.mod_reg.alloc rv });
      }
      IrTerm::new_struct (new_fields, rtyp, pos)
    },
    tuple_t elems => {
      let new_elems = Vec::mk env.mod_reg;
      for e in elems {
        new_elems.push (resolve_term (env, e));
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
  let new_tps = Vec::mk env.mod_reg;
  for tp_in in sig.type_params {
    let tp = resolve_type_param (env, tp_in);
    env.tscope.push tp.var;
    new_tps.push tp;
  }
  let new_args = Vec::mk env.mod_reg;
  for a in sig.args {
    new_args.push (struct { id = a.id, typ = resolve_type (env, a.typ) });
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
  let new_tps = Vec::mk env.mod_reg;
  for tp_in in fn_val.type_params {
    let tp = resolve_type_param (env, tp_in);
    env.tscope.push tp.var;
    new_tps.push tp;
  }
  let new_args = Vec::mk env.mod_reg;
  for a in fn_val.args {
    new_args.push (struct { id = a.id, typ = resolve_type (env, a.typ) });
    env.vscope.push a.id;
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
      struct { data = out.data, module_id = d.module_id, export_flag = d.export_flag, is_extern = d.is_extern, pos = d.pos }
    },
    alias_decl ad => {
      let rt = resolve_type (env, ad.typ);
      let out = IrDecl::new_alias (ad.id, ad.kind, rt, d.export_flag);
      struct { data = out.data, module_id = d.module_id, export_flag = d.export_flag, is_extern = d.is_extern, pos = d.pos }
    },
    trait_decl td => {
      let saved_t = env.tscope.size ();
      let new_tps = Vec::mk env.mod_reg;
      for tp_in in td.type_params {
        let tp = resolve_type_param (env, tp_in);
        env.tscope.push tp.var;
        new_tps.push tp;
      }
      let new_methods = Vec::mk env.mod_reg;
      for m in td.methods {
        new_methods.push (resolve_signature (env, m));
      }
      pop_scope_to (&(env.tscope), saved_t);
      let out = IrDecl::new_trait (td.id, new_tps, new_methods, d.export_flag, d.pos);
      struct { data = out.data, module_id = d.module_id, export_flag = d.export_flag, is_extern = d.is_extern, pos = d.pos }
    },
    impl_decl id => {
      let saved_t = env.tscope.size ();
      let new_tps = Vec::mk env.mod_reg;
      for tp_in in id.type_params {
        let tp = resolve_type_param (env, tp_in);
        env.tscope.push tp.var;
        new_tps.push tp;
      }
      let rtt = resolve_type (env, id.trait_type);
      let rtn = resolve_type (env, id.type_name);
      let new_methods = Vec::mk env.mod_reg;
      for m in id.methods {
        new_methods.push (resolve_signature (env, m));
      }
      pop_scope_to (&(env.tscope), saved_t);
      let out = IrDecl::new_impl (id.case_val, new_tps, rtt, rtn, new_methods, d.pos);
      struct { data = out.data, module_id = d.module_id, export_flag = d.export_flag, is_extern = d.is_extern, pos = d.pos }
    },
    _ => d
  }
}

fn resolve_trait_impl ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  ti: IrTraitImpl 'm
) -> IrTraitImpl 'm {
  let saved_t = env.tscope.size ();
  let new_tps = Vec::mk env.mod_reg;
  for tp_in in ti.type_params {
    let tp = resolve_type_param (env, tp_in);
    env.tscope.push tp.var;
    new_tps.push tp;
  }
  let rtt = resolve_type (env, ti.trait_type);
  let rtn = resolve_type (env, ti.type_name);
  let new_methods = Vec::mk env.mod_reg;
  for m in ti.methods {
    new_methods.push (resolve_function (env, m));
  }
  pop_scope_to (&(env.tscope), saved_t);
  struct {
    case_val = ti.case_val,
    type_params = new_tps,
    trait_type = rtt,
    type_name = rtn,
    methods = new_methods,
    is_extern = ti.is_extern,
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
      for m in td.methods {
        let sb = StringBuilder::mk reg;
        format (&sb, "{td.id}::{m.id}");
        local_terms.insert (sb.freeze (), is_int);
      }
    },
    impl_decl id => {
      match id.case_val {
        inherent_impl _ => {
          let base = id.type_name.base_name ();
          if !(base.empty ()) {
            for m in id.methods {
              let sb = StringBuilder::mk reg;
              format (&sb, "{base}::{m.id}");
              local_terms.insert (sb.freeze (), false);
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
      for m in td.methods {
        let sb = StringBuilder::mk reg;
        format (&sb, "{td.id}::{m.id}");
        imp_terms.insert (sb.freeze (), mid);
      }
    },
    impl_decl id => {
      match id.case_val {
        inherent_impl _ => {
          let base = id.type_name.base_name ();
          if !(base.empty ()) {
            for m in id.methods {
              let sb = StringBuilder::mk reg;
              format (&sb, "{base}::{m.id}");
              imp_terms.insert (sb.freeze (), mid);
            }
          }
        },
        _ => ()
      }
    }
  }
}

fn lower_expr ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  expr: &AstExpr 'm
) -> IrTerm 'm {
  let reg = env.mod_reg;
  let none_t = Optional::none [IrType 'm] ();
  let pos = expr.pos;
  match expr.data {
    ast_app_term at => {
      let fun = if at.fun.is_set () { lower_expr (env, at.fun.as_raw ()) } else { IrTerm::new_unit () };
      let arg = if at.arg.is_set () { lower_expr (env, at.arg.as_raw ()) } else { IrTerm::new_unit () };
      IrTerm::new_app_term (reg, fun, arg, none_t, pos)
    },
    ast_app_type at => {
      let fun = if at.fun.is_set () { lower_expr (env, at.fun.as_raw ()) } else { IrTerm::new_unit () };
      let arg_t = resolve_type (env, at.arg);
      IrTerm::new_app_type (reg, fun, arg_t, none_t, pos)
    },
    ast_assign a => {
      let ret = if a.ret.is_set () { lower_expr (env, a.ret.as_raw ()) } else { IrTerm::new_unit () };
      let arg = if a.arg.is_set () { lower_expr (env, a.arg.as_raw ()) } else { IrTerm::new_unit () };
      IrTerm::new_assign (reg, arg, ret, none_t, pos)
    },
    ast_block exprs => {
      let saved_v = env.vscope.size ();
      let terms = Vec::mk ['m, IrTerm 'm] reg;
      for e in exprs {
        let t = lower_expr (env, &e);
        match e.data {
          ast_let lt => {
            env.vscope.push lt.var;
            ()
          },
          _ => ()
        }
        terms.push t;
      }
      pop_scope_to (&env.vscope, saved_v);
      IrTerm::new_block (terms, none_t, pos)
    },
    ast_const lit => {
      let t = IrTerm::new_const lit;
      t.pos <- pos;
      t
    },
    ast_for_in f => {
      let iter_expr = if f.iter.is_set () { lower_expr (env, f.iter.as_raw ()) } else { IrTerm::new_unit () };
      let saved_v = env.vscope.size ();
      env.vscope.push f.var;
      let body = if f.body.is_set () { lower_expr (env, f.body.as_raw ()) } else { IrTerm::new_unit () };
      pop_scope_to (&env.vscope, saved_v);

      let iter_method: String 'm = if f.by_ref { "iter_ptr" } else { "iter" };
      let iter_proj = IrTerm::new_projection (reg, iter_expr, iter_method, none_t, none_t, pos);
      let iter_call = IrTerm::new_app_term (reg, iter_proj, IrTerm::new_unit (), none_t, pos);
      let it_name: String 'm = "__it";
      let let_it = IrTerm::new_let (reg, it_name, none_t, iter_call, none_t, pos);

      let it_var = IrTerm::new_var it_name;
      it_var.pos <- pos;
      let next_proj = IrTerm::new_projection (reg, it_var, "next", none_t, none_t, pos);
      let next_call = IrTerm::new_app_term (reg, next_proj, IrTerm::new_unit (), none_t, pos);

      let arms = Vec::mk ['m, MatchArm 'm (IrTerm 'm)] reg;
      let none_body = IrTerm::new_break (none_t, pos);
      let none_arm: MatchArm 'm (IrTerm 'm) = struct {
        tag = "none",
        arg = "_",
        body = reg.alloc none_body,
        index = Optional::none ()
      };
      arms.push none_arm;
      let some_arm: MatchArm 'm (IrTerm 'm) = struct {
        tag = "some",
        arg = f.var,
        body = reg.alloc body,
        index = Optional::none ()
      };
      arms.push some_arm;
      let match_term = IrTerm::new_match (reg, next_call, arms, none_t, pos);

      let loop_v = Vec::mk ['m, IrTerm 'm] reg;
      loop_v.push match_term;
      let loop_block = IrTerm::new_block (loop_v, none_t, pos);
      let loop_term = IrTerm::new_loop (reg, loop_block, none_t, pos);

      let outer_v = Vec::mk ['m, IrTerm 'm] reg;
      outer_v.push let_it;
      outer_v.push loop_term;
      IrTerm::new_block (outer_v, none_t, pos)
    },
    ast_fmt f => {
      let writer_ir = if f.writer.is_set () { lower_expr (env, f.writer.as_raw ()) } else { IrTerm::new_unit () };
      let w_name: String 'm = "__w";
      let let_w = IrTerm::new_let (reg, w_name, none_t, writer_ir, none_t, pos);

      let stmts = Vec::mk ['m, IrTerm 'm] reg;
      stmts.push let_w;

      for part in f.parts {
        match part {
          fmt_lit s => {
            let w_var = IrTerm::new_var w_name;
            w_var.pos <- pos;
            let ws_proj = IrTerm::new_projection (reg, w_var, "write_str", none_t, none_t, pos);
            let lit_term = IrTerm::new_const (variant { (IrLiteral 'm) str_lit = s });
            lit_term.pos <- pos;
            let call = IrTerm::new_app_term (reg, ws_proj, lit_term, none_t, pos);
            stmts.push call;
          },
          fmt_expr fe => {
            let val_ir = if fe.expr.is_set () { lower_expr (env, fe.expr.as_raw ()) } else { IrTerm::new_unit () };
            let v_name: String 'm = "__v";
            let let_v = IrTerm::new_let (reg, v_name, none_t, val_ir, none_t, pos);
            let v_var = IrTerm::new_var v_name;
            v_var.pos <- pos;
            let fmt_proj = IrTerm::new_projection (reg, v_var, "format", none_t, none_t, pos);
            let w_var = IrTerm::new_var w_name;
            w_var.pos <- pos;
            let spec_term = IrTerm::new_const (variant { (IrLiteral 'm) str_lit = fe.spec });
            spec_term.pos <- pos;
            let fmt_args = Vec::mk ['m, IrTerm 'm] reg;
            fmt_args.push w_var;
            fmt_args.push spec_term;
            let fmt_tuple = IrTerm::new_tuple fmt_args;
            fmt_tuple.pos <- pos;
            let fmt_call = IrTerm::new_app_term (reg, fmt_proj, fmt_tuple, none_t, pos);
            let inner = Vec::mk ['m, IrTerm 'm] reg;
            inner.push let_v;
            inner.push fmt_call;
            inner.push (IrTerm::new_unit ());
            stmts.push (IrTerm::new_block (inner, none_t, pos));
          }
        }
      }

      stmts.push (IrTerm::new_unit ());
      IrTerm::new_block (stmts, none_t, pos)
    },
    ast_for f => {
      let body = if f.body.is_set () { lower_expr (env, f.body.as_raw ()) } else { IrTerm::new_unit () };
      if f.cond.is_set () {
        let cond = lower_expr (env, f.cond.as_raw ());
        let brk_v = Vec::mk ['m, IrTerm 'm] reg;
        brk_v.push (IrTerm::new_break (none_t, pos));
        let break_block = IrTerm::new_block (brk_v, none_t, pos);
        let ifelse_var: IrTerm 'm = IrTerm::new_var "ifelse";
        ifelse_var.pos <- pos;
        let arg_v = Vec::mk ['m, IrTerm 'm] reg;
        arg_v.push cond;
        arg_v.push body;
        arg_v.push break_block;
        let args = IrTerm::new_tuple arg_v;
        args.pos <- pos;
        let ifelse_term = IrTerm::new_app_term (reg, ifelse_var, args, none_t, pos);
        let loop_v = Vec::mk ['m, IrTerm 'm] reg;
        loop_v.push ifelse_term;
        let loop_body = IrTerm::new_block (loop_v, none_t, pos);
        IrTerm::new_loop (reg, loop_body, none_t, pos)
      } else {
        IrTerm::new_loop (reg, body, none_t, pos)
      }
    },
    ast_break _ => IrTerm::new_break (none_t, pos),
    ast_continue _ => IrTerm::new_continue (none_t, pos),
    ast_try t => {
      let inner = if t.is_set () { lower_expr (env, t.as_raw ()) } else { IrTerm::new_unit () };
      IrTerm::new_try (reg, inner, none_t, pos)
    },
    ast_region r => {
      let saved_v = env.vscope.size ();
      let saved_t = env.tscope.size ();
      env.vscope.push r.name;
      env.tscope.push r.name;
      let body = if r.body.is_set () { lower_expr (env, r.body.as_raw ()) } else { IrTerm::new_unit () };
      pop_scope_to (&env.vscope, saved_v);
      pop_scope_to (&env.tscope, saved_t);
      IrTerm::new_region (reg, r.name, r.parent, body, none_t, pos)
    },
    ast_injection inj => {
      let vt = resolve_type (env, inj.variant_type);
      let val = if inj.value.is_set () { lower_expr (env, inj.value.as_raw ()) } else { IrTerm::new_unit () };
      IrTerm::new_injection (reg, vt, inj.tag, val, inj.tag_index, none_t, pos)
    },
    ast_lambda lam => {
      let arg: FunctionArg 'm = struct {
        id = lam.arg.id,
        typ = resolve_type (env, lam.arg.typ)
      };
      let saved_v = env.vscope.size ();
      env.vscope.push arg.id;
      let body = if lam.body.is_set () { lower_expr (env, lam.body.as_raw ()) } else { IrTerm::new_unit () };
      pop_scope_to (&env.vscope, saved_v);
      IrTerm::new_lambda (reg, arg, body, none_t, pos)
    },
    ast_let lt => {
      let vt = match lt.var_type {
        some t => Optional::some (resolve_type (env, t)),
        none _ => Optional::none ()
      };
      let val = if lt.value.is_set () { lower_expr (env, lt.value.as_raw ()) } else { IrTerm::new_unit () };
      IrTerm::new_let (reg, lt.var, vt, val, none_t, pos)
    },
    ast_match m => {
      let term = if m.expr.is_set () { lower_expr (env, m.expr.as_raw ()) } else { IrTerm::new_unit () };
      let arms = Vec::mk ['m, MatchArm 'm (IrTerm 'm)] reg;
      for a in m.arms {
        let saved_v = env.vscope.size ();
        if a.arg != "_" {
          env.vscope.push a.arg;
          ()
        }
        let b = if a.body.is_set () { lower_expr (env, a.body.as_raw ()) } else { IrTerm::new_unit () };
        pop_scope_to (&env.vscope, saved_v);
        let ma: MatchArm 'm (IrTerm 'm) = struct {
          tag = a.tag,
          arg = a.arg,
          body = reg.alloc b,
          index = a.index
        };
        arms.push ma;
      }
      IrTerm::new_match (reg, term, arms, none_t, pos)
    },
    ast_projection p => {
      if p.expr.is_set () {
        let base_expr = p.expr.as_raw ();
        match base_expr.data {
          ast_var base_name => {
            if !(is_term_in_scope (env, base_name)) {
              let sb = StringBuilder::mk reg;
              format (&sb, "{base_name}::{p.label}");
              let qual = sb.freeze ();
              let sym = resolve_term_symbol (env, IrSymbol::mk qual);
              if sym.module_id != "__unresolved" {
                return struct {
                  data = variant { (IrTermData 'm (IrTerm 'm)) var_t = sym },
                  typ = none_t,
                  pos = pos
                };
              }
            }
          },
          _ => ()
        }
      }
      let term = if p.expr.is_set () { lower_expr (env, p.expr.as_raw ()) } else { IrTerm::new_unit () };
      IrTerm::new_projection (reg, term, p.label, none_t, none_t, pos)
    },
    ast_return r => {
      let val = if r.is_set () { lower_expr (env, r.as_raw ()) } else { IrTerm::new_unit () };
      IrTerm::new_return (reg, val, none_t, pos)
    },
    ast_struct vals => {
      let out = Vec::mk ['m, LabelValue 'm (IrTerm 'm)] reg;
      for lv in vals {
        let v = if lv.value.is_set () { lower_expr (env, lv.value.as_raw ()) } else { IrTerm::new_unit () };
        let ilv: LabelValue 'm (IrTerm 'm) = struct { label = lv.label, value = reg.alloc v };
        out.push ilv;
      }
      IrTerm::new_struct (out, none_t, pos)
    },
    ast_tuple elems => {
      let n = elems.size ();
      if n == 1 {
        let e0: AstExpr 'm = elems.get 0;
        let t = lower_expr (env, &e0);
        t.pos <- pos;
        t
      } else {
        let out = Vec::mk ['m, IrTerm 'm] reg;
        for e in elems {
          out.push (lower_expr (env, &e));
        }
        let t = IrTerm::new_tuple out;
        t.pos <- pos;
        t
      }
    },
    ast_type_abs ta => {
      let saved_t = env.tscope.size ();
      env.tscope.push ta.param.var;
      let new_param = resolve_type_param (env, ta.param);
      let body = if ta.body.is_set () { lower_expr (env, ta.body.as_raw ()) } else { IrTerm::new_unit () };
      pop_scope_to (&env.tscope, saved_t);
      IrTerm::new_type_abs (reg, new_param, body, none_t, pos)
    },
    ast_var v => {
      let sym = resolve_term_symbol (env, IrSymbol::mk v);
      struct {
        data = variant { (IrTermData 'm (IrTerm 'm)) var_t = sym },
        typ = none_t,
        pos = pos
      }
    }
  }
}

fn lower_function ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  f: &AstFunction 'm
) -> IrFunction 'm {
  let saved_t = env.tscope.size ();
  let saved_v = env.vscope.size ();
  for tp in f.type_params {
    env.tscope.push tp.var;
  }
  let new_tps = Vec::mk env.mod_reg;
  for tp in f.type_params {
    new_tps.push (resolve_type_param (env, tp));
  }
  let new_args = Vec::mk env.mod_reg;
  for a in f.args {
    let na: FunctionArg 'm = struct {
      id = a.id,
      typ = resolve_type (env, a.typ)
    };
    new_args.push na;
    env.vscope.push a.id;
  }
  let new_ret = resolve_type (env, f.ret_type);
  let body = lower_expr (env, &f.body);
  pop_scope_to (&env.vscope, saved_v);
  pop_scope_to (&env.tscope, saved_t);
  let out = IrFunction::new_fn (f.export_flag, f.id, new_tps, new_args, new_ret, body);
  out.pos <- f.pos;
  out
}

fn lower_trait_impl ['m: Region, 'r: Region](
  env: &ResolveEnv 'm 'r,
  ti: &AstImpl 'm
) -> IrTraitImpl 'm {
  let saved_t = env.tscope.size ();
  for tp in ti.type_params {
    env.tscope.push tp.var;
  }
  let new_tps = Vec::mk env.mod_reg;
  for tp in ti.type_params {
    new_tps.push (resolve_type_param (env, tp));
  }
  let new_type_name = resolve_type (env, ti.type_name);
  let new_methods = Vec::mk ['m, IrFunction 'm] env.mod_reg;
  for m in ti.methods {
    let ir_m = lower_function (env, &m);
    new_methods.push (comp_substitute_self_in_function (env.mod_reg, &ir_m, &new_type_name));
  }
  let out = match ti.case_val {
    trait_impl _ => {
      let new_trait = resolve_type (env, ti.trait_type);
      IrTraitImpl::new_trait_impl (new_tps, new_trait, new_type_name, new_methods, ti.pos)
    },
    inherent_impl _ => IrTraitImpl::new_inherent_impl (new_tps, new_type_name, new_methods, ti.pos)
  };
  pop_scope_to (&env.tscope, saved_t);
  out.is_extern <- ti.is_extern;
  out
}

fn comp_lower_and_resolve ['m: Region](
  mod_reg: RegionHandle 'm,
  mod_in: &AstModule 'm
) -> IrModule 'm {
  let mod = *mod_in;
  region tmp : Global {
    let local_types = Map::mk [tmp, String tmp, bool] tmp;
    let local_terms = Map::mk [tmp, String tmp, bool] tmp;
    for f in mod.files {
      for d in f.decls {
        index_local_decl (tmp, &d, &local_types, &local_terms);
      }
      for fn_val in f.functions {
        local_terms.insert (String::from_view (tmp, fn_val.id), !(fn_val.export_flag));
      }
      for ti in f.trait_impls {
        match ti.case_val {
          inherent_impl _ => {
            let base = ti.type_name.base_name ();
            if !(base.empty ()) {
              for m in ti.methods {
                let sb = StringBuilder::mk tmp;
                format (&sb, "{base}::{m.id}");
                local_terms.insert (sb.freeze (), false);
              }
            }
          },
          _ => ()
        }
      }
      for ti in f.synth_trait_impls {
        match ti.case_val {
          inherent_impl _ => {
            let base = ti.type_name.base_name ();
            if !(base.empty ()) {
              for m in ti.methods {
                let sb = StringBuilder::mk tmp;
                format (&sb, "{base}::{m.id}");
                local_terms.insert (sb.freeze (), false);
              }
            }
          },
          _ => ()
        }
      }
    }

    let decls_by_mod = Map::mk [tmp, String tmp, Vec tmp (IrDecl 'm)] tmp;
    for d in mod.import_decls {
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
    }

    let out_decls = Vec::mk mod_reg;
    let out_trait_impls = Vec::mk mod_reg;
    let out_functions = Vec::mk mod_reg;
    for f in mod.files {
      if true {
        let imp_types = Map::mk [tmp, String tmp, String 'm] tmp;
        let imp_terms = Map::mk [tmp, String tmp, String 'm] tmp;
        for imp in f.file_imports {
          let mname = String::from_view (tmp, imp.module_id.name);
          match decls_by_mod.get (&mname) {
            some md => {
              for d in md {
                index_import_decl (tmp, &d, &imp_types, &imp_terms);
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

        for d in f.decls {
          out_decls.push (resolve_decl (&env, d));
        }
        let file_tis = Vec::mk ['m, IrTraitImpl 'm] mod_reg;
        for ti in f.trait_impls {
          file_tis.push (lower_trait_impl (&env, &ti));
        }
        let cleaned_tis = clean_trait_impls (mod_reg, &file_tis);
        let raw_resolved_decls = Vec::mk mod_reg;
        for d in f.raw_decls {
          raw_resolved_decls.push (resolve_decl (&env, d));
        }
        let synth_tis = comp_synthesize_variant_constructors (mod_reg, &raw_resolved_decls, &cleaned_tis);
        for ti in synth_tis {
          out_trait_impls.push ti;
        }
        for fn_val in f.functions {
          out_functions.push (lower_function (&env, &fn_val));
        }
      }
    }

    struct {
      module_id = mod.module_id,
      mod_imports = mod.mod_imports,
      mod_impls = mod.mod_impls,
      mod_flags = mod.mod_flags,
      import_decls = mod.import_decls,
      decls = out_decls,
      trait_impls = out_trait_impls,
      functions = out_functions
    }
  }
}
