implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.compiler.normalize
  bapel.compiler.ts
  bapel.core
  bapel.format
  bapel.os
  bapel.region
}

// TODO: Audit typecheck_module.bpl and move type-system / type-elaboration
// logic (e.g. kind-directed region elision, default context setup, trait impl
// signature checking) into bapel/compiler/ts/ so comp/ stays focused on
// module-level orchestration.

pub type TypecheckOptions = struct {
  skip_default_context: bool,
  skip_term_typechecker: bool,
  skip_undefined_term_checks: bool
}

scope ['m: Region] {
type SymbolStatus = struct {
  sym_decl: IrDecl 'm,
  declared: bool,
  defined: bool
}

pub fn typecheck_module(
  mod_reg: RegionHandle 'm,
  options: TypecheckOptions,
  mod: &IrModule 'm
) -> (Optional (String 'm), IrTypedModule 'm) {
  let empty_typed: IrTypedModule 'm = struct {
    module_id = mod.module_id,
    mod_imports = mod.mod_imports,
    mod_impls = mod.mod_impls,
    mod_flags = mod.mod_flags,
    import_decls = mod.import_decls,
    decls = Vec.mk mod_reg,
    trait_impls = Vec.mk mod_reg,
    functions = Vec.mk mod_reg
  };

  region tc_reg : Global {
  let base_ctx = if options.skip_default_context {
    Context.empty ['m, tc_reg] (mod_reg, tc_reg)
  } else {
    new_default_context ['m, tc_reg] (mod_reg, tc_reg)
  };

  // Step 1: Collect & topologically sort module-local declarations.
  let merged_decls = Vec.mk mod_reg;
  let local_types = Set.mk tc_reg;
  let symbols = Map.mk [tc_reg, String 'm, SymbolStatus 'm] tc_reg;

  for d in mod.decls {
    merged_decls.push d;
    match d.data {
      name_decl nd_ => { local_types.insert nd_.id; () },
      alias_decl ad => { local_types.insert ad.id; () },
      trait_decl tr => { local_types.insert tr.id; () },
      term_decl td => {
        if symbols.get (&(td.id)) is some sv && sv.declared {
          let e = StringBuilder.mk mod_reg;
          format (&e, "{d.pos}: symbol \"{td.id}\" already declared");
          return (Optional.some (e.freeze ()), empty_typed);
        }
        let st = struct { sym_decl = d, declared = true, defined = false };
        symbols.insert (td.id, st);
      },
      _ => ()
    }
  }

  let (sort_err, sorted_decls) = comp_topo_sort_decls (mod_reg, &merged_decls);
  if sort_err is some {
    return (sort_err, empty_typed);
  }

  // Step 2: Build single whole-module checking context.
  let ctx = base_ctx;
  let elab_import_decls = Vec.mk mod_reg;
  for d in mod.import_decls {
    let ed = elaborate_decl_regions (&ctx, &d);
    elab_import_decls.push ed;
    let (ar_err, new_ctx) = ctx.add_symbol &ed;
    match ar_err {
      some msg => { return (Optional.some (msg.clone_into mod_reg), empty_typed); },
      none _ => { ctx <- new_ctx; }
    }
  }

  ctx <- ctx.enter_scope ();
  let elab_decls = Vec.mk mod_reg;
  for d in sorted_decls {
    let ed = elaborate_decl_regions (&ctx, &d);
    elab_decls.push ed;
    let (ar_err, new_ctx) = ctx.add_symbol &ed;
    match ar_err {
      some msg => { return (Optional.some (msg.clone_into mod_reg), empty_typed); },
      none _ => { ctx <- new_ctx; }
    }
  }

  let elab_trait_impls = Vec.mk mod_reg;
  region tmp : Global {
    let seen_inh_methods = Set.mk [tmp, String tmp] tmp;
    for ti_raw in mod.trait_impls {
      let ti = elaborate_trait_impl_regions (&ctx, &ti_raw);
      elab_trait_impls.push ti;
      if ti.case_val is inherent_impl {
        let bn = ti.type_name.base_name ();
        for m in ti.methods {
          let ksb = StringBuilder.mk tmp;
          format (&ksb, "{bn}::{m.id}");
          let key = ksb.freeze ();
          if seen_inh_methods.contains &key {
            let e = StringBuilder.mk mod_reg;
            format (&e, "{m.pos}: duplicate inherent method \"{m.id}\" for type \"{bn}\"");
            return (Optional.some (e.freeze ()), empty_typed);
          }
          seen_inh_methods.insert key;
        }
      }
      let td = ti.to_decl mod_reg;
      let (ar_err, new_ctx) = ctx.add_symbol &td;
      match ar_err {
        some msg => { return (Optional.some (msg.clone_into mod_reg), empty_typed); },
        none _ => { ctx <- new_ctx; }
      }
    }
  };

  for d in elab_decls {
    if is_wellformed_decl (&ctx, &d) is some wfs {
      let e = StringBuilder.mk mod_reg;
      format (&e, "{d.pos}: {wfs}");
      return (Optional.some (e.freeze ()), empty_typed);
    }
  }

  // Step 3: Infer & verify bodies across the module.
  let out_decls = elab_decls;
  let out_trait_impls = Vec.mk mod_reg;
  let out_functions = Vec.mk mod_reg;

  for fn_raw in mod.functions {
    let fn_val = elaborate_fn_regions (&ctx, &fn_raw);
    let d = fn_val.to_decl mod_reg;
    let id = d.id mod_reg;
    let opt_s = symbols.get &id;
    let was_declared = match opt_s {
      some sv => sv.declared,
      none _ => false
    };
    let was_defined = match opt_s {
      some sv => sv.defined,
      none _ => false
    };
    if was_defined {
      let e = StringBuilder.mk mod_reg;
      format (&e, "{d.pos}: symbol \"{id}\" already defined");
      return (Optional.some (e.freeze ()), empty_typed);
    }
    let st = struct { sym_decl = d, declared = was_declared, defined = true };
    symbols.insert (id, st);
    let r = check_function_in_ctx (&ctx, &options, &fn_val);
    match r {
      ok pair => {
        let (checked_fn, new_ctx) = pair;
        ctx <- new_ctx;
        out_functions.push checked_fn;
      },
      err msg => { return (Optional.some (msg.clone_into mod_reg), empty_typed); }
    }
  }

  for ti in elab_trait_impls {
    if ti.is_extern {
      out_trait_impls.push ti;
      continue;
    }
    let r = check_trait_impl_in_ctx (&ctx, &options, &local_types, &ti);
    match r {
      ok checked_ti => { out_trait_impls.push checked_ti; },
      err msg => { return (Optional.some (msg.clone_into mod_reg), empty_typed); }
    }
  }

  // Step 5: Check undefined terms across the module.
  if !(options.skip_undefined_term_checks) {
    let skeys = symbols.keys ();
    for k in skeys {
      if symbols.get &k is some st && st.declared && !(st.defined) && !(st.sym_decl.is_extern) {
        let e = StringBuilder.mk mod_reg;
        format (&e, "{st.sym_decl.pos}: symbol \"{k}\" is declared but not defined");
        return (Optional.some (e.freeze ()), empty_typed);
      }
    }
  }

  // Step 6: Clean & sort declarations into IrTypedModule 'm.
  let (fin_err, fin_decls) = comp_finalize_decls (mod_reg, &out_decls);
  if fin_err is some {
    return (fin_err, empty_typed);
  }
  let cleaned_impls = clean_trait_impls (mod_reg, &out_trait_impls);

  let typed: IrTypedModule 'm = struct {
    module_id = mod.module_id,
    mod_imports = mod.mod_imports,
    mod_impls = mod.mod_impls,
    mod_flags = mod.mod_flags,
    import_decls = elab_import_decls,
    decls = fin_decls,
    trait_impls = cleaned_impls,
    functions = out_functions
  };
  (Optional.none (), typed)
  }
}
}

scope ['m: Region, 'r: Region] {
fn operator_type(mod_reg: RegionHandle 'm, op: String 'r) -> IrType 'm {
  let bool_t: IrType 'm = IrType.new_name "bool";
  let a_var: IrType 'm = IrType.new_var "a";
  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = "a",
    kind = IrKind.new_type (),
    bounds = Vec.mk mod_reg
  };
  if op == "||" || op == "&&" {
    let args = Vec.mk mod_reg;
    args.push bool_t;
    args.push bool_t;
    return IrType.new_fun (mod_reg, IrType.new_tuple args, bool_t);
  }
  if op == "!" {
    return IrType.new_fun (mod_reg, bool_t, bool_t);
  }
  if op == "!=" || op == "==" || op == ">" || op == ">=" || op == "<" || op == "<=" {
    let args = Vec.mk mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType.new_forall (mod_reg, tp_a, IrType.new_fun (mod_reg, IrType.new_tuple args, bool_t));
  }
  if op == "+" || op == "-" || op == "*" || op == "/" {
    let args = Vec.mk mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType.new_forall (mod_reg, tp_a, IrType.new_fun (mod_reg, IrType.new_tuple args, a_var));
  }
  IrType.new_unit ()
}

fn new_default_context(mod_reg: RegionHandle 'm, reg: RegionHandle 'r) -> Context 'm 'r {
  let ctx = Context.empty ['m, 'r] (mod_reg, reg);
  let k = IrKind.new_type ();

  let unit_t: IrType 'm = IrType.new_unit ();
  let bool_tags = Vec.mk mod_reg;
  let false_tag: NamedType 'm (IrType 'm) = struct { id = "false_t", typ = mod_reg.alloc unit_t };
  let true_tag: NamedType 'm (IrType 'm) = struct { id = "true_t", typ = mod_reg.alloc unit_t };
  bool_tags.push false_tag;
  bool_tags.push true_tag;
  ctx <- ctx.add_bind_unchecked (Binding.new_alias ("bool", IrType.new_variant bool_tags));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("i8", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("i16", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("i32", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("i64", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("f32", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("f64", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("void", k));

  let bool_t: IrType 'm = IrType.new_name "bool";
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("true", bool_t));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("false", bool_t));

  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("||", operator_type (mod_reg, "||")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("&&", operator_type (mod_reg, "&&")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("!=", operator_type (mod_reg, "!=")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("==", operator_type (mod_reg, "==")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl (">", operator_type (mod_reg, ">")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl (">=", operator_type (mod_reg, ">=")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("<", operator_type (mod_reg, "<")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("<=", operator_type (mod_reg, "<=")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("+", operator_type (mod_reg, "+")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("-", operator_type (mod_reg, "-")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("*", operator_type (mod_reg, "*")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("/", operator_type (mod_reg, "/")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("!", operator_type (mod_reg, "!")));

  // Built-in region types: Static, Global :: Region; RegionHandle :: Region -> *; RegionPtr, RegionMutPtr :: Region -> * -> *
  let rk = IrKind.new_region ();
  let rhandle_k = IrKind.new_arrow (mod_reg, rk, k);
  let rptr_k = IrKind.new_arrow (mod_reg, rk, IrKind.new_arrow (mod_reg, k, k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("Static", rk));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("Global", rk));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("RegionHandle", rhandle_k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("String", rhandle_k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("RegionPtr", rptr_k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("RegionMutPtr", rptr_k));

  ctx
}

fn is_region_arg(ctx: &Context 'm 'r, typ: &IrType 'm) -> bool {
  match typ.data {
    name_t n => {
      if n.name == "Static" || n.name == "Global" { return true; }
      match lookup_type_head_kind (ctx, typ) {
        some k => k.is_region_kind (),
        none _ => false
      }
    },
    var_t _ => match lookup_type_head_kind (ctx, typ) {
      some k => k.is_region_kind (),
      none _ => false
    },
    _ => false
  }
}

fn alias_body_kind(reg: RegionHandle 'm, typ: &IrType 'm) -> IrKind 'm {
  match typ.data {
    lambda_t l => IrKind.new_arrow (reg, l.kind, alias_body_kind ['m, 'r] (reg, l.body.as_raw ())),
    _ => IrKind.new_type ()
  }
}

fn lookup_type_head_kind(ctx: &Context 'm 'r, head: &IrType 'm) -> Optional (IrKind 'm) {
  match head.data {
    name_t n => {
      if ctx.lookup_const &n.name is some cd {
        return Optional.some cd.kind;
      }
      if ctx.lookup_alias &n.name is some ad {
        return Optional.some (alias_body_kind ['m, 'r] (ctx.mod_reg, &ad.typ));
      }
      Optional.none ()
    },
    var_t v => {
      if ctx.lookup_type_param &v is some tp {
        return Optional.some tp.kind;
      }
      Optional.none ()
    },
    _ => Optional.none ()
  }
}

fn elaborate_param_type(
  ctx: &Context 'm 'r,
  typ: &IrType 'm,
  out_params: &Vec 'm (TypeParam 'm (IrType 'm)),
  counter: &i64
) -> IrType 'm {
  match typ.data {
    tuple_t elems => {
      let ne = Vec.mk ctx.mod_reg;
      for e in elems {
        ne.push (elaborate_param_type (ctx, &e, out_params, counter));
      }
      let out = IrType.new_tuple ne;
      out.pos <- typ.pos;
      return out;
    },
    fun_t f => {
      let a = elaborate_param_type (ctx, f.arg.as_raw (), out_params, counter);
      let r = elaborate_param_type (ctx, f.ret.as_raw (), out_params, counter);
      let out = IrType.new_fun (ctx.mod_reg, a, r);
      out.pos <- typ.pos;
      return out;
    },
    array_t arr => {
      let e = elaborate_param_type (ctx, arr.elem.as_raw (), out_params, counter);
      let out = IrType.new_array (ctx.mod_reg, e, arr.size);
      out.pos <- typ.pos;
      return out;
    },
    _ => ()
  }

  // Flatten app_t spine: head + args
  let args_rev = Vec.mk ctx.mod_reg;
  let cur = *typ;
  for cur.data is app_t a {
    args_rev.push (a.arg.get ());
    cur <- a.fun.get ();
  }
  let head = cur;
  let head_kind = match lookup_type_head_kind (ctx, &head) {
    some k => k,
    none _ => return *typ
  };
  let n_args = args_rev.size ();
  let args = Vec.mk ctx.mod_reg;
  let ri = n_args - 1;
  for ri >= 0 {
    args.push (args_rev.get ri);
    ri <- ri - 1;
  }

  let res = head;
  let ai = 0;
  let k = head_kind;
  for k is arrow_kind ak {
    let lk: IrKind 'm = ak.left.get ();
    let rk: IrKind 'm = ak.right.get ();
    if lk.is_region_kind () {
      if ai < n_args {
        let cand = args.get ai;
        if is_region_arg (ctx, &cand) {
          res <- IrType.new_app (ctx.mod_reg, res, cand);
          ai <- ai + 1;
        } else {
          let idx = *counter;
          *counter <- idx + 1;
          let sb = StringBuilder.mk ctx.mod_reg;
          format (&sb, "$r{idx}");
          let rname = sb.freeze ();
          let tp: TypeParam 'm (IrType 'm) = struct {
            var = rname,
            kind = IrKind.new_region (),
            bounds = Vec.mk ctx.mod_reg
          };
          out_params.push tp;
          res <- IrType.new_app (ctx.mod_reg, res, IrType.new_var rname);
        }
      } else {
        let idx = *counter;
        *counter <- idx + 1;
        let sb = StringBuilder.mk ctx.mod_reg;
        format (&sb, "$r{idx}");
        let rname = sb.freeze ();
        let tp: TypeParam 'm (IrType 'm) = struct {
          var = rname,
          kind = IrKind.new_region (),
          bounds = Vec.mk ctx.mod_reg
        };
        out_params.push tp;
        res <- IrType.new_app (ctx.mod_reg, res, IrType.new_var rname);
      }
    } else {
      if ai < n_args {
        let a_val = args.get ai;
        let elab_a = if lk.is_type_kind () {
          elaborate_param_type (ctx, &a_val, out_params, counter)
        } else {
          a_val
        };
        res <- IrType.new_app (ctx.mod_reg, res, elab_a);
        ai <- ai + 1;
      } else {
        break;
      }
    }
    k <- rk;
  }
  for ai < n_args {
    res <- IrType.new_app (ctx.mod_reg, res, args.get ai);
    ai <- ai + 1;
  }
  res.pos <- typ.pos;
  res
}

fn elaborate_term_decl_regions(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  let tps = Vec.mk ctx.mod_reg;
  let cur = *typ;
  let inner_ctx = *ctx;
  for cur.data is forall_t fa {
    tps.push fa.param;
    inner_ctx <- inner_ctx.add_bind_unchecked (Binding.new_type_param (fa.param.var, fa.param.kind, fa.param.bounds));
    cur <- fa.body.get ();
  }
  if cur.data is fun_t ft {
    let added = Vec.mk ctx.mod_reg;
    let counter = 0;
    let new_arg = elaborate_param_type (&inner_ctx, ft.arg.as_raw (), &added, &counter);
    if added.size () == 0 {
      return *typ;
    }
    for tp in added {
      tps.push tp;
    }
    let new_fun = IrType.new_fun (ctx.mod_reg, new_arg, ft.ret.get ());
    new_fun.pos <- cur.pos;
    return IrType.mk_forall_vars (ctx.mod_reg, &tps, new_fun);
  }
  *typ
}

fn elaborate_fn_regions(ctx: &Context 'm 'r, fn_val: &IrFunction 'm) -> IrFunction 'm {
  let inner_ctx = *ctx;
  for tp in fn_val.type_params {
    inner_ctx <- inner_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
  }
  let added = Vec.mk ctx.mod_reg;
  let counter = 0;
  let new_args = Vec.mk ctx.mod_reg;
  for a in fn_val.args {
    let new_t = elaborate_param_type (&inner_ctx, &a.typ, &added, &counter);
    new_args.push (struct { id = a.id, typ = new_t });
  }
  if added.size () == 0 {
    return *fn_val;
  }
  let new_tps = Vec.mk ctx.mod_reg;
  for tp in fn_val.type_params {
    new_tps.push tp;
  }
  for tp in added {
    new_tps.push tp;
  }
  let out = *fn_val;
  out.type_params <- new_tps;
  out.args <- new_args;
  out
}

fn elaborate_trait_decl_regions(
  ctx: &Context 'm 'r,
  trait_tps: &Vec 'm (TypeParam 'm (IrType 'm)),
  methods: &Vec 'm (IrSignature 'm)
) -> Vec 'm (IrSignature 'm) {
  let trait_ctx = *ctx;
  trait_ctx <- trait_ctx.add_bind_unchecked (Binding.new_type_param ("Self", IrKind.new_type (), Vec.mk ctx.mod_reg));
  for tp in trait_tps {
    trait_ctx <- trait_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
  }
  let out_methods = Vec.mk ctx.mod_reg;
  for m in methods {
    let inner_ctx = trait_ctx;
    for tp in m.type_params {
      inner_ctx <- inner_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
    }
    let added = Vec.mk ctx.mod_reg;
    let counter = 0;
    let new_args = Vec.mk ctx.mod_reg;
    for a in m.args {
      let new_t = elaborate_param_type (&inner_ctx, &a.typ, &added, &counter);
      new_args.push (struct { id = a.id, typ = new_t });
    }
    if added.size () == 0 {
      out_methods.push m;
    } else {
      let new_tps = Vec.mk ctx.mod_reg;
      for tp in m.type_params {
        new_tps.push tp;
      }
      for tp in added {
        new_tps.push tp;
      }
      let nm = m;
      nm.type_params <- new_tps;
      nm.args <- new_args;
      out_methods.push nm;
    }
  }
  out_methods
}

fn elaborate_decl_regions(ctx: &Context 'm 'r, d: &IrDecl 'm) -> IrDecl 'm {
  match d.data {
    term_decl td => {
      let etyp = elaborate_term_decl_regions (ctx, &td.typ);
      let nd = IrDecl.new_term (td.id, etyp, d.export_flag, d.pos);
      nd.is_extern <- d.is_extern;
      nd.module_id <- d.module_id;
      nd
    },
    trait_decl tr => {
      let emethods = elaborate_trait_decl_regions (ctx, &tr.type_params, &tr.methods);
      let nd = IrDecl.new_trait (tr.id, tr.type_params, emethods, d.export_flag, d.pos);
      nd.is_extern <- d.is_extern;
      nd.module_id <- d.module_id;
      nd
    },
    impl_decl im => {
      let emethods = elaborate_trait_decl_regions (ctx, &im.type_params, &im.methods);
      let nd = IrDecl.new_impl (im.case_val, im.type_params, im.trait_type, im.type_name, emethods, d.pos);
      nd.export_flag <- d.export_flag;
      nd.is_extern <- d.is_extern;
      nd.module_id <- d.module_id;
      nd
    },
    _ => *d
  }
}

fn elaborate_trait_impl_regions(ctx: &Context 'm 'r, ti: &IrTraitImpl 'm) -> IrTraitImpl 'm {
  let impl_ctx = *ctx;
  for tp in ti.type_params {
    impl_ctx <- impl_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
  }
  let new_methods = Vec.mk ctx.mod_reg;
  let changed = false;
  for m in ti.methods {
    let em = elaborate_fn_regions (&impl_ctx, &m);
    if em.type_params.size () != m.type_params.size () {
      changed <- true;
    }
    new_methods.push em;
  }
  if !changed {
    return *ti;
  }
  let out = *ti;
  out.methods <- new_methods;
  out
}

fn check_function_in_ctx(
  ctx: &Context 'm 'r,
  options: &TypecheckOptions,
  fn_val: &IrFunction 'm
) -> Result (IrFunction 'm, Context 'm 'r) (String 'r) {
  let ti0 = monotonic_now_ns ();
  let (inf_err, inf_fn, inf_ctx) = infer_function (ctx, fn_val);
  add_infer_ns (monotonic_now_ns () - ti0);
  if inf_err is some msg {
    let e = StringBuilder.mk ctx.reg;
    format (&e, "{fn_val.pos}:\n{msg}");
    return Result.err (e.freeze ());
  }
  if options.skip_term_typechecker {
    return Result.ok (inf_fn, inf_ctx);
  }
  let tc0 = monotonic_now_ns ();
  let (tc_err, tc_ctx) = typecheck_function (ctx, &inf_fn);
  add_typecheck_ns (monotonic_now_ns () - tc0);
  if tc_err is some rtm {
    return Result.err (rtm.clone_into ctx.reg);
  }
  Result.ok (inf_fn, tc_ctx)
}

fn check_trait_impl_in_ctx(
  ctx: &Context 'm 'r,
  options: &TypecheckOptions,
  local_types: &Set 'r (String 'm),
  ti: &IrTraitImpl 'm
) -> Result (IrTraitImpl 'm) (String 'r) {
  let bv = ti.type_name.base_name ();
  if bv == "" {
    let err = StringBuilder.mk ctx.reg;
    format (&err, "{ti.pos}: invalid type in impl: {ti.type_name}");
    return Result.err (err.freeze ());
  }
  let base_type = bv.clone_into ctx.mod_reg;
  let trait_bv = ti.trait_type.base_name ();
  let trait_base = trait_bv.clone_into ctx.mod_reg;
  let is_local_trait = ti.case_val is trait_impl && local_types.contains &trait_base;
  if !(local_types.contains &base_type) && !is_local_trait && bv != "Ptr" {
    let err = StringBuilder.mk ctx.reg;
    format (&err, "{ti.pos}: coherence violation: cannot implement trait for foreign type \"{bv}\"");
    return Result.err (err.freeze ());
  }

  let method_ctx = *ctx;
  for tp in ti.type_params {
    method_ctx <- method_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
  }

  if ti.case_val is inherent_impl {
    let new_methods = Vec.mk ctx.mod_reg;
    for m in ti.methods {
      let (checked_m, _) = check_function_in_ctx (&method_ctx, options, &m)?;
      new_methods.push checked_m;
    }
    let out_ti = *ti;
    out_ti.methods <- new_methods;
    return Result.ok out_ti;
  }

  let trait_name = ti.trait_type.base_name ();
  let trait_name_r = trait_name.clone_into ctx.mod_reg;
  let opt_tr = ctx.lookup_trait &trait_name_r;
  let tr = match opt_tr {
    some v => v,
    none _ => {
      let err = StringBuilder.mk ctx.reg;
      format (&err, "trait \"{trait_name}\" not found");
      return Result.err (err.freeze ());
    }
  };

  let impl_by_name = Map.mk ctx.reg;
  let mn = ti.methods.size ();
  for mi in Range.mk (0, mn) {
    let m = ti.methods.get mi;
    impl_by_name.insert (m.id, mi);
  }

  let new_methods = ti.methods;
  let trait_args = ti.trait_type.app_args ctx.mod_reg;

  for tm in tr.methods {
    let opt_idx = impl_by_name.get (&(tm.id));
    let idx = match opt_idx {
      some v => v,
      none _ => {
        let e = StringBuilder.mk ctx.reg;
        format (&e, "method \"{tm.id}\" of trait {ti.trait_type} is not implemented for {ti.type_name}");
        return Result.err (e.freeze ());
      }
    };
    let impl_m = new_methods.get idx;

    let exp_args = Vec.mk ctx.mod_reg;
    let ean = tm.args.size ();
    for a in tm.args {
      let st = IrType.substitute_var (&(a.typ), ctx.mod_reg, "Self", &(ti.type_name));
      let k = 0;
      for k < tr.type_params.size () && k < trait_args.size () {
        let tp = tr.type_params.get k;
        let ta = trait_args.get k;
        st <- IrType.substitute_var (&st, ctx.mod_reg, tp.var, &ta);
        k <- k + 1;
      }
      exp_args.push st;
    }
    let exp_ret = IrType.substitute_var (&(tm.ret_type), ctx.mod_reg, "Self", &(ti.type_name));
    let rk = 0;
    for rk < tr.type_params.size () && rk < trait_args.size () {
      let tp = tr.type_params.get rk;
      let ta = trait_args.get rk;
      exp_ret <- IrType.substitute_var (&exp_ret, ctx.mod_reg, tp.var, &ta);
      rk <- rk + 1;
    }
    let exp_arg_t = if ean == 1 { exp_args.get 0 } else { IrType.new_tuple exp_args };
    let exp_type = IrType.new_fun (ctx.mod_reg, exp_arg_t, exp_ret);
    let empn = tm.type_params.size ();
    let empi = empn - 1;
    for empi >= 0 {
      exp_type <- IrType.new_forall (ctx.mod_reg, tm.type_params.get empi, exp_type);
      empi <- empi - 1;
    }

    let act_args = Vec.mk ctx.mod_reg;
    let aan = impl_m.args.size ();
    for a in impl_m.args {
      act_args.push a.typ;
    }
    let act_arg_t = if aan == 1 { act_args.get 0 } else { IrType.new_tuple act_args };
    let act_type = IrType.new_fun (ctx.mod_reg, act_arg_t, impl_m.ret_type);
    let ampn = impl_m.type_params.size ();
    let ampi = ampn - 1;
    for ampi >= 0 {
      act_type <- IrType.new_forall (ctx.mod_reg, impl_m.type_params.get ampi, act_type);
      ampi <- ampi - 1;
    }

    let sub1 = subtype (&method_ctx, &exp_type, &act_type);
    let sub2 = subtype (&method_ctx, &act_type, &exp_type);
    if sub1 is err || sub2 is err {
      let e = StringBuilder.mk ctx.reg;
      format (&e, "method \"{impl_m.id}\" has type {act_type} that does not match trait signature {exp_type}");
      return Result.err (e.freeze ());
    }
    let (checked_m, _) = check_function_in_ctx (&method_ctx, options, &impl_m)?;
    new_methods.set (idx, checked_m);
  }

  let out_ti = *ti;
  out_ti.methods <- new_methods;
  Result.ok out_ti
}

pub fn comp_typecheck_module_from_file(
  q: &CompQuerier 'm,
  options: TypecheckOptions,
  base_filename: String 'r
) -> Result (IrTypedModule 'm) (String 'm) {
  comp_typecheck_module_from_file_in (q.reg, q, options, base_filename)
}
}

fn comp_typecheck_module_from_file_in ['s: Region, 'm: Region, 'f: Region](
  mod_reg: RegionHandle 'm,
  q: &CompQuerier 's,
  options: TypecheckOptions,
  base_filename: String 'f
) -> Result (IrTypedModule 'm) (String 'm) {
  let mod = (comp_normalize_module_in (mod_reg, q, base_filename))?;
  let (tc_err, typed) = typecheck_module (mod_reg, options, &mod);
  if tc_err is some msg {
    return Result.err msg;
  }
  Result.ok typed
}
