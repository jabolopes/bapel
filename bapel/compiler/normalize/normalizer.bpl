implements bapel.compiler.normalize

imports {
  bapel.collections
  bapel.compiler.ast
  bapel.compiler.ir
  bapel.compiler.parser
  bapel.core
  bapel.format
  bapel.region
}

pub trait ModuleQuerier {
  fn resolve_base_filename ['m: Region](self: &Self, reg: RegionHandle 'm, module_id: &ModuleID 'm) -> Filename 'm
  fn resolve_impl_filename ['m: Region](self: &Self, reg: RegionHandle 'm, base: &Filename 'm, rel: &Filename 'm) -> Filename 'm
  fn query_exports ['m: Region](self: &Self, mod_reg: RegionHandle 'm, module_id: &ModuleID 'm) -> Result (CompSourceFileQuery 'm) (String 'm)
}

scope ['m: Region] {
  pub type CompSourceFileQuery = struct {
    file_imports: Vec 'm (ModuleID 'm),
    file_impls: Vec 'm (Filename 'm),
    file_flags: Vec 'm (Filename 'm),
    decls: Vec 'm (IrDecl 'm)
  }

  fn clean_imports(mod_reg: RegionHandle 'm, imps: &Vec 'm (IrImport 'm)) -> Vec 'm (IrImport 'm) {
    let out = Vec.mk mod_reg;
    region tmp : Global {
      let seen = Map.mk tmp;
      for imp in imps {
        let norm = imp.module_id.to_filename tmp;
        if !(seen.contains &norm) {
          seen.insert (norm, true);
          out.push imp;
        }
      }
      ()
    };
    out
  }

  fn sort_resolved_imports(mod_reg: RegionHandle 'm, imps: &Vec 'm (IrResolvedImport 'm)) -> Vec 'm (IrResolvedImport 'm) {
    let res = Vec.mk mod_reg;
    let n = imps.size ();
    for imp in imps {
      res.push imp;
    }
    for i in Range.mk (1, n) {
      let key = res.get i;
      let j = i - 1;
      for j >= 0 {
        let cur = res.get j;
        if cur.module_id.name > key.module_id.name {
          res.set (j + 1, cur);
          j <- j - 1;
        } else {
          break;
        }
      }
      res.set (j + 1, key);
    }
    res
  }

  pub fn ast_fn_to_decl(mod_reg: RegionHandle 'm, f: &AstFunction 'm) -> IrDecl 'm {
    let arg_t = if f.args.size () == 0 {
      IrType.new_unit ()
    } else if f.args.size () == 1 {
      let a0 = f.args.get 0;
      a0.typ
    } else {
      let elems = Vec.mk mod_reg;
      for a in f.args {
        elems.push a.typ;
      }
      IrType.new_tuple elems
    };
    let fn_t = IrType.new_fun (mod_reg, arg_t, f.ret_type);
    let i = f.type_params.size () - 1;
    for i >= 0 {
      fn_t <- IrType.new_forall (mod_reg, f.type_params.get i, fn_t);
      i <- i - 1;
    }
    IrDecl.new_term (f.id, fn_t, f.export_flag, f.pos)
  }

  fn prepare_ast_file_decls(mod_reg: RegionHandle 'm, f: &AstFile 'm) -> (Optional (String 'm), AstFile 'm) {
    let decls = Vec.mk mod_reg;
    for d in f.decls {
      decls.push d;
    }
    for fn_val in f.functions {
      decls.push (ast_fn_to_decl (mod_reg, &fn_val));
    }
    let cleaned_imps = clean_imports (mod_reg, &f.file_imports);
    let empty_tis = Vec.mk mod_reg;
    let synth_tis = comp_synthesize_variant_constructors (mod_reg, &decls, &empty_tis);
    let (fin_err, fin_decls) = comp_finalize_decls (mod_reg, &decls);
    if fin_err is some err {
      return (Optional.some err, *f);
    }
    let out_f = *f;
    out_f.file_imports <- cleaned_imps;
    out_f.decls <- fin_decls;
    out_f.raw_decls <- decls;
    out_f.synth_trait_impls <- synth_tis;
    (Optional.none (), out_f)
  }

  fn resolve_module_import_rec ['r: Region, 'Q: ModuleQuerier](
    q: &'Q,
    mod_reg: RegionHandle 'm,
    module_id: &ModuleID 'm,
    mod: &AstModule 'm,
    visiting: &Map 'r (String 'r) bool,
    completed: &Map 'r (String 'r) bool,
    tmp: RegionHandle 'r
  ) -> Result () (String 'm) {
    let norm = module_id.to_filename tmp;
    if visiting.contains &norm {
      let sb = StringBuilder.mk mod_reg;
      format (&sb, "import cycle with module \"{module_id.name}\"");
      return Result.err (sb.freeze ());
    }
    if completed.contains &norm {
      return Result.ok ();
    }

    visiting.insert (norm, true);
    let mq = q.query_exports (mod_reg, module_id)?;
    let imp_fn = q.resolve_base_filename (mod_reg, module_id);
    let deps = Vec.mk mod_reg;
    for dep_s in mq.file_imports {
      deps.push (clone_module_id (&dep_s, mod_reg));
    }
    let ri = struct IrResolvedImport {
      module_id = *module_id,
      resolved_filename = imp_fn,
      deps = deps
    };
    mod.mod_imports.push ri;

    for dep in deps {
      resolve_module_import_rec ['m, 'r, 'Q] (q, mod_reg, &dep, mod, visiting, completed, tmp)?;
    }

    let imp_mod_name = module_id.name.clone_into mod_reg;
    for d_s in mq.decls {
      let d = clone_decl (&d_s, mod_reg);
      d.module_id <- imp_mod_name;
      mod.import_decls.push d;
    }

    visiting.remove &norm;
    completed.insert (norm, true);
    Result.ok ()
  }

  fn comp_assemble_ast_module ['Q: ModuleQuerier](
    q: &'Q,
    mod_reg: RegionHandle 'm,
    mod_in: &AstModule 'm
  ) -> Result (AstModule 'm) (String 'm) {
    let mod = *mod_in;
    let reg = mod_reg;

    region tmp : Global {
      let visiting = Map.mk tmp;
      let completed = Map.mk tmp;
      if !(mod.module_id.name.empty ()) {
        let self_norm = mod.module_id.to_filename tmp;
        visiting.insert (self_norm, true);
      }

      // 1. Resolve all impls declared in the base file.
      let old_impls = mod.mod_impls;
      let new_impls: Vec 'm (IrImpl 'm) = Vec.mk reg;
      let base_fn = if mod.files.size () == 0 {
        let ef = struct (Filename 'm) { value = "", pos = Pos.empty () };
        ef
      } else {
        let f0 = mod.files.get 0;
        f0.filename
      };

      let seen_impls = Set.mk tmp;
      for im in old_impls {
        let impl_fn = q.resolve_impl_filename (reg, &base_fn, &im.relative_filename);
        let impl_key = impl_fn.value.clone_into tmp;
        if seen_impls.contains &impl_key {
          let sb = StringBuilder.mk reg;
          format (&sb, "duplicate implementation file \"{impl_fn.value}\" in impls section");
          return Result.err (sb.freeze ());
        }
        seen_impls.insert impl_key;
        new_impls.push (struct IrImpl { relative_filename = impl_fn });

        let path_v = impl_fn.value;
        if path_v.ends_with ".bpl" {
          let impl_desugared = comp_parse_ast_file (reg, path_v, false)?;
          if impl_desugared.module_id.name != mod.module_id.name {
            let sb = StringBuilder.mk reg;
            format (&sb, "implementation file \"{path_v}\" declares module \"{impl_desugared.module_id.name}\", expected \"{mod.module_id.name}\"");
            return Result.err (sb.freeze ());
          }
          if impl_desugared.mod_impls.size () > 0 {
            let sb = StringBuilder.mk reg;
            format (&sb, "implementation file \"{path_v}\" cannot declare an impls section (only the base file may)");
            return Result.err (sb.freeze ());
          }
          if impl_desugared.mod_flags.size () > 0 {
            let sb = StringBuilder.mk reg;
            format (&sb, "implementation file \"{path_v}\" cannot declare a flags section (only the base file may)");
            return Result.err (sb.freeze ());
          }
          let f = impl_desugared.file;
          f.filename <- impl_fn;
          mod.files.push f;
        }
      }
      mod.mod_impls <- new_impls;

      // 2. Prepare per-file decls and resolve all imported modules.
      let fn_n = mod.files.size ();
      for fi in Range.mk (0, fn_n) {
        let f = mod.files.get fi;
        let (prep_err, prep_file) = prepare_ast_file_decls (reg, &f);
        if prep_err is some err {
          return Result.err err;
        }
        let ldn = prep_file.decls.size ();
        for ldi in Range.mk (0, ldn) {
          let ld = prep_file.decls.get ldi;
          ld.module_id <- mod.module_id.name;
          prep_file.decls.set (ldi, ld);
        }
        mod.files.set (fi, prep_file);

        for imp in prep_file.file_imports {
          resolve_module_import_rec ['m, tmp, 'Q] (q, reg, &imp.module_id, &mod, &visiting, &completed, tmp)?;
        }
      }

      // Implicitly import bapel.core as prelude for all modules except bapel.core itself.
      if mod.module_id.name != "bapel.core" {
        let core_id = mod.module_id;
        core_id.name <- "bapel.core";
        resolve_module_import_rec ['m, tmp, 'Q] (q, reg, &core_id, &mod, &visiting, &completed, tmp)?;
      }

      mod.mod_imports <- sort_resolved_imports (reg, &mod.mod_imports);
      let (fin_err, fin_decls) = comp_finalize_decls (reg, &mod.import_decls);
      if fin_err is some err {
        return Result.err err;
      }
      mod.import_decls <- fin_decls;
      Result.ok mod
    }
  }
  fn comp_parse_ast_file(
    mod_reg: RegionHandle 'm,
    filename: String,
    is_base: bool
  ) -> Result (CompAstFile 'm) (String 'm) {
    let sf = parser_ffi::parse_ast_file (mod_reg, filename)?;

    let mod_impls: Vec 'm (IrImpl 'm) = Vec.mk mod_reg;
    for rel in sf.file_impls {
      mod_impls.push (struct IrImpl { relative_filename = rel });
    }

    let mod_flags = Vec.mk mod_reg;
    for fl in sf.file_flags {
      mod_flags.push (fl.value.clone_into mod_reg);
    }

    let file_imports: Vec 'm (IrImport 'm) = Vec.mk mod_reg;
    for mid in sf.file_imports {
      file_imports.push (struct IrImport { module_id = mid });
    }

    let decls = Vec.mk mod_reg;
    let trait_impls = Vec.mk mod_reg;
    let functions = Vec.mk mod_reg;

    for s in sf.body {
      match s {
        ast_decl_source d => {
          if d.data is trait_decl {
            decls.push (comp_desugar_trait_decl (mod_reg, &d));
          } else {
            comp_desugar_variant_structs (mod_reg, &d, &decls);
          }
        },
        ast_fn_source f => { functions.push f; () },
        ast_trait_source tr => {
          let ir_methods = Vec.mk mod_reg;
          for m in tr.methods {
            let sig = struct IrSignature {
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
        ast_impl_source im => {
          trait_impls.push im;
        }
      }
    }

    let fn_val = struct Filename {
      value = filename.clone_into mod_reg,
      pos = Pos.empty ()
    };
    let f = struct AstFile {
      case_val = if is_base {
        variant { IrFileCase file_base = () }
      } else {
        variant { IrFileCase file_impl = () }
      },
      filename = fn_val,
      file_imports = file_imports,
      decls = decls,
      raw_decls = Vec.mk mod_reg,
      trait_impls = trait_impls,
      synth_trait_impls = Vec.mk mod_reg,
      functions = functions
    };

    let out = struct CompAstFile {
      module_id = sf.module_id,
      mod_impls = mod_impls,
      mod_flags = mod_flags,
      file = f
    };
    Result.ok out
  }

  pub fn comp_normalize_module_in ['Q: ModuleQuerier](
    mod_reg: RegionHandle 'm,
    q: &'Q,
    base_filename: String
  ) -> Result (IrModule 'm) (String 'm) {
    let base = comp_parse_ast_file (mod_reg, base_filename, true)?;
    let files = Vec.mk mod_reg;
    files.push base.file;
    let mod = struct AstModule {
      module_id = base.module_id,
      mod_imports = Vec.mk mod_reg,
      mod_impls = base.mod_impls,
      mod_flags = base.mod_flags,
      import_decls = Vec.mk mod_reg,
      files = files
    };
    let assembled = comp_assemble_ast_module ['m, 'Q] (q, mod_reg, &mod)?;
    let named = comp_lower_and_resolve (mod_reg, &assembled)?;
    let (rew_err, rew_mod) = rewrite_self_recursive_module (mod_reg, &named);
    if rew_err is some err {
      return Result.err err;
    }
    let (sort_err, sorted_decls) = comp_topo_sort_decls (mod_reg, &rew_mod.decls);
    if sort_err is some err {
      return Result.err err;
    }
    rew_mod.decls <- sorted_decls;
    Result.ok rew_mod
  }
}
