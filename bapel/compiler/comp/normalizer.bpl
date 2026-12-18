implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.compiler.parser
  bapel.core
  bapel.region
}

type IrUnresolvedModule ['m: Region] = struct {
  module_id: ModuleID 'm,
  mod_imports: Vec 'm (IrResolvedImport 'm),
  mod_impls: Vec 'm (IrImpl 'm),
  mod_flags: Vec 'm (String 'm),
  import_decls: Vec 'm (IrDecl 'm),
  files: Vec 'm (IrFile 'm)
}

fn resolve_module_import_rec ['s: Region, 'm: Region, 'r: Region](
  q: &CompQuerier 's,
  mod_reg: RegionHandle 'm,
  module_id: &ModuleID 'm,
  mod: &IrUnresolvedModule 'm,
  visiting: &Map 'r (String 'r) bool,
  completed: &Map 'r (String 'r) bool,
  tmp: RegionHandle 'r
) -> Result () (String 'm) {
  let norm = module_id.to_filename tmp;
  if visiting.contains (&norm) {
    let sb = StringBuilder::mk mod_reg;
    sb.append "import cycle with module \"";
    sb.append module_id.name;
    sb.append "\"";
    return Result::err (sb.freeze ());
  }
  if completed.contains (&norm) {
    return Result::ok ();
  }

  visiting.insert (norm, true);
  let mq = match q.query_module_exports module_id {
    ok v => v,
    err e => { return Result::err (String::from_view (mod_reg, e)); }
  };
  let imp_fn = q.finder.base_source_filename (mod_reg, module_id);
  let deps = Vec::mk ['m, ModuleID 'm] mod_reg;
  let dn = mq.file_imports.size ();
  let di0 = 0;
  for di0 < dn {
    let dep_s = mq.file_imports.get di0;
    deps.push (clone_module_id (&dep_s, mod_reg));
    di0 <- di0 + 1;
  }
  let ri: IrResolvedImport 'm = struct {
    module_id = *module_id,
    resolved_filename = imp_fn,
    deps = deps
  };
  mod.mod_imports.push ri;

  let di = 0;
  for di < dn {
    let dep = deps.get di;
    (resolve_module_import_rec ['s, 'm, 'r] (q, mod_reg, &dep, mod, visiting, completed, tmp))?;
    di <- di + 1;
  }

  let imp_mod_name = String::from_view (mod_reg, module_id.name);
  let dcn = mq.decls.size ();
  let dci = 0;
  for dci < dcn {
    let d_s = mq.decls.get dci;
    let d = clone_decl (&d_s, mod_reg);
    d.module_id <- imp_mod_name;
    mod.import_decls.push d;
    dci <- dci + 1;
  }

  visiting.remove (&norm);
  completed.insert (norm, true);
  Result::ok ()
}

fn comp_resolve_module ['s: Region, 'm: Region](
  q: &CompQuerier 's,
  mod_reg: RegionHandle 'm,
  mod_in: &IrUnresolvedModule 'm
) -> Result (IrUnresolvedModule 'm) (String 'm) {
  let mod = *mod_in;
  let reg = mod_reg;

  region tmp : Global {
    let visiting = Map::mk [tmp, String tmp, bool] tmp;
    let completed = Map::mk [tmp, String tmp, bool] tmp;
    if !(mod.module_id.name.empty ()) {
      let self_norm = mod.module_id.to_filename tmp;
      visiting.insert (self_norm, true);
      ()
    }

    // 1. Resolve all impls declared in the base file.
    let old_impls = mod.mod_impls;
    let new_impls = Vec::mk ['m, IrImpl 'm] reg;
    let base_fn = if mod.files.size () == 0 {
      let ef: Filename 'm = struct { value = "", pos = Pos::empty () };
      ef
    } else {
      let f0 = mod.files.get 0;
      f0.filename
    };

    let seen_impls = Set::mk [tmp, String tmp] tmp;
    let imn = old_impls.size ();
    let imi = 0;
    for imi < imn {
      let im = old_impls.get imi;
      let impl_fn = q.finder.impl_source_filename (reg, &base_fn, &(im.relative_filename));
      let impl_key = String::from_view (tmp, impl_fn.value);
      if seen_impls.contains (&impl_key) {
        let sb = StringBuilder::mk reg;
        sb.append "duplicate implementation file \"";
        sb.append impl_fn.value;
        sb.append "\" in impls section";
        return Result::err (sb.freeze ());
      }
      seen_impls.insert impl_key;
      new_impls.push (struct { relative_filename = impl_fn });

      let path_v = impl_fn.value;
      if path_v.ends_with ".bpl" {
        let impl_desugared = (comp_parse_and_desugar_file (reg, path_v, false))?;
        if impl_desugared.module_id.name != mod.module_id.name {
          let sb = StringBuilder::mk reg;
          sb.append "implementation file \"";
          sb.append path_v;
          sb.append "\" declares module \"";
          sb.append impl_desugared.module_id.name;
          sb.append "\", expected \"";
          sb.append mod.module_id.name;
          sb.append "\"";
          return Result::err (sb.freeze ());
        }
        if impl_desugared.mod_impls.size () > 0 {
          let sb = StringBuilder::mk reg;
          sb.append "implementation file \"";
          sb.append path_v;
          sb.append "\" cannot declare an impls section (only the base file may)";
          return Result::err (sb.freeze ());
        }
        if impl_desugared.mod_flags.size () > 0 {
          let sb = StringBuilder::mk reg;
          sb.append "implementation file \"";
          sb.append path_v;
          sb.append "\" cannot declare a flags section (only the base file may)";
          return Result::err (sb.freeze ());
        }
        let f = impl_desugared.file;
        f.filename <- impl_fn;
        mod.files.push f;
        ()
      }
      imi <- imi + 1;
    }
    mod.mod_impls <- new_impls;

    // 2. Prepare per-file decls and resolve all imported modules.
    let fn_n = mod.files.size ();
    let fi = 0;
    for fi < fn_n {
      let f = mod.files.get fi;
      let prep = prepare_file_decls (reg, &f);
      match prep.0 {
        some err => { return Result::err err; },
        none _ => ()
      }
      let prep_file = prep.1;
      let ldn = prep_file.decls.size ();
      let ldi = 0;
      for ldi < ldn {
        let ld = prep_file.decls.get ldi;
        ld.module_id <- mod.module_id.name;
        prep_file.decls.set (ldi, ld);
        ldi <- ldi + 1;
      }
      mod.files.set (fi, prep_file);

      let iin = prep_file.file_imports.size ();
      let ii = 0;
      for ii < iin {
        let imp = prep_file.file_imports.get ii;
        (resolve_module_import_rec ['s, 'm, tmp] (q, reg, &(imp.module_id), &mod, &visiting, &completed, tmp))?;
        ii <- ii + 1;
      }
      fi <- fi + 1;
    }

    mod.mod_imports <- sort_resolved_imports (reg, &(mod.mod_imports));
    let fin = comp_finalize_decls (reg, &(mod.import_decls));
    match fin.0 {
      some err => { return Result::err err; },
      none _ => ()
    }
    mod.import_decls <- fin.1;
    Result::ok mod
  }
}

pub fn comp_normalize_module_in ['s: Region, 'm: Region, 'f: Region](
  mod_reg: RegionHandle 'm,
  q: &CompQuerier 's,
  base_filename: String 'f
) -> Result (IrModule 'm) (String 'm) {
  let base = (comp_parse_and_desugar_file (mod_reg, base_filename, true))?;
  let files = Vec::mk ['m, IrFile 'm] mod_reg;
  files.push base.file;
  let mod: IrUnresolvedModule 'm = struct {
    module_id = base.module_id,
    mod_imports = Vec::mk ['m, IrResolvedImport 'm] mod_reg,
    mod_impls = base.mod_impls,
    mod_flags = base.mod_flags,
    import_decls = Vec::mk ['m, IrDecl 'm] mod_reg,
    files = files
  };
  let resolved = (comp_resolve_module (q, mod_reg, &mod))?;
  let named = comp_resolve_names (mod_reg, &resolved);
  let rew = rewrite_self_recursive_module (mod_reg, &named);
  match rew.0 {
    some err => { return Result::err err; },
    none _ => ()
  }
  Result::ok rew.1
}

pub fn comp_normalize_module ['s: Region, 'f: Region](
  q: &CompQuerier 's,
  base_filename: String 'f
) -> Result (IrModule 's) (String 's) {
  comp_normalize_module_in (q.reg, q, base_filename)
}
