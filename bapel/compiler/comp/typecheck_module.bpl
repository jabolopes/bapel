implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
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

scope ['m: Region, 'r: Region] {
pub fn new_default_context(mod_reg: RegionHandle 'm, reg: RegionHandle 'r) -> Context 'm 'r {
  let ctx: Context 'm 'r = Context::empty ['m, 'r] (mod_reg, reg);
  let k: IrKind 'm = IrKind::new_type ();

  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "bool"), k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "i8"), k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "i16"), k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "i32"), k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "i64"), k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "f32"), k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "f64"), k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "void"), k));

  let bool_t: IrType 'm = IrType::new_name (String::from_view (mod_reg, "bool"));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "true"), bool_t));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "false"), bool_t));

  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "||"), operator_type (mod_reg, "||")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "&&"), operator_type (mod_reg, "&&")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "!="), operator_type (mod_reg, "!=")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "=="), operator_type (mod_reg, "==")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, ">"), operator_type (mod_reg, ">")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, ">="), operator_type (mod_reg, ">=")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "<"), operator_type (mod_reg, "<")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "<="), operator_type (mod_reg, "<=")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "+"), operator_type (mod_reg, "+")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "-"), operator_type (mod_reg, "-")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "*"), operator_type (mod_reg, "*")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "/"), operator_type (mod_reg, "/")));
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (String::from_view (mod_reg, "!"), operator_type (mod_reg, "!")));

  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = String::from_view (mod_reg, "a"),
    kind = k,
    bounds = Vec::mk ['m, IrType 'm] ctx.mod_reg
  };
  let a_var: IrType 'm = IrType::new_var (String::from_view (mod_reg, "a"));
  let unit_t: IrType 'm = IrType::new_unit ();

  // ifthen: forall ['a] (bool, 'a) -> ()
  let ifthen_args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
  ifthen_args.push bool_t;
  ifthen_args.push a_var;
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (
    String::from_view (mod_reg, "ifthen"),
    IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple ifthen_args, unit_t))
  ));

  // ifelse: forall ['a] (bool, 'a, 'a) -> 'a
  let ifelse_args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
  ifelse_args.push bool_t;
  ifelse_args.push a_var;
  ifelse_args.push a_var;
  ctx <- ctx.add_bind_unchecked (Binding::new_term_decl (
    String::from_view (mod_reg, "ifelse"),
    IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple ifelse_args, a_var))
  ));

  // Built-in region types: Static, Global :: Region; RegionHandle :: Region -> *; RegionPtr, RegionMutPtr :: Region -> * -> *
  let rk: IrKind 'm = IrKind::new_region ();
  let rhandle_k: IrKind 'm = IrKind::new_arrow (mod_reg, rk, k);
  let rptr_k: IrKind 'm = IrKind::new_arrow (mod_reg, rk, IrKind::new_arrow (mod_reg, k, k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "Static"), rk));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "Global"), rk));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "RegionHandle"), rhandle_k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "RegionPtr"), rptr_k));
  ctx <- ctx.add_bind_unchecked (Binding::new_const (String::from_view (mod_reg, "RegionMutPtr"), rptr_k));

  ctx
}

fn check_function_in_ctx(
  ctx: &Context 'm 'r,
  options: &TypecheckOptions,
  fn_val: &IrFunction 'm
) -> Result (IrFunction 'm, Context 'm 'r) (String 'r) {
  let ri: (Optional stl::string, IrFunction 'm, Context 'm 'r) = infer_function (ctx, fn_val);
  if ri.0.has_value () {
    let e: StringBuilder 'r = StringBuilder::mk ctx.reg;
    let ps: stl::string = fn_val.pos.to_string ();
    e.append (ps.view ());
    e.append ":\n";
    let msg: stl::string = ri.0.get_value ();
    e.append (msg.view ());
    return Result::err [(IrFunction 'm, Context 'm 'r), String 'r] (e.freeze ());
  }
  if options.skip_term_typechecker {
    let pair: (IrFunction 'm, Context 'm 'r) = (ri.1, ri.2);
    return Result::ok [(IrFunction 'm, Context 'm 'r), String 'r] pair;
  }
  let rt: (Optional stl::string, Context 'm 'r) = typecheck_function (ctx, &(ri.1));
  if rt.0.has_value () {
    let rtm: stl::string = rt.0.get_value ();
    return Result::err [(IrFunction 'm, Context 'm 'r), String 'r] (String::from_view (ctx.reg, rtm.view ()));
  }
  let pair: (IrFunction 'm, Context 'm 'r) = (ri.1, rt.1);
  Result::ok [(IrFunction 'm, Context 'm 'r), String 'r] pair
}

fn check_trait_impl_in_ctx(
  ctx: &Context 'm 'r,
  options: &TypecheckOptions,
  local_types: &Set 'r (String 'm),
  ti: &IrTraitImpl 'm
) -> Result (IrTraitImpl 'm) (String 'r) {
  let bv: StringView = ti.type_name.base_name ();
  if bv == "" {
    let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
    let ps: stl::string = ti.pos.to_string ();
    err.append (ps.view ());
    err.append ": invalid type in impl: ";
    ir_type_write ['m, 'r] (&err, &(ti.type_name));
    return Result::err [IrTraitImpl 'm, String 'r] (err.freeze ());
  }
  let base_type: String 'm = String::from_view (ctx.mod_reg, bv);
  if !(local_types.contains (&base_type)) && bv != "Ptr" && bv != "StringView" {
    let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
    let ps: stl::string = ti.pos.to_string ();
    err.append (ps.view ());
    err.append ": coherence violation: cannot implement trait for foreign type \"";
    err.append bv;
    err.append "\"";
    return Result::err [IrTraitImpl 'm, String 'r] (err.freeze ());
  }

  let method_ctx: Context 'm 'r = *ctx;
  let ntp: i64 = ti.type_params.size ();
  let tpi: i64 = 0;
  for tpi < ntp {
    let tp: TypeParam 'm (IrType 'm) = ti.type_params.get tpi;
    method_ctx <- method_ctx.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
    tpi <- tpi + 1;
  }

  let is_inherent: bool = match ti.case_val {
    inherent_impl _ => true,
    trait_impl _ => false
  };

  if is_inherent {
    let new_methods: Vec 'm (IrFunction 'm) = Vec::mk ['m, IrFunction 'm] ctx.mod_reg;
    let mn: i64 = ti.methods.size ();
    let mi: i64 = 0;
    for mi < mn {
      let m: IrFunction 'm = ti.methods.get mi;
      let r: (IrFunction 'm, Context 'm 'r) = check_function_in_ctx (&method_ctx, options, &m)?;
      new_methods.push r.0;
      mi <- mi + 1;
    }
    let out_ti: IrTraitImpl 'm = *ti;
    out_ti.methods <- new_methods;
    return Result::ok [IrTraitImpl 'm, String 'r] out_ti;
  }

  let trait_name: StringView = ti.trait_type.base_name ();
  let trait_name_r: String 'm = String::from_view (ctx.mod_reg, trait_name);
  let opt_tr: Optional (TraitBindData 'm) = ctx.lookup_trait (&trait_name_r);
  if !(opt_tr.has_value ()) {
    let err: StringBuilder 'r = StringBuilder::mk ctx.reg;
    err.append "trait \"";
    err.append trait_name;
    err.append "\" not found";
    return Result::err [IrTraitImpl 'm, String 'r] (err.freeze ());
  }
  let tr: TraitBindData 'm = opt_tr.get_value ();

  let impl_by_name: Map 'r (String 'm) i64 = Map::mk ['r, String 'm, i64] ctx.reg;
  let mn: i64 = ti.methods.size ();
  let mi: i64 = 0;
  for mi < mn {
    let m: IrFunction 'm = ti.methods.get mi;
    impl_by_name.insert (m.id, mi);
    mi <- mi + 1;
  }

  let new_methods: Vec 'm (IrFunction 'm) = ti.methods;
  let trait_args: Vec 'm (IrType 'm) = ti.trait_type.app_args ctx.mod_reg;

  let tmn: i64 = tr.methods.size ();
  let tmi: i64 = 0;
  for tmi < tmn {
    let tm: IrSignature 'm = tr.methods.get tmi;
    let opt_idx: Optional i64 = impl_by_name.get (&(tm.id));
    if !(opt_idx.has_value ()) {
      let e: StringBuilder 'r = StringBuilder::mk ctx.reg;
      e.append "method \"";
      e.append (tm.id.view ());
      e.append "\" of trait ";
      ir_type_write ['m, 'r] (&e, &(ti.trait_type));
      e.append " is not implemented for ";
      ir_type_write ['m, 'r] (&e, &(ti.type_name));
      return Result::err [IrTraitImpl 'm, String 'r] (e.freeze ());
    }
    let idx: i64 = opt_idx.get_value ();
    let impl_m: IrFunction 'm = new_methods.get idx;

    let exp_args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] ctx.mod_reg;
    let ean: i64 = tm.args.size ();
    let eai: i64 = 0;
    for eai < ean {
      let a: FunctionArg 'm = tm.args.get eai;
      let st: IrType 'm = IrType::substitute_var (&(a.typ), ctx.mod_reg, "Self", &(ti.type_name));
      let k: i64 = 0;
      for k < tr.type_params.size () && k < trait_args.size () {
        let tp: TypeParam 'm (IrType 'm) = tr.type_params.get k;
        let ta: IrType 'm = trait_args.get k;
        st <- IrType::substitute_var (&st, ctx.mod_reg, tp.var.view (), &ta);
        k <- k + 1;
      }
      exp_args.push st;
      eai <- eai + 1;
    }
    let exp_ret: IrType 'm = IrType::substitute_var (&(tm.ret_type), ctx.mod_reg, "Self", &(ti.type_name));
    let rk: i64 = 0;
    for rk < tr.type_params.size () && rk < trait_args.size () {
      let tp: TypeParam 'm (IrType 'm) = tr.type_params.get rk;
      let ta: IrType 'm = trait_args.get rk;
      exp_ret <- IrType::substitute_var (&exp_ret, ctx.mod_reg, tp.var.view (), &ta);
      rk <- rk + 1;
    }
    let exp_arg_t: IrType 'm = if ean == 1 { exp_args.get 0 } else { IrType::new_tuple exp_args };
    let exp_type: IrType 'm = IrType::new_fun (ctx.mod_reg, exp_arg_t, exp_ret);

    let act_args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] ctx.mod_reg;
    let aan: i64 = impl_m.args.size ();
    let aai: i64 = 0;
    for aai < aan {
      let a: FunctionArg 'm = impl_m.args.get aai;
      act_args.push a.typ;
      aai <- aai + 1;
    }
    let act_arg_t: IrType 'm = if aan == 1 { act_args.get 0 } else { IrType::new_tuple act_args };
    let act_type: IrType 'm = IrType::new_fun (ctx.mod_reg, act_arg_t, impl_m.ret_type);

    let sub1: Optional stl::string = subtype (&method_ctx, &exp_type, &act_type);
    let sub2: Optional stl::string = subtype (&method_ctx, &act_type, &exp_type);
    if sub1.has_value () || sub2.has_value () {
      let e: StringBuilder 'r = StringBuilder::mk ctx.reg;
      e.append "method \"";
      e.append (impl_m.id.view ());
      e.append "\" has type ";
      ir_type_write ['m, 'r] (&e, &act_type);
      e.append " that does not match trait signature ";
      ir_type_write ['m, 'r] (&e, &exp_type);
      return Result::err [IrTraitImpl 'm, String 'r] (e.freeze ());
    }
    let r: (IrFunction 'm, Context 'm 'r) = check_function_in_ctx (&method_ctx, options, &impl_m)?;
    new_methods.set (idx, r.0);
    tmi <- tmi + 1;
  }

  let out_ti: IrTraitImpl 'm = *ti;
  out_ti.methods <- new_methods;
  Result::ok [IrTraitImpl 'm, String 'r] out_ti
}
}

pub fn typecheck_module ['m: Region](
  mod_reg: RegionHandle 'm,
  options: TypecheckOptions,
  mod: &IrModule 'm
) -> (Optional stl::string, IrTypedModule 'm) {
  let empty_typed: IrTypedModule 'm = struct {
    module_id = mod.module_id,
    mod_imports = mod.mod_imports,
    mod_impls = mod.mod_impls,
    mod_flags = mod.mod_flags,
    import_decls = mod.import_decls,
    ffi_decls = Vec::mk ['m, IrDecl 'm] mod_reg,
    decls = Vec::mk ['m, IrDecl 'm] mod_reg,
    trait_impls = Vec::mk ['m, IrTraitImpl 'm] mod_reg,
    functions = Vec::mk ['m, IrFunction 'm] mod_reg
  };

  region tc : Global {
  let base_ctx: Context 'm tc = if options.skip_default_context {
    Context::empty ['m, tc] (mod_reg, tc)
  } else {
    new_default_context ['m, tc] (mod_reg, tc)
  };

  // Step 1: Index cached imports by ModuleID.
  let decls_by_mod: Map tc stl::string (Vec tc (IrDecl 'm)) = Map::mk [tc, stl::string, Vec tc (IrDecl 'm)] tc;
  let nin: i64 = mod.import_decls.size ();
  let ini: i64 = 0;
  for ini < nin {
    let d: IrDecl 'm = mod.import_decls.get ini;
    let fn_key: stl::string = d.pos.filename;
    let opt_v: Optional (Vec tc (IrDecl 'm)) = decls_by_mod.get (&fn_key);
    let v: Vec tc (IrDecl 'm) = if opt_v.has_value () { opt_v.get_value () } else { Vec::mk [tc, IrDecl 'm] tc };
    v.push d;
    decls_by_mod.insert (fn_key, v);
    ini <- ini + 1;
  }

  let deps_by_mod: Map tc stl::string (Vec 'm ModuleID) = Map::mk [tc, stl::string, Vec 'm ModuleID] tc;
  let nimp: i64 = mod.mod_imports.size ();
  let impi: i64 = 0;
  for impi < nimp {
    let im: IrResolvedImport 'm = mod.mod_imports.get impi;
    deps_by_mod.insert (im.module_id.name, im.deps);
    impi <- impi + 1;
  }

  // Step 2: Collect & topologically sort module-local declarations.
  let merged_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let local_types: Set tc (String 'm) = Set::mk [tc, String 'm] tc;
  let symbols: Map tc stl::string (SymbolStatus 'm) = Map::mk [tc, stl::string, SymbolStatus 'm] tc;

  let nfiles: i64 = mod.files.size ();
  let fi: i64 = 0;
  let err: Optional stl::string = Optional::none [stl::string] ();
  for fi < nfiles && !(err.has_value ()) {
    let f: IrFile 'm = mod.files.get fi;
    let is_ffi: bool = match f.case_val {
      file_ffi _ => true,
      _ => false
    };
    let dn: i64 = f.decls.size ();
    let di: i64 = 0;
    for di < dn && !(err.has_value ()) {
      let d: IrDecl 'm = f.decls.get di;
      merged_decls.push d;
      match d.data {
        name_decl nd => { local_types.insert nd.id; () },
        alias_decl ad => { local_types.insert ad.id; () },
        term_decl td => {
          if !is_ffi {
            let td_id_s: stl::string = stl::string::from_view (td.id.view ());
            let opt_s: Optional (SymbolStatus 'm) = symbols.get (&td_id_s);
            let already_decl: bool = if opt_s.has_value () {
              let sv: SymbolStatus 'm = opt_s.get_value ();
              sv.declared
            } else {
              false
            };
            if already_decl {
              let e: stl::string = d.pos.to_string ();
              e.append ": symbol \"";
              e.append (td.id.view ());
              e.append "\" already declared";
              err <- Optional::make_optional [stl::string] e;
            } else {
              let st: SymbolStatus 'm = struct { sym_decl = d, declared = true, defined = false };
              symbols.insert (td_id_s, st);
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
  if err.has_value () {
    return (err, empty_typed);
  }

  let sort_res: (Optional stl::string, Vec 'm (IrDecl 'm)) = comp_topo_sort_decls (mod_reg, &merged_decls);
  if sort_res.0.has_value () {
    return (sort_res.0, empty_typed);
  }
  let sorted_decls: Vec 'm (IrDecl 'm) = sort_res.1;

  // Step 3: Build per-file checking contexts.
  let file_ctxs: Vec tc (Context 'm tc) = Vec::mk [tc, Context 'm tc] tc;
  let ci: i64 = 0;
  for ci < nfiles && !(err.has_value ()) {
    let f: IrFile 'm = mod.files.get ci;
    let is_ffi: bool = match f.case_val {
      file_ffi _ => true,
      _ => false
    };
    if is_ffi {
      file_ctxs.push (Context::empty ['m, tc] (mod_reg, tc));
      ()
    } else {
      let ctx: Context 'm tc = base_ctx;
      // Reachable imports DFS
      let order: Vec tc stl::string = Vec::mk [tc, stl::string] tc;
      let visited: Map tc stl::string bool = Map::mk [tc, stl::string, bool] tc;
      let stack: Vec tc stl::string = Vec::mk [tc, stl::string] tc;
      let fin: i64 = f.file_imports.size ();
      let fii: i64 = 0;
      for fii < fin {
        let imp: IrImport = f.file_imports.get fii;
        if !(visited.contains (&(imp.module_id.name))) {
          visited.insert (imp.module_id.name, true);
          stack.push imp.module_id.name;
          ()
        }
        fii <- fii + 1;
      }
      for stack.size () > 0 {
        let cur: stl::string = stack.get (stack.size () - 1);
        stack.pop_back ();
        order.push cur;
        let opt_deps: Optional (Vec 'm ModuleID) = deps_by_mod.get (&cur);
        if opt_deps.has_value () {
          let deps: Vec 'm ModuleID = opt_deps.get_value ();
          let dn: i64 = deps.size ();
          let di: i64 = 0;
          for di < dn {
            let dep: ModuleID = deps.get di;
            if !(visited.contains (&(dep.name))) {
              visited.insert (dep.name, true);
              stack.push dep.name;
              ()
            }
            di <- di + 1;
          }
        }
      }

      let file_import_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
      let on: i64 = order.size ();
      let oi: i64 = 0;
      for oi < on {
        let mname: stl::string = order.get oi;
        let opt_md: Optional (Vec tc (IrDecl 'm)) = decls_by_mod.get (&mname);
        if opt_md.has_value () {
          let md: Vec tc (IrDecl 'm) = opt_md.get_value ();
          let mdn: i64 = md.size ();
          let mdi: i64 = 0;
          for mdi < mdn {
            file_import_decls.push (md.get mdi);
            mdi <- mdi + 1;
          }
        }
        oi <- oi + 1;
      }

      let fin_res: (Optional stl::string, Vec 'm (IrDecl 'm)) = finalize_decls (mod_reg, &file_import_decls);
      if fin_res.0.has_value () {
        err <- fin_res.0;
      } else {
        let fid: Vec 'm (IrDecl 'm) = fin_res.1;
        let fidn: i64 = fid.size ();
        let fidi: i64 = 0;
        for fidi < fidn && !(err.has_value ()) {
          let d: IrDecl 'm = fid.get fidi;
          let ar: (Optional stl::string, Context 'm tc) = ctx.add_symbol (&d);
          if ar.0.has_value () { err <- ar.0; () } else { ctx <- ar.1; () }
          fidi <- fidi + 1;
        }
        if !(err.has_value ()) {
          ctx <- ctx.enter_scope ();
          let sdn: i64 = sorted_decls.size ();
          let sdi: i64 = 0;
          for sdi < sdn && !(err.has_value ()) {
            let d: IrDecl 'm = sorted_decls.get sdi;
            let ar: (Optional stl::string, Context 'm tc) = ctx.add_symbol (&d);
            if ar.0.has_value () { err <- ar.0; () } else { ctx <- ar.1; () }
            sdi <- sdi + 1;
          }
        }
        if !(err.has_value ()) {
          let ofi: i64 = 0;
          for ofi < nfiles && !(err.has_value ()) {
            let ofile: IrFile 'm = mod.files.get ofi;
            let of_ffi: bool = match ofile.case_val {
              file_ffi _ => true,
              _ => false
            };
            if !of_ffi {
              let tin: i64 = ofile.trait_impls.size ();
              let tii: i64 = 0;
              for tii < tin && !(err.has_value ()) {
                let ti: IrTraitImpl 'm = ofile.trait_impls.get tii;
                let td: IrDecl 'm = ti.to_decl mod_reg;
                let ar: (Optional stl::string, Context 'm tc) = ctx.add_symbol (&td);
                if ar.0.has_value () { err <- ar.0; () } else { ctx <- ar.1; () }
                tii <- tii + 1;
              }
            }
            ofi <- ofi + 1;
          }
        }
        if !(err.has_value ()) {
          let fdn: i64 = f.decls.size ();
          let fdi: i64 = 0;
          for fdi < fdn && !(err.has_value ()) {
            let d: IrDecl 'm = f.decls.get fdi;
            let wf: Optional stl::string = is_wellformed_decl (&ctx, &d);
            if wf.has_value () {
              let e: stl::string = d.pos.to_string ();
              e.append ": ";
              let wfs: stl::string = wf.get_value ();
              e.append (wfs.view ());
              err <- Optional::make_optional [stl::string] e;
            }
            fdi <- fdi + 1;
          }
        }
        file_ctxs.push ctx;
        ()
      }
    }
    ci <- ci + 1;
  }
  if err.has_value () {
    return (err, empty_typed);
  }

  // Step 4: Infer & verify bodies per file.
  let out_ffi_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let out_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let out_trait_impls: Vec 'm (IrTraitImpl 'm) = Vec::mk ['m, IrTraitImpl 'm] mod_reg;
  let out_functions: Vec 'm (IrFunction 'm) = Vec::mk ['m, IrFunction 'm] mod_reg;

  let bi: i64 = 0;
  for bi < nfiles && !(err.has_value ()) {
    let f: IrFile 'm = mod.files.get bi;
    let is_ffi: bool = match f.case_val {
      file_ffi _ => true,
      _ => false
    };
    if is_ffi {
      let dn: i64 = f.decls.size ();
      let di: i64 = 0;
      for di < dn {
        out_ffi_decls.push (f.decls.get di);
        di <- di + 1;
      }
    } else {
      let dn: i64 = f.decls.size ();
      let di: i64 = 0;
      for di < dn {
        out_decls.push (f.decls.get di);
        di <- di + 1;
      }

      let ctx: Context 'm tc = file_ctxs.get bi;
      let fnn: i64 = f.functions.size ();
      let fni: i64 = 0;
      for fni < fnn && !(err.has_value ()) {
        let fn_val: IrFunction 'm = f.functions.get fni;
        let d: IrDecl 'm = fn_val.to_decl mod_reg;
        let id: stl::string = d.id ();
        let opt_s: Optional (SymbolStatus 'm) = symbols.get (&id);
        let was_declared: bool = if opt_s.has_value () {
          let sv: SymbolStatus 'm = opt_s.get_value ();
          sv.declared
        } else {
          false
        };
        let was_defined: bool = if opt_s.has_value () {
          let sv: SymbolStatus 'm = opt_s.get_value ();
          sv.defined
        } else {
          false
        };
        if was_defined {
          let e: stl::string = d.pos.to_string ();
          e.append ": symbol \"";
          e.append (id.view ());
          e.append "\" already defined";
          err <- Optional::make_optional [stl::string] e;
        } else {
          let st: SymbolStatus 'm = struct { sym_decl = d, declared = was_declared, defined = true };
          symbols.insert (id, st);
          let r: Result (IrFunction 'm, Context 'm tc) (String tc) = check_function_in_ctx (&ctx, &options, &fn_val);
          match r {
            ok pair => {
              ctx <- pair.1;
              out_functions.push pair.0;
              ()
            },
            err msg => {
              err <- Optional::make_optional [stl::string] (stl::string::from_view (msg.view ()));
            }
          }
        }
        fni <- fni + 1;
      }

      let tin: i64 = f.trait_impls.size ();
      let tii: i64 = 0;
      for tii < tin && !(err.has_value ()) {
        let ti: IrTraitImpl 'm = f.trait_impls.get tii;
        let r: Result (IrTraitImpl 'm) (String tc) = check_trait_impl_in_ctx (&ctx, &options, &local_types, &ti);
        match r {
          ok checked_ti => {
            out_trait_impls.push checked_ti;
            ()
          },
          err msg => {
            err <- Optional::make_optional [stl::string] (stl::string::from_view (msg.view ()));
          }
        }
        tii <- tii + 1;
      }
    }
    bi <- bi + 1;
  }
  if err.has_value () {
    return (err, empty_typed);
  }

  // Step 5: Check undefined terms across the module.
  if !(options.skip_undefined_term_checks) {
    let skeys: Vec tc stl::string = symbols.keys ();
    let skn: i64 = skeys.size ();
    let ski: i64 = 0;
    for ski < skn && !(err.has_value ()) {
      let k: stl::string = skeys.get ski;
      let opt_st: Optional (SymbolStatus 'm) = symbols.get (&k);
      let st: SymbolStatus 'm = opt_st.get_value ();
      if st.declared && !(st.defined) {
        let e: stl::string = st.sym_decl.pos.to_string ();
        e.append ": symbol \"";
        e.append (k.view ());
        e.append "\" is declared but not defined";
        err <- Optional::make_optional [stl::string] e;
      }
      ski <- ski + 1;
    }
  }
  if err.has_value () {
    return (err, empty_typed);
  }

  // Step 6: Clean & sort declarations into IrTypedModule 'm.
  let cleaned_ffi: Vec 'm (IrDecl 'm) = clean_decls (mod_reg, &out_ffi_decls);
  let fin_decls: (Optional stl::string, Vec 'm (IrDecl 'm)) = finalize_decls (mod_reg, &out_decls);
  if fin_decls.0.has_value () {
    return (fin_decls.0, empty_typed);
  }
  let cleaned_impls: Vec 'm (IrTraitImpl 'm) = clean_trait_impls (mod_reg, &out_trait_impls);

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
  (Optional::none [stl::string] (), typed)
  }
}
