implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
  bapel.compiler.parser
}

pub type CompQuerier ['s: Region] = struct {
  reg: RegionHandle 's,
  finder: CompModuleFinder,
  cache: Map 's (String 's) (CompSourceFileQuery 's)
}

impl ['s: Region] CompQuerier 's {
  fn mk(reg: RegionHandle 's, finder: CompModuleFinder) -> CompQuerier 's {
    let q: CompQuerier 's = struct {
      reg = reg,
      finder = finder,
      cache = Map::mk ['s, String 's, CompSourceFileQuery 's] reg
    };
    q
  }

  fn register_module(self: &Self, name: StringView, query: CompSourceFileQuery 's) -> () {
    let k = String::from_view (self.reg, name);
    self.cache.insert (k, query);
    ()
  }

  fn query_module(self: &Self, module_id: &ModuleID) -> Result (CompSourceFileQuery 's) (String 's) {
    let key = String::from_view (self.reg, module_id.name.view ());
    let opt = self.cache.get (&key);
    if opt.has_value () {
      return Result::ok (opt.get_value ());
    }

    let base_fn = self.finder.base_source_filename module_id;
    if base_fn.value.empty () {
      let sb = StringBuilder::mk self.reg;
      sb.append "could not find module ";
      sb.append (module_id.name.view ());
      return Result::err (sb.freeze ());
    }

    let base_q = (comp_query_source_file (self.reg, base_fn.value.view ()))?;
    let all_decls = Vec::mk ['s, IrDecl 's] self.reg;
    let bn = base_q.decls.size ();
    let bi = 0;
    for bi < bn {
      let d = base_q.decls.get bi;
      d.pos.filename <- module_id.name;
      all_decls.push d;
      bi <- bi + 1;
    }

    let in_n = base_q.file_impls.size ();
    let ii = 0;
    for ii < in_n {
      let rel = base_q.file_impls.get ii;
      let impl_fn = self.finder.impl_source_filename (&base_fn, &rel);
      match comp_query_source_file (self.reg, impl_fn.value.view ()) {
        ok iq => {
          let idn = iq.decls.size ();
          let idi = 0;
          for idi < idn {
            let d = iq.decls.get idi;
            d.pos.filename <- module_id.name;
            all_decls.push d;
            idi <- idi + 1;
          }
        },
        err _ => ()
      }
      ii <- ii + 1;
    }

    let out: CompSourceFileQuery 's = struct {
      file_imports = base_q.file_imports,
      file_impls = base_q.file_impls,
      file_flags = base_q.file_flags,
      decls = all_decls
    };
    self.cache.insert (key, out);
    Result::ok out
  }

  fn query_module_exports(self: &Self, module_id: &ModuleID) -> Result (CompSourceFileQuery 's) (String 's) {
    let q = (self.query_module module_id)?;
    let exp_decls = filter_exported_decls (self.reg, &(q.decls));
    let out: CompSourceFileQuery 's = struct {
      file_imports = q.file_imports,
      file_impls = q.file_impls,
      file_flags = q.file_flags,
      decls = exp_decls
    };
    Result::ok out
  }
}

fn resolve_module_import_rec ['s: Region, 'r: Region](
  q: &CompQuerier 's,
  module_id: &ModuleID,
  mod: &IrModule 's,
  visiting: &Map 'r (String 'r) bool,
  completed: &Map 'r (String 'r) bool,
  tmp: RegionHandle 'r
) -> Result () (String 's) {
  let norm_stl = module_id.to_filename ();
  let norm = String::from_view (tmp, norm_stl.view ());
  if visiting.contains (&norm) {
    let sb = StringBuilder::mk q.reg;
    sb.append "import cycle with module \"";
    sb.append (module_id.name.view ());
    sb.append "\"";
    return Result::err (sb.freeze ());
  }
  if completed.contains (&norm) {
    return Result::ok ();
  }

  visiting.insert (norm, true);
  let mq = (q.query_module_exports module_id)?;
  let imp_fn = q.finder.base_source_filename module_id;
  let ri: IrResolvedImport 's = struct {
    module_id = *module_id,
    resolved_filename = imp_fn,
    deps = mq.file_imports
  };
  mod.mod_imports.push ri;

  let dn = mq.file_imports.size ();
  let di = 0;
  for di < dn {
    let dep = mq.file_imports.get di;
    (resolve_module_import_rec ['s, 'r] (q, &dep, mod, visiting, completed, tmp))?;
    di <- di + 1;
  }

  let dcn = mq.decls.size ();
  let dci = 0;
  for dci < dcn {
    mod.import_decls.push (mq.decls.get dci);
    dci <- dci + 1;
  }

  visiting.remove (&norm);
  completed.insert (norm, true);
  Result::ok ()
}

pub fn comp_resolve_module ['s: Region](
  q: &CompQuerier 's,
  mod_in: &IrModule 's
) -> Result (IrModule 's) (String 's) {
  let mod = *mod_in;
  let reg = q.reg;

  region tmp : Global {
    let visiting = Map::mk [tmp, String tmp, bool] tmp;
    let completed = Map::mk [tmp, String tmp, bool] tmp;
    if !(mod.module_id.name.empty ()) {
      let self_norm = mod.module_id.to_filename ();
      visiting.insert (String::from_view (tmp, self_norm.view ()), true);
      ()
    }

    // 1. Resolve all impls declared in the base file.
    let old_impls = mod.mod_impls;
    let new_impls = Vec::mk ['s, IrImpl] reg;
    let base_fn = if mod.files.size () == 0 {
      let ef: Filename = struct { value = stl::string::from_view "", pos = Pos::empty () };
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
      let impl_fn = q.finder.impl_source_filename (&base_fn, &(im.relative_filename));
      let impl_key = String::from_view (tmp, impl_fn.value.view ());
      if seen_impls.contains (&impl_key) {
        let sb = StringBuilder::mk reg;
        sb.append "duplicate implementation file \"";
        sb.append (impl_fn.value.view ());
        sb.append "\" in impls section";
        return Result::err (sb.freeze ());
      }
      seen_impls.insert impl_key;
      new_impls.push (struct { relative_filename = impl_fn });

      let path_v = impl_fn.value.view ();
      if path_v.ends_with ".bpl" {
        let impl_desugared = (comp_parse_and_desugar_file (reg, path_v, false))?;
        if impl_desugared.module_id.name != mod.module_id.name {
          let sb = StringBuilder::mk reg;
          sb.append "implementation file \"";
          sb.append path_v;
          sb.append "\" declares module \"";
          sb.append (impl_desugared.module_id.name.view ());
          sb.append "\", expected \"";
          sb.append (mod.module_id.name.view ());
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
      } else {
        let sfq = (comp_query_source_file (reg, path_v))?;
        let f: IrFile 's = struct {
          case_val = variant { IrFileCase file_ffi = () },
          filename = impl_fn,
          file_imports = Vec::mk ['s, IrImport] reg,
          decls = sfq.decls,
          trait_impls = Vec::mk ['s, IrTraitImpl 's] reg,
          functions = Vec::mk ['s, IrFunction 's] reg
        };
        mod.files.push f;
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
      if prep.0.has_value () {
        let pe = prep.0.get_value ();
        return Result::err (String::from_view (reg, pe.view ()));
      }
      let prep_file = prep.1;
      mod.files.set (fi, prep_file);

      let iin = prep_file.file_imports.size ();
      let ii = 0;
      for ii < iin {
        let imp = prep_file.file_imports.get ii;
        (resolve_module_import_rec ['s, tmp] (q, &(imp.module_id), &mod, &visiting, &completed, tmp))?;
        ii <- ii + 1;
      }
      fi <- fi + 1;
    }

    mod.mod_imports <- sort_resolved_imports (reg, &(mod.mod_imports));
    let fin = comp_finalize_decls (reg, &(mod.import_decls));
    if fin.0.has_value () {
      let fe = fin.0.get_value ();
      return Result::err (String::from_view (reg, fe.view ()));
    }
    mod.import_decls <- fin.1;
    Result::ok mod
  }
}

pub fn comp_normalize_module ['s: Region](
  q: &CompQuerier 's,
  base_filename: StringView
) -> Result (IrModule 's) (String 's) {
  let reg = q.reg;
  let base = (comp_parse_and_desugar_file (reg, base_filename, true))?;
  let files = Vec::mk ['s, IrFile 's] reg;
  files.push base.file;
  let mod: IrModule 's = struct {
    module_id = base.module_id,
    mod_imports = Vec::mk ['s, IrResolvedImport 's] reg,
    mod_impls = base.mod_impls,
    mod_flags = base.mod_flags,
    import_decls = Vec::mk ['s, IrDecl 's] reg,
    files = files
  };
  let resolved = (comp_resolve_module (q, &mod))?;
  let rew = rewrite_self_recursive_module (reg, &resolved);
  if rew.0.has_value () {
    let re = rew.0.get_value ();
    return Result::err (String::from_view (reg, re.view ()));
  }
  Result::ok rew.1
}
