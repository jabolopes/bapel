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
  let empty_typed = struct IrTypedModule {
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

  // Step 1: Collect module-local types and declared symbols.
  let local_types = Set.mk tc_reg;
  let symbols: Map tc_reg (String 'm) (SymbolStatus 'm) = Map.mk tc_reg;

  for d in mod.decls {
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
        let st = struct SymbolStatus { sym_decl = d, declared = true, defined = false };
        symbols.insert (td.id, st);
      },
      _ => ()
    }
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
  for d in mod.decls {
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
    let seen_inh_methods = Set.mk tmp;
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
    let st = struct SymbolStatus { sym_decl = d, declared = was_declared, defined = true };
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

  let typed = struct IrTypedModule {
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

pub fn comp_typecheck_module_from_file(
  q: &CompQuerier 'm,
  options: TypecheckOptions,
  base_filename: String
) -> Result (IrTypedModule 'm) (String 'm) {
  comp_typecheck_module_from_file_in (q.reg, q, options, base_filename)
}

fn comp_typecheck_module_from_file_in(
  mod_reg: RegionHandle 'm,
  q: &CompQuerier,
  options: TypecheckOptions,
  base_filename: String
) -> Result (IrTypedModule 'm) (String 'm) {
  let mod = (comp_normalize_module_in (mod_reg, q, base_filename))?;
  let (tc_err, typed) = typecheck_module (mod_reg, options, &mod);
  if tc_err is some msg {
    return Result.err msg;
  }
  Result.ok typed
}
}

scope ['m: Region, 'r: Region] {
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
}
