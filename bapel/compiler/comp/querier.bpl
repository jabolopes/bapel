implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ast
  bapel.compiler.ir
  bapel.compiler.normalize
  bapel.compiler.parser
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
  bapel.sync
}

fn filter_exported_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out = Vec.mk mod_reg;
  region tmp : Global {
    let exported_types = Set.mk [tmp, String tmp] tmp;
    exported_types.insert "Ptr";

    for d in decls {
      if d.export_flag {
        match d.data {
          name_decl nd => { exported_types.insert (nd.id.clone_into tmp); () },
          alias_decl ad => { exported_types.insert (ad.id.clone_into tmp); () },
          trait_decl tr => { exported_types.insert (tr.id.clone_into tmp); () },
          _ => ()
        }
      }
    }

    for d in decls {
      let keep = match d.data {
        impl_decl im => {
          let head_name = (im.type_name.base_name ()).clone_into tmp;
          let trait_name = (im.trait_type.base_name ()).clone_into tmp;
          let has_type = !(head_name.empty ()) && exported_types.contains &head_name;
          let has_trait = !(trait_name.empty ()) && exported_types.contains &trait_name;
          has_type || has_trait
        },
        _ => d.export_flag
      };
      if keep {
        d.export_flag <- true;
        out.push d;
      }
    }
    ()
  };
  out
}

fn replace_all ['r: Region, 's1: Region, 's2: Region](reg: RegionHandle 'r, src: String 'r, from: String 's1, to: String 's2) -> String 'r {
  let sb = StringBuilder.mk reg;
  let from_len = from.size ();
  let slen = src.size ();
  let pos = 0;
  for pos < slen {
    let idx = src.find (from, pos);
    if idx < 0 {
      let rem = src.substr (pos, slen - pos);
      sb.append rem;
      pos <- slen;
    } else {
      let chunk = src.substr (pos, idx - pos);
      sb.append chunk;
      sb.append to;
      pos <- idx + from_len;
    }
  }
  sb.freeze ()
}

pub fn comp_query_source_file ['m: Region, 's: Region](
  mod_reg: RegionHandle 'm,
  filename: String 's
) -> Result (CompSourceFileQuery 'm) (String 'm) {
  let empty_q: CompSourceFileQuery 'm = struct {
    file_imports = Vec.mk mod_reg,
    file_impls = Vec.mk mod_reg,
    file_flags = Vec.mk mod_reg,
    decls = Vec.mk mod_reg
  };
  if !(filename.ends_with ".bpl") {
    return Result.ok empty_q;
  }

  let sf = (parser_ffi::parse_ast_file (mod_reg, filename))?;
  comp_query_ast_file (mod_reg, &sf)
}

fn comp_query_ast_file ['m: Region](
  mod_reg: RegionHandle 'm,
  sf: &AstSourceFile 'm
) -> Result (CompSourceFileQuery 'm) (String 'm) {
  let decls = Vec.mk ['m, IrDecl 'm] mod_reg;
  let fn_decls = Vec.mk ['m, IrDecl 'm] mod_reg;
  let impl_decls = Vec.mk ['m, IrDecl 'm] mod_reg;
  for s in sf.body {
    match s {
      ast_decl_source d => {
        if d.data is trait_decl {
          decls.push (comp_desugar_trait_decl (mod_reg, &d));
        } else {
          decls.push d;
        }
      },
      ast_trait_source tr => {
        let ir_methods = Vec.mk ['m, IrSignature 'm] mod_reg;
        for m in tr.methods {
          let sig: IrSignature 'm = struct {
            id = m.id,
            type_params = m.type_params,
            args = m.args,
            ret_type = m.ret_type
          };
          ir_methods.push sig;
        }
        let d = IrDecl.new_trait (tr.id, tr.type_params, ir_methods, tr.export_flag, tr.pos);
        decls.push (comp_desugar_trait_decl (mod_reg, &d));
      },
      ast_fn_source f => {
        fn_decls.push (ast_fn_to_decl (mod_reg, &f));
      },
      ast_impl_source im => {
        let sigs = Vec.mk ['m, IrSignature 'm] mod_reg;
        for m in im.methods {
          let sig: IrSignature 'm = struct {
            id = m.id,
            type_params = m.type_params,
            args = m.args,
            ret_type = m.ret_type
          };
          sigs.push (comp_substitute_self_in_signature (mod_reg, &sig, &(im.type_name)));
        }
        let trait_t = match im.case_val {
          trait_impl _ => im.trait_type,
          inherent_impl _ => IrType.new_unit ()
        };
        impl_decls.push (IrDecl.new_impl (im.case_val, im.type_params, trait_t, im.type_name, sigs, im.pos));
      }
    }
  }
  for d in fn_decls {
    decls.push d;
  }
  for d in impl_decls {
    decls.push d;
  }
  let synth_decls = comp_synthesize_query_variant_constructors (mod_reg, &decls);
  let q: CompSourceFileQuery 'm = struct {
    file_imports = sf.file_imports,
    file_impls = sf.file_impls,
    file_flags = sf.file_flags,
    decls = synth_decls
  };
  Result.ok q
}

pub type CompQuerier ['s: Region] = struct {
  reg: RegionHandle 's,
  finder: CompModuleFinder 's,
  cache: Map 's (String 's) (CompSourceFileQuery 's),
  parsed_cache: Map 's (String 's) (AstSourceFile 's),
  mu: Mutex 's ()
}

impl ['s: Region] CompQuerier 's {
  fn mk(reg: RegionHandle 's, finder: CompModuleFinder 's) -> CompQuerier 's {
    let q: CompQuerier 's = struct {
      reg = reg,
      finder = finder,
      cache = Map.mk ['s, String 's, CompSourceFileQuery 's] reg,
      parsed_cache = Map.mk ['s, String 's, AstSourceFile 's] reg,
      mu = mutex_mk ['s, ()] (reg, ())
    };
    q
  }

  fn parse_ast_file ['r: Region](self: &Self, filename: String 'r) -> Result (AstSourceFile 's) (String 's) {
    let key = filename.clone_into self.reg;
    if self.parsed_cache.get &key is some sf {
      return Result.ok sf;
    }
    let sf = (parser_ffi::parse_ast_file (self.reg, filename))?;
    self.parsed_cache.insert (key, sf);
    Result.ok sf
  }

  fn query_source_file ['r: Region](self: &Self, filename: String 'r) -> Result (CompSourceFileQuery 's) (String 's) {
    let empty_q: CompSourceFileQuery 's = struct {
      file_imports = Vec.mk self.reg,
      file_impls = Vec.mk self.reg,
      file_flags = Vec.mk self.reg,
      decls = Vec.mk self.reg
    };
    if !(filename.ends_with ".bpl") {
      return Result.ok empty_q;
    }
    let sf = (self.parse_ast_file filename)?;
    comp_query_ast_file (self.reg, &sf)
  }

  fn register_module ['r: Region](self: &Self, name: String 'r, query: CompSourceFileQuery 's) -> () {
    let k = name.clone_into self.reg;
    self.cache.insert (k, query);
  }

  fn query_module ['m: Region](self: &Self, module_id: &ModuleID 'm) -> Result (CompSourceFileQuery 's) (String 's) {
    let key = module_id.name.clone_into self.reg;
    if self.cache.get &key is some v {
      return Result.ok v;
    }

    let base_fn = self.finder.base_source_filename (self.reg, module_id);
    if base_fn.value.empty () {
      let sb = StringBuilder.mk self.reg;
      format (&sb, "could not find module {module_id.name}");
      return Result.err (sb.freeze ());
    }

    let base_q = (self.query_source_file base_fn.value)?;
    let all_imports = Vec.mk ['s, ModuleID 's] self.reg;
    for imp in base_q.file_imports {
      all_imports.push imp;
    }
    let all_decls = Vec.mk ['s, IrDecl 's] self.reg;
    for d in base_q.decls {
      d.pos.filename <- module_id.name.clone_into self.reg;
      all_decls.push d;
    }

    for rel in base_q.file_impls {
      let impl_fn = self.finder.impl_source_filename (self.reg, &base_fn, &rel);
      if self.query_source_file impl_fn.value is ok iq {
        for imp in iq.file_imports {
          all_imports.push imp;
        }
        for d in iq.decls {
          d.pos.filename <- module_id.name.clone_into self.reg;
          all_decls.push d;
        }
      }
    }

    let out: CompSourceFileQuery 's = struct {
      file_imports = all_imports,
      file_impls = base_q.file_impls,
      file_flags = base_q.file_flags,
      decls = all_decls
    };
    self.cache.insert (key, out);
    Result.ok out
  }

  fn query_module_exports ['m: Region](self: &Self, module_id: &ModuleID 'm) -> Result (CompSourceFileQuery 's) (String 's) {
    let q = (self.query_module module_id)?;
    let exp_decls = filter_exported_decls (self.reg, &(q.decls));
    let out: CompSourceFileQuery 's = struct {
      file_imports = q.file_imports,
      file_impls = q.file_impls,
      file_flags = q.file_flags,
      decls = exp_decls
    };
    Result.ok out
  }
}

impl ['s: Region] ModuleQuerier for (CompQuerier 's) {
  fn resolve_base_filename ['m: Region](self: &Self, reg: RegionHandle 'm, module_id: &ModuleID 'm) -> Filename 'm {
    self.finder.base_source_filename (reg, module_id)
  }

  fn resolve_impl_filename ['m: Region](self: &Self, reg: RegionHandle 'm, base: &Filename 'm, rel: &Filename 'm) -> Filename 'm {
    self.finder.impl_source_filename (reg, base, rel)
  }

  fn query_exports ['m: Region](self: &Self, mod_reg: RegionHandle 'm, module_id: &ModuleID 'm) -> Result (CompSourceFileQuery 'm) (String 'm) {
    let mq_res = self.mu.lock (fn [self, module_id] (_: &()) { self.query_module_exports module_id });
    let mq = match mq_res {
      ok v => v,
      err e => return Result.err (e.clone_into mod_reg)
    };
    let imps = Vec.mk ['m, ModuleID 'm] mod_reg;
    for dep_s in mq.file_imports {
      imps.push (clone_module_id (&dep_s, mod_reg));
    }
    let out_impls = Vec.mk ['m, Filename 'm] mod_reg;
    for im_s in mq.file_impls {
      let fn_v: Filename 'm = struct { value = im_s.value.clone_into mod_reg, pos = Pos.empty () };
      out_impls.push fn_v;
    }
    let out_flags = Vec.mk ['m, Filename 'm] mod_reg;
    for fl_s in mq.file_flags {
      let fl_v: Filename 'm = struct { value = fl_s.value.clone_into mod_reg, pos = Pos.empty () };
      out_flags.push fl_v;
    }
    let decls = Vec.mk ['m, IrDecl 'm] mod_reg;
    for d_s in mq.decls {
      decls.push (clone_decl (&d_s, mod_reg));
    }
    let out: CompSourceFileQuery 'm = struct {
      file_imports = imps,
      file_impls = out_impls,
      file_flags = out_flags,
      decls = decls
    };
    Result.ok out
  }
}

pub fn comp_normalize_module ['s: Region, 'f: Region](
  q: &CompQuerier 's,
  base_filename: String 'f
) -> Result (IrModule 's) (String 's) {
  comp_normalize_module_in (q.reg, q, base_filename)
}
