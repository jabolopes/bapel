implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.compiler.ir
  bapel.compiler.ts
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
  if !(local_types.contains (&base_type)) && bv != "Ptr" {
    let err = StringBuilder::mk ctx.reg;
    let ps = ti.pos.to_string ctx.reg;
    err.append ps;
    err.append ": coherence violation: cannot implement trait for foreign type \"";
    err.append bv;
    err.append "\"";
    return Result::err (err.freeze ());
  }

  let method_ctx = *ctx;
  let ntp = ti.type_params.size ();
  let tpi = 0;
  for tpi < ntp {
    let tp = ti.type_params.get tpi;
    method_ctx <- method_ctx.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
    tpi <- tpi + 1;
  }

  let is_inherent = match ti.case_val {
    inherent_impl _ => true,
    trait_impl _ => false
  };

  if is_inherent {
    let new_methods = Vec::mk ctx.mod_reg;
    let mn = ti.methods.size ();
    let mi = 0;
    for mi < mn {
      let m = ti.methods.get mi;
      let r = check_function_in_ctx (&method_ctx, options, &m)?;
      new_methods.push r.0;
      mi <- mi + 1;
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
  let mi = 0;
  for mi < mn {
    let m = ti.methods.get mi;
    impl_by_name.insert (m.id, mi);
    mi <- mi + 1;
  }

  let new_methods = ti.methods;
  let trait_args = ti.trait_type.app_args ctx.mod_reg;

  let tmn = tr.methods.size ();
  let tmi = 0;
  for tmi < tmn {
    let tm = tr.methods.get tmi;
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
    let eai = 0;
    for eai < ean {
      let a = tm.args.get eai;
      let st = IrType::substitute_var (&(a.typ), ctx.mod_reg, "Self", &(ti.type_name));
      let k = 0;
      for k < tr.type_params.size () && k < trait_args.size () {
        let tp = tr.type_params.get k;
        let ta = trait_args.get k;
        st <- IrType::substitute_var (&st, ctx.mod_reg, tp.var, &ta);
        k <- k + 1;
      }
      exp_args.push st;
      eai <- eai + 1;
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

    let act_args = Vec::mk ctx.mod_reg;
    let aan = impl_m.args.size ();
    let aai = 0;
    for aai < aan {
      let a = impl_m.args.get aai;
      act_args.push a.typ;
      aai <- aai + 1;
    }
    let act_arg_t = if aan == 1 { act_args.get 0 } else { IrType::new_tuple act_args };
    let act_type = IrType::new_fun (ctx.mod_reg, act_arg_t, impl_m.ret_type);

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
    tmi <- tmi + 1;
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
    ffi_decls = Vec::mk mod_reg,
    decls = Vec::mk mod_reg,
    trait_impls = Vec::mk mod_reg,
    functions = Vec::mk mod_reg
  };

  region tc : Global {
  let base_ctx = if options.skip_default_context {
    Context::empty ['m, tc] (mod_reg, tc)
  } else {
    new_default_context ['m, tc] (mod_reg, tc)
  };

  // Step 1: Index cached imports by ModuleID.
  let decls_by_mod = Map::mk tc;
  let nin = mod.import_decls.size ();
  let ini = 0;
  for ini < nin {
    let d = mod.import_decls.get ini;
    let fn_key = d.pos.filename;
    let opt_v = decls_by_mod.get (&fn_key);
    let v = match opt_v { some val => val, none _ => Vec::mk tc };
    v.push d;
    decls_by_mod.insert (fn_key, v);
    ini <- ini + 1;
  }

  let deps_by_mod = Map::mk tc;
  let nimp = mod.mod_imports.size ();
  let impi = 0;
  for impi < nimp {
    let im = mod.mod_imports.get impi;
    deps_by_mod.insert (im.module_id.name, im.deps);
    impi <- impi + 1;
  }

  // Step 2: Collect & topologically sort module-local declarations.
  let merged_decls = Vec::mk mod_reg;
  let local_types = Set::mk tc;
  let symbols = Map::mk [tc, String 'm, SymbolStatus 'm] tc;

  let nfiles = mod.files.size ();
  let fi = 0;
  let err = Optional::none ();
  for fi < nfiles && (match err { none _ => true, some _ => false }) {
    let f = mod.files.get fi;
    let is_ffi = match f.case_val {
      file_ffi _ => true,
      _ => false
    };
    let dn = f.decls.size ();
    let di = 0;
    for di < dn && (match err { none _ => true, some _ => false }) {
      let d = f.decls.get di;
      merged_decls.push d;
      match d.data {
        name_decl nd => { local_types.insert nd.id; () },
        alias_decl ad => { local_types.insert ad.id; () },
        term_decl td => {
          if !is_ffi {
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
          }
        },
        _ => ()
      }
      di <- di + 1;
    }
    fi <- fi + 1;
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

  // Step 3: Build per-file checking contexts.
  let file_ctxs = Vec::mk tc;
  let ci = 0;
  for ci < nfiles && (match err { none _ => true, some _ => false }) {
    let f = mod.files.get ci;
    let is_ffi = match f.case_val {
      file_ffi _ => true,
      _ => false
    };
    if is_ffi {
      file_ctxs.push (Context::empty ['m, tc] (mod_reg, tc));
      ()
    } else {
      let ctx = base_ctx;
      // Reachable imports DFS
      let order = Vec::mk tc;
      let visited = Map::mk tc;
      let stack = Vec::mk tc;
      let fin = f.file_imports.size ();
      let fii = 0;
      for fii < fin {
        let imp = f.file_imports.get fii;
        if !(visited.contains (&(imp.module_id.name))) {
          visited.insert (imp.module_id.name, true);
          stack.push imp.module_id.name;
          ()
        }
        fii <- fii + 1;
      }
      for stack.size () > 0 {
        let cur = stack.get (stack.size () - 1);
        stack.pop_back ();
        order.push cur;
        let opt_deps = deps_by_mod.get (&cur);
        match opt_deps {
          some deps => {
            let dn = deps.size ();
            let di = 0;
            for di < dn {
              let dep = deps.get di;
              if !(visited.contains (&(dep.name))) {
                visited.insert (dep.name, true);
                stack.push dep.name;
                ()
              }
              di <- di + 1;
            }
          },
          none _ => ()
        }
      }

      let file_import_decls = Vec::mk mod_reg;
      let on = order.size ();
      let oi = 0;
      for oi < on {
        let mname = order.get oi;
        let opt_md = decls_by_mod.get (&mname);
        match opt_md {
          some md => {
            let mdn = md.size ();
            let mdi = 0;
            for mdi < mdn {
              file_import_decls.push (md.get mdi);
              mdi <- mdi + 1;
            }
          },
          none _ => ()
        }
        oi <- oi + 1;
      }

      let fin_res = comp_finalize_decls (mod_reg, &file_import_decls);
      match fin_res.0 {
        some _ => {
          err <- fin_res.0;
        },
        none _ => {
          let fid = fin_res.1;
          let fidn = fid.size ();
          let fidi = 0;
          for fidi < fidn && (match err { none _ => true, some _ => false }) {
            let d = fid.get fidi;
            let ar = ctx.add_symbol (&d);
            match ar.0 {
              some msg => { err <- Optional::some (String::from_view (mod_reg, msg)); () },
              none _ => { ctx <- ar.1; () }
            }
            fidi <- fidi + 1;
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
              let ofi = 0;
              for ofi < nfiles && (match err { none _ => true, some _ => false }) {
                let ofile = mod.files.get ofi;
                let of_ffi = match ofile.case_val {
                  file_ffi _ => true,
                  _ => false
                };
                if !of_ffi {
                  let tin = ofile.trait_impls.size ();
                  let tii = 0;
                  for tii < tin && (match err { none _ => true, some _ => false }) {
                    let ti = ofile.trait_impls.get tii;
                    let td = ti.to_decl mod_reg;
                    let ar = ctx.add_symbol (&td);
                    match ar.0 {
                      some msg => { err <- Optional::some (String::from_view (mod_reg, msg)); () },
                      none _ => { ctx <- ar.1; () }
                    }
                    tii <- tii + 1;
                  }
                }
                ofi <- ofi + 1;
              }
            },
            some _ => ()
          }
          match err {
            none _ => {
              let fdn = f.decls.size ();
              let fdi = 0;
              for fdi < fdn && (match err { none _ => true, some _ => false }) {
                let d = f.decls.get fdi;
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
          file_ctxs.push ctx;
          ()
        }
      }
    }
    ci <- ci + 1;
  }
  match err {
    some _ => { return (err, empty_typed); },
    none _ => ()
  }

  // Step 4: Infer & verify bodies per file.
  let out_ffi_decls = Vec::mk mod_reg;
  let out_decls = Vec::mk mod_reg;
  let out_trait_impls = Vec::mk mod_reg;
  let out_functions = Vec::mk mod_reg;

  let bi = 0;
  for bi < nfiles && (match err { none _ => true, some _ => false }) {
    let f = mod.files.get bi;
    let is_ffi = match f.case_val {
      file_ffi _ => true,
      _ => false
    };
    if is_ffi {
      let dn = f.decls.size ();
      let di = 0;
      for di < dn {
        out_ffi_decls.push (f.decls.get di);
        di <- di + 1;
      }
    } else {
      let dn = f.decls.size ();
      let di = 0;
      for di < dn {
        out_decls.push (f.decls.get di);
        di <- di + 1;
      }

      let ctx = file_ctxs.get bi;
      let fnn = f.functions.size ();
      let fni = 0;
      for fni < fnn && (match err { none _ => true, some _ => false }) {
        let fn_val = f.functions.get fni;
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

      let tin = f.trait_impls.size ();
      let tii = 0;
      for tii < tin && (match err { none _ => true, some _ => false }) {
        let ti = f.trait_impls.get tii;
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
        tii <- tii + 1;
      }
    }
    bi <- bi + 1;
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
          if st.declared && !(st.defined) {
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
  let cleaned_ffi = clean_decls (mod_reg, &out_ffi_decls);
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
    ffi_decls = cleaned_ffi,
    decls = fin_decls.1,
    trait_impls = cleaned_impls,
    functions = out_functions
  };
  (Optional::none (), typed)
  }
}

pub fn comp_typecheck_module_from_file ['s: Region, 'f: Region](
  q: &CompQuerier 's,
  options: TypecheckOptions,
  base_filename: String 'f
) -> Result (IrTypedModule 's) (String 's) {
  let mod = (comp_normalize_module (q, base_filename))?;
  let res = typecheck_module (q.reg, options, &mod);
  match res.0 {
    some msg => { return Result::err msg; },
    none _ => ()
  }
  Result::ok res.1
}
