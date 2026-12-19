implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.compiler.ts
  bapel.core
  bapel.region
}

pub type TypecheckOptions = struct {
  skip_default_context: bool,
  skip_term_typechecker: bool,
  skip_undefined_term_checks: bool
}

type SymbolStatus ['m: Region] = struct {
  sym_decl: IrDecl 'm,
  declared: bool,
  defined: bool
}

fn operator_type ['m: Region, 's: Region](mod_reg: RegionHandle 'm, op: String 's) -> IrType 'm {
  let bool_t: IrType 'm = IrType::new_name "bool";
  let a_var: IrType 'm = IrType::new_var "a";
  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = "a",
    kind = IrKind::new_type (),
    bounds = Vec::mk mod_reg
  };
  if op == "||" || op == "&&" {
    let args = Vec::mk mod_reg;
    args.push bool_t;
    args.push bool_t;
    return IrType::new_fun (mod_reg, IrType::new_tuple args, bool_t);
  }
  if op == "!" {
    return IrType::new_fun (mod_reg, bool_t, bool_t);
  }
  if op == "!=" || op == "==" || op == ">" || op == ">=" || op == "<" || op == "<=" {
    let args = Vec::mk mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple args, bool_t));
  }
  if op == "+" || op == "-" || op == "*" || op == "/" {
    let args = Vec::mk mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple args, a_var));
  }
  IrType::new_unit ()
}

scope ['m: Region, 'r: Region] {
pub fn new_default_context(mod_reg: RegionHandle 'm, reg: RegionHandle 'r) -> Context 'm 'r {
  let ctx = Context::empty ['m, 'r] (mod_reg, reg);
  let k = IrKind::new_type ();

  ctx <- ctx.add_bind_unchecked (Binding::new_const ("bool", k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("i8", k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("i16", k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("i32", k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("i64", k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("f32", k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("f64", k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("void", k));

  let bool_t: IrType 'm = IrType::new_name "bool";
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("true", bool_t));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("false", bool_t));

  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("||", operator_type (mod_reg, "||")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("&&", operator_type (mod_reg, "&&")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("!=", operator_type (mod_reg, "!=")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("==", operator_type (mod_reg, "==")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (">", operator_type (mod_reg, ">")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (">=", operator_type (mod_reg, ">=")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("<", operator_type (mod_reg, "<")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("<=", operator_type (mod_reg, "<=")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("+", operator_type (mod_reg, "+")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("-", operator_type (mod_reg, "-")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("*", operator_type (mod_reg, "*")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("/", operator_type (mod_reg, "/")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl ("!", operator_type (mod_reg, "!")));

  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = "a",
    kind = k,
    bounds = Vec::mk ['m, IrType 'm] ctx.mod_reg
  };
  let a_var: IrType 'm = IrType::new_var "a";
  let unit_t = IrType::new_unit ();

  // ifthen: forall ['a] (bool, 'a) -> ()
  let ifthen_args = Vec::mk mod_reg;
  ifthen_args.push bool_t;
  ifthen_args.push a_var;
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (
    "ifthen",
    IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple ifthen_args, unit_t))
  ));

  // ifelse: forall ['a] (bool, 'a, 'a) -> 'a
  let ifelse_args = Vec::mk mod_reg;
  ifelse_args.push bool_t;
  ifelse_args.push a_var;
  ifelse_args.push a_var;
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (
    "ifelse",
    IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple ifelse_args, a_var))
  ));

  // Built-in region types: Static, Global :: Region; RegionHandle :: Region -> *; RegionPtr, RegionMutPtr :: Region -> * -> *
  let rk = IrKind::new_region ();
  let rhandle_k = IrKind::new_arrow (mod_reg, rk, k);
  let rptr_k = IrKind::new_arrow (mod_reg, rk, IrKind::new_arrow (mod_reg, k, k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("Static", rk));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("Global", rk));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("RegionHandle", rhandle_k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("String", rhandle_k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("RegionPtr", rptr_k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const ("RegionMutPtr", rptr_k));

  ctx
}

fn check_function_in_ctx(
  ctx: &Context 'm 'r,
  options: &TypecheckOptions,
  fn_val: &IrFunction 'm
) -> Result (IrFunction 'm, Context 'm 'r) (String 'r) {
  let ri = infer_function (ctx, fn_val);
  match ri.0 {
    some msg => {
      let e = StringBuilder::mk ctx.reg;
      let ps = fn_val.pos.to_string ctx.reg;
      e.append ps;
      e.append ":\n";
      e.append msg;
      return Result::err (e.freeze ());
    },
    none _ => ()
  }
  if options.skip_term_typechecker {
    let pair = (ri.1, ri.2);
    return Result::ok pair;
  }
  let rt = typecheck_function (ctx, &(ri.1));
  match rt.0 {
    some rtm => {
      return Result::err (String::from_view (ctx.reg, rtm));
    },
    none _ => ()
  }
  let pair = (ri.1, rt.1);
  Result::ok pair
}

fn check_trait_impl_in_ctx(
  ctx: &Context 'm 'r,
  options: &TypecheckOptions,
  local_types: &Set 'r (String 'm),
  ti: &IrTraitImpl 'm
) -> Result (IrTraitImpl 'm) (String 'r) {
  let bv = ti.type_name.base_name ();
  if bv == "" {
    let err = StringBuilder::mk ctx.reg;
    let ps = ti.pos.to_string ctx.reg;
    err.append ps;
    err.append ": invalid type in impl: ";
    ir_type_write ['m, 'r] (&err, &(ti.type_name));
    return Result::err (err.freeze ());
  }
  let base_type = String::from_view (ctx.mod_reg, bv);
  let trait_bv = ti.trait_type.base_name ();
  let trait_base = String::from_view (ctx.mod_reg, trait_bv);
  let is_local_trait = match ti.case_val {
    trait_impl _ => local_types.contains (&trait_base),
    inherent_impl _ => false
  };
  if !(local_types.contains (&base_type)) && !is_local_trait && bv != "Ptr" {
    let err = StringBuilder::mk ctx.reg;
    let ps = ti.pos.to_string ctx.reg;
    err.append ps;
    err.append ": coherence violation: cannot implement trait for foreign type \"";
    err.append bv;
    err.append "\"";
    return Result::err (err.freeze ());
  }

  let method_ctx = *ctx;
  for tp in ti.type_params {
    method_ctx <- method_ctx.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
  }

  let is_inherent = match ti.case_val {
    inherent_impl _ => true,
    trait_impl _ => false
  };

  if is_inherent {
    let new_methods = Vec::mk ctx.mod_reg;
    for m in ti.methods {
      let r = check_function_in_ctx (&method_ctx, options, &m)?;
      new_methods.push r.0;
    }
    let out_ti = *ti;
    out_ti.methods <- new_methods;
    return Result::ok out_ti;
  }

  let trait_name = ti.trait_type.base_name ();
  let trait_name_r = String::from_view (ctx.mod_reg, trait_name);
  let opt_tr = ctx.lookup_trait (&trait_name_r);
  let tr = match opt_tr {
    some v => v,
    none _ => {
      let err = StringBuilder::mk ctx.reg;
      err.append "trait \"";
      err.append trait_name;
      err.append "\" not found";
      return Result::err (err.freeze ());
    }
  };

  let impl_by_name = Map::mk ctx.reg;
  let mn = ti.methods.size ();
  for mi in Range::mk (0, mn) {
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
        let e = StringBuilder::mk ctx.reg;
        e.append "method \"";
        e.append tm.id;
        e.append "\" of trait ";
        ir_type_write ['m, 'r] (&e, &(ti.trait_type));
        e.append " is not implemented for ";
        ir_type_write ['m, 'r] (&e, &(ti.type_name));
        return Result::err (e.freeze ());
      }
    };
    let impl_m = new_methods.get idx;

    let exp_args = Vec::mk ctx.mod_reg;
    let ean = tm.args.size ();
    for a in tm.args {
      let st = IrType::substitute_var (&(a.typ), ctx.mod_reg, "Self", &(ti.type_name));
      let k = 0;
      for k < tr.type_params.size () && k < trait_args.size () {
        let tp = tr.type_params.get k;
        let ta = trait_args.get k;
        st <- IrType::substitute_var (&st, ctx.mod_reg, tp.var, &ta);
        k <- k + 1;
      }
      exp_args.push st;
    }
    let exp_ret = IrType::substitute_var (&(tm.ret_type), ctx.mod_reg, "Self", &(ti.type_name));
    let rk = 0;
    for rk < tr.type_params.size () && rk < trait_args.size () {
      let tp = tr.type_params.get rk;
      let ta = trait_args.get rk;
      exp_ret <- IrType::substitute_var (&exp_ret, ctx.mod_reg, tp.var, &ta);
      rk <- rk + 1;
    }
    let exp_arg_t = if ean == 1 { exp_args.get 0 } else { IrType::new_tuple exp_args };
    let exp_type = IrType::new_fun (ctx.mod_reg, exp_arg_t, exp_ret);
    let empn = tm.type_params.size ();
    let empi = empn - 1;
    for empi >= 0 {
      exp_type <- IrType::new_forall (ctx.mod_reg, tm.type_params.get empi, exp_type);
      empi <- empi - 1;
    }

    let act_args = Vec::mk ctx.mod_reg;
    let aan = impl_m.args.size ();
    for a in impl_m.args {
      act_args.push a.typ;
    }
    let act_arg_t = if aan == 1 { act_args.get 0 } else { IrType::new_tuple act_args };
    let act_type = IrType::new_fun (ctx.mod_reg, act_arg_t, impl_m.ret_type);
    let ampn = impl_m.type_params.size ();
    let ampi = ampn - 1;
    for ampi >= 0 {
      act_type <- IrType::new_forall (ctx.mod_reg, impl_m.type_params.get ampi, act_type);
      ampi <- ampi - 1;
    }

    let sub1 = subtype (&method_ctx, &exp_type, &act_type);
    let sub2 = subtype (&method_ctx, &act_type, &exp_type);
    let sub_err = match sub1 {
      some _ => true,
      none _ => match sub2 {
        some _ => true,
        none _ => false
      }
    };
    if sub_err {
      let e = StringBuilder::mk ctx.reg;
      e.append "method \"";
      e.append impl_m.id;
      e.append "\" has type ";
      ir_type_write ['m, 'r] (&e, &act_type);
      e.append " that does not match trait signature ";
      ir_type_write ['m, 'r] (&e, &exp_type);
      return Result::err (e.freeze ());
    }
    let r = check_function_in_ctx (&method_ctx, options, &impl_m)?;
    new_methods.set (idx, r.0);
  }

  let out_ti = *ti;
  out_ti.methods <- new_methods;
  Result::ok out_ti
}
}

pub fn typecheck_module ['m: Region](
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
    decls = Vec::mk mod_reg,
    trait_impls = Vec::mk mod_reg,
    functions = Vec::mk mod_reg
  };

  region tc_reg : Global {
  let base_ctx = if options.skip_default_context {
    Context::empty ['m, tc_reg] (mod_reg, tc_reg)
  } else {
    new_default_context ['m, tc_reg] (mod_reg, tc_reg)
  };

  // Step 1: Collect & topologically sort module-local declarations.
  let merged_decls = Vec::mk mod_reg;
  let local_types = Set::mk tc_reg;
  let symbols = Map::mk [tc_reg, String 'm, SymbolStatus 'm] tc_reg;
  let err = Optional::none ();

  let nd = mod.decls.size ();
  let di = 0;
  for di < nd && (match err { none _ => true, some _ => false }) {
    let d = mod.decls.get di;
    merged_decls.push d;
    match d.data {
      name_decl nd_ => { local_types.insert nd_.id; () },
      alias_decl ad => { local_types.insert ad.id; () },
      trait_decl tr => { local_types.insert tr.id; () },
      term_decl td => {
        let opt_s = symbols.get (&(td.id));
        let already_decl = match opt_s {
          some sv => sv.declared,
          none _ => false
        };
        if already_decl {
          let e = StringBuilder::mk mod_reg;
          let ps = d.pos.to_string mod_reg;
          e.append ps;
          e.append ": symbol \"";
          e.append td.id;
          e.append "\" already declared";
          err <- Optional::some (e.freeze ());
        } else {
          let st = struct { sym_decl = d, declared = true, defined = false };
          symbols.insert (td.id, st);
          ()
        }
      },
      _ => ()
    }
    di <- di + 1;
  }
  match err {
    some _ => { return (err, empty_typed); },
    none _ => ()
  }

  let sort_res = comp_topo_sort_decls (mod_reg, &merged_decls);
  match sort_res.0 {
    some _ => { return (sort_res.0, empty_typed); },
    none _ => ()
  }
  let sorted_decls = sort_res.1;

  // Step 2: Build single whole-module checking context.
  let ctx = base_ctx;
  let nin = mod.import_decls.size ();
  let ini = 0;
  for ini < nin && (match err { none _ => true, some _ => false }) {
    let d = mod.import_decls.get ini;
    let ar = ctx.add_symbol (&d);
    match ar.0 {
      some msg => { err <- Optional::some (String::from_view (mod_reg, msg)); () },
      none _ => { ctx <- ar.1; () }
    }
    ini <- ini + 1;
  }
  match err {
    none _ => {
      ctx <- ctx.enter_scope ();
      let sdn = sorted_decls.size ();
      let sdi = 0;
      for sdi < sdn && (match err { none _ => true, some _ => false }) {
        let d = sorted_decls.get sdi;
        let ar = ctx.add_symbol (&d);
        match ar.0 {
          some msg => { err <- Optional::some (String::from_view (mod_reg, msg)); () },
          none _ => { ctx <- ar.1; () }
        }
        sdi <- sdi + 1;
      }
    },
    some _ => ()
  }
  match err {
    none _ => {
      let tin = mod.trait_impls.size ();
      region tmp : Global {
        let seen_inh_methods = Set::mk [tmp, String tmp] tmp;
        let tii = 0;
        for tii < tin && (match err { none _ => true, some _ => false }) {
          let ti = mod.trait_impls.get tii;
          match ti.case_val {
            inherent_impl _ => {
              let bn = ti.type_name.base_name ();
              let mn = ti.methods.size ();
              let mi = 0;
              for mi < mn && (match err { none _ => true, some _ => false }) {
                let m = ti.methods.get mi;
                let ksb = StringBuilder::mk tmp;
                ksb.append bn;
                ksb.append "::";
                ksb.append m.id;
                let key = ksb.freeze ();
                if seen_inh_methods.contains &key {
                  let e = StringBuilder::mk mod_reg;
                  let ps = m.pos.to_string mod_reg;
                  e.append ps;
                  e.append ": duplicate inherent method \"";
                  e.append m.id;
                  e.append "\" for type \"";
                  e.append bn;
                  e.append "\"";
                  err <- Optional::some (e.freeze ());
                } else {
                  seen_inh_methods.insert key;
                  ()
                }
                mi <- mi + 1;
              }
            },
            trait_impl _ => ()
          }
          match err {
            none _ => {
              let td = ti.to_decl mod_reg;
              let ar = ctx.add_symbol &td;
              match ar.0 {
                some msg => { err <- Optional::some (String::from_view (mod_reg, msg)); () },
                none _ => { ctx <- ar.1; () }
              }
            },
            some _ => ()
          }
          tii <- tii + 1;
        }
        ()
      };
    },
    some _ => ()
  }
  match err {
    none _ => {
      let fdi = 0;
      for fdi < nd && (match err { none _ => true, some _ => false }) {
        let d = mod.decls.get fdi;
        let wf = is_wellformed_decl (&ctx, &d);
        match wf {
          some wfs => {
            let e = StringBuilder::mk mod_reg;
            let ps = d.pos.to_string mod_reg;
            e.append ps;
            e.append ": ";
            e.append wfs;
            err <- Optional::some (e.freeze ());
          },
          none _ => ()
        }
        fdi <- fdi + 1;
      }
    },
    some _ => ()
  }
  match err {
    some _ => { return (err, empty_typed); },
    none _ => ()
  }

  // Step 3: Infer & verify bodies across the module.
  let out_decls = mod.decls;
  let out_trait_impls = Vec::mk mod_reg;
  let out_functions = Vec::mk mod_reg;

  let fnn = mod.functions.size ();
  let fni = 0;
  for fni < fnn && (match err { none _ => true, some _ => false }) {
    let fn_val = mod.functions.get fni;
    let d = fn_val.to_decl mod_reg;
    let id = d.id mod_reg;
    let opt_s = symbols.get (&id);
    let was_declared = match opt_s {
      some sv => sv.declared,
      none _ => false
    };
    let was_defined = match opt_s {
      some sv => sv.defined,
      none _ => false
    };
    if was_defined {
      let e = StringBuilder::mk mod_reg;
      let ps = d.pos.to_string mod_reg;
      e.append ps;
      e.append ": symbol \"";
      e.append id;
      e.append "\" already defined";
      err <- Optional::some (e.freeze ());
    } else {
      let st = struct { sym_decl = d, declared = was_declared, defined = true };
      symbols.insert (id, st);
      let r = check_function_in_ctx (&ctx, &options, &fn_val);
      match r {
        ok pair => {
          ctx <- pair.1;
          out_functions.push pair.0;
          ()
        },
        err msg => {
          err <- Optional::some (String::from_view (mod_reg, msg));
        }
      }
    }
    fni <- fni + 1;
  }

  let tin = mod.trait_impls.size ();
  let tii = 0;
  for tii < tin && (match err { none _ => true, some _ => false }) {
    let ti = mod.trait_impls.get tii;
    if ti.is_extern {
      out_trait_impls.push ti;
      ()
    } else {
      let r = check_trait_impl_in_ctx (&ctx, &options, &local_types, &ti);
      match r {
        ok checked_ti => {
          out_trait_impls.push checked_ti;
          ()
        },
        err msg => {
          err <- Optional::some (String::from_view (mod_reg, msg));
        }
      }
    }
    tii <- tii + 1;
  }
  match err {
    some _ => { return (err, empty_typed); },
    none _ => ()
  }

  // Step 5: Check undefined terms across the module.
  if !(options.skip_undefined_term_checks) {
    let skeys = symbols.keys ();
    let skn = skeys.size ();
    let ski = 0;
    for ski < skn && (match err { none _ => true, some _ => false }) {
      let k = skeys.get ski;
      let opt_st = symbols.get (&k);
      match opt_st {
        some st => {
          if st.declared && !(st.defined) && !(st.sym_decl.is_extern) {
            let e = StringBuilder::mk mod_reg;
            let ps = st.sym_decl.pos.to_string mod_reg;
            e.append ps;
            e.append ": symbol \"";
            e.append k;
            e.append "\" is declared but not defined";
            err <- Optional::some (e.freeze ());
          }
        },
        none _ => ()
      }
      ski <- ski + 1;
    }
  }
  match err {
    some _ => { return (err, empty_typed); },
    none _ => ()
  }

  // Step 6: Clean & sort declarations into IrTypedModule 'm.
  let fin_decls = comp_finalize_decls (mod_reg, &out_decls);
  match fin_decls.0 {
    some _ => { return (fin_decls.0, empty_typed); },
    none _ => ()
  }
  let cleaned_impls = clean_trait_impls (mod_reg, &out_trait_impls);

  let typed: IrTypedModule 'm = struct {
    module_id = mod.module_id,
    mod_imports = mod.mod_imports,
    mod_impls = mod.mod_impls,
    mod_flags = mod.mod_flags,
    import_decls = mod.import_decls,
    decls = fin_decls.1,
    trait_impls = cleaned_impls,
    functions = out_functions
  };
  (Optional::none (), typed)
  }
}

pub fn comp_typecheck_module_from_file_in ['s: Region, 'm: Region, 'f: Region](
  mod_reg: RegionHandle 'm,
  q: &CompQuerier 's,
  options: TypecheckOptions,
  base_filename: String 'f
) -> Result (IrTypedModule 'm) (String 'm) {
  let mod = (comp_normalize_module_in (mod_reg, q, base_filename))?;
  let res = typecheck_module (mod_reg, options, &mod);
  match res.0 {
    some msg => { return Result::err msg; },
    none _ => ()
  }
  Result::ok res.1
}

pub fn comp_typecheck_module_from_file ['s: Region, 'f: Region](
  q: &CompQuerier 's,
  options: TypecheckOptions,
  base_filename: String 'f
) -> Result (IrTypedModule 's) (String 's) {
  comp_typecheck_module_from_file_in (q.reg, q, options, base_filename)
}
