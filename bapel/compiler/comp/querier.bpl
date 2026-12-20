implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ast
  bapel.compiler.ir
  bapel.compiler.parser
  bapel.core
  bapel.format
  bapel.fs
  bapel.region
}

fn filter_exported_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out = Vec::mk mod_reg;
  region tmp : Global {
    let exported_types = Set::mk [tmp, String tmp] tmp;
    exported_types.insert "Ptr";

    for d in decls {
      if d.export_flag {
        match d.data {
          name_decl nd => { exported_types.insert (String::from_view (tmp, nd.id)); () },
          alias_decl ad => { exported_types.insert (String::from_view (tmp, ad.id)); () },
          trait_decl tr => { exported_types.insert (String::from_view (tmp, tr.id)); () },
          _ => ()
        }
      }
    }

    for d in decls {
      let keep = match d.data {
        impl_decl im => {
          let head_name = String::from_view (tmp, im.type_name.base_name ());
          let trait_name = String::from_view (tmp, im.trait_type.base_name ());
          let has_type = !(head_name.empty ()) && exported_types.contains (&head_name);
          let has_trait = !(trait_name.empty ()) && exported_types.contains (&trait_name);
          has_type || has_trait
        },
        _ => d.export_flag
      };
      if keep {
        d.export_flag <- true;
        out.push d;
        ()
      }
    }
    ()
  };
  out
}

fn clean_imports ['m: Region](mod_reg: RegionHandle 'm, imps: &Vec 'm (IrImport 'm)) -> Vec 'm (IrImport 'm) {
  let out = Vec::mk mod_reg;
  region tmp : Global {
    let seen = Map::mk tmp;
    for imp in imps {
      let norm = imp.module_id.to_filename tmp;
      if !(seen.contains (&norm)) {
        seen.insert (norm, true);
        out.push imp;
        ()
      }
    }
    ()
  };
  out
}

fn sort_resolved_imports ['m: Region](mod_reg: RegionHandle 'm, imps: &Vec 'm (IrResolvedImport 'm)) -> Vec 'm (IrResolvedImport 'm) {
  let res = Vec::mk mod_reg;
  let n = imps.size ();
  for imp in imps {
    res.push imp;
  }
  for i in Range::mk (1, n) {
    let key = res.get i;
    let j = i - 1;
    let done = false;
    for j >= 0 && !done {
      let cur = res.get j;
      if cur.module_id.name > key.module_id.name {
        res.set (j + 1, cur);
        j <- j - 1;
      } else {
        done <- true;
      }
    }
    res.set (j + 1, key);
  }
  res
}

fn prepare_file_decls ['m: Region](mod_reg: RegionHandle 'm, f: &IrFile 'm) -> (Optional (String 'm), IrFile 'm) {
  let decls = Vec::mk mod_reg;
  for d in f.decls {
    decls.push d;
  }
  for fn_val in f.functions {
    decls.push (fn_val.to_decl mod_reg);
  }
  let cleaned_imps = clean_imports (mod_reg, &(f.file_imports));
  let cleaned_tis = clean_trait_impls (mod_reg, &(f.trait_impls));
  let synth_tis = comp_synthesize_variant_constructors (mod_reg, &decls, &cleaned_tis);
  let fin_res = comp_finalize_decls (mod_reg, &decls);
  match fin_res.0 {
    some err => { return (Optional::some err, *f); },
    none _ => ()
  }
  let out_f = *f;
  out_f.file_imports <- cleaned_imps;
  out_f.decls <- fin_res.1;
  out_f.trait_impls <- synth_tis;
  (Optional::none (), out_f)
}

fn replace_all ['r: Region, 's1: Region, 's2: Region](reg: RegionHandle 'r, src: String 'r, from: String 's1, to: String 's2) -> String 'r {
  let sb = StringBuilder::mk reg;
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

pub type CompSourceFileQuery ['m: Region] = struct {
  file_imports: Vec 'm (ModuleID 'm),
  file_impls: Vec 'm (Filename 'm),
  file_flags: Vec 'm (Filename 'm),
  decls: Vec 'm (IrDecl 'm)
}

pub fn comp_query_source_file ['m: Region, 's: Region](
  mod_reg: RegionHandle 'm,
  filename: String 's
) -> Result (CompSourceFileQuery 'm) (String 'm) {
  let empty_q: CompSourceFileQuery 'm = struct {
    file_imports = Vec::mk mod_reg,
    file_impls = Vec::mk mod_reg,
    file_flags = Vec::mk mod_reg,
    decls = Vec::mk mod_reg
  };
  if !(filename.ends_with ".bpl") {
    return Result::ok empty_q;
  }

  let pf = (parser_ffi::parse_file (mod_reg, filename))?;
  comp_query_parsed_file (mod_reg, &pf)
}

fn comp_query_parsed_file ['m: Region](
  mod_reg: RegionHandle 'm,
  pf: &ParsedFile 'm
) -> Result (CompSourceFileQuery 'm) (String 'm) {
  let decls = Vec::mk mod_reg;
  for d in pf.decls {
    let is_trait = match d.data { trait_decl _ => true, _ => false };
    if is_trait {
      decls.push (comp_desugar_trait_decl (mod_reg, &d));
    } else {
      decls.push d;
    }
  }
  for f in pf.functions {
    decls.push (f.to_decl mod_reg);
  }
  for ti in pf.trait_impls {
    let new_methods = Vec::mk mod_reg;
    for m in ti.methods {
      new_methods.push (comp_substitute_self_in_function (mod_reg, &m, &(ti.type_name)));
    }
    ti.methods <- new_methods;
    decls.push (ti.to_decl mod_reg);
  }
  let synth_decls = comp_synthesize_query_variant_constructors (mod_reg, &decls);
  let q: CompSourceFileQuery 'm = struct {
    file_imports = pf.file_imports,
    file_impls = pf.file_impls,
    file_flags = pf.file_flags,
    decls = synth_decls
  };
  Result::ok q
}

// TODO: Move AstFile and CompAstFile to bapel.compiler.ast.
type AstFile ['m: Region] = struct {
  case_val: IrFileCase,
  filename: Filename 'm,
  file_imports: Vec 'm (IrImport 'm),
  decls: Vec 'm (IrDecl 'm),
  raw_decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (AstImpl 'm),
  synth_trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (AstFunction 'm)
}

type CompAstFile ['m: Region] = struct {
  module_id: ModuleID 'm,
  mod_impls: Vec 'm (IrImpl 'm),
  mod_flags: Vec 'm (String 'm),
  file: AstFile 'm
}

fn ast_fn_to_decl ['m: Region](mod_reg: RegionHandle 'm, f: &AstFunction 'm) -> IrDecl 'm {
  let arg_t = if f.args.size () == 0 {
    IrType::new_unit ()
  } else if f.args.size () == 1 {
    let a0 = f.args.get 0;
    a0.typ
  } else {
    let elems = Vec::mk ['m, IrType 'm] mod_reg;
    for a in f.args {
      elems.push a.typ;
    }
    IrType::new_tuple elems
  };
  let fn_t = IrType::new_fun (mod_reg, arg_t, f.ret_type);
  let i = f.type_params.size () - 1;
  for i >= 0 {
    fn_t <- IrType::new_forall (mod_reg, f.type_params.get i, fn_t);
    i <- i - 1;
  }
  IrDecl::new_term (f.id, fn_t, f.export_flag, f.pos)
}

fn prepare_ast_file_decls ['m: Region](mod_reg: RegionHandle 'm, f: &AstFile 'm) -> (Optional (String 'm), AstFile 'm) {
  let decls = Vec::mk mod_reg;
  for d in f.decls {
    decls.push d;
  }
  for fn_val in f.functions {
    decls.push (ast_fn_to_decl (mod_reg, &fn_val));
  }
  let cleaned_imps = clean_imports (mod_reg, &(f.file_imports));
  let empty_tis = Vec::mk ['m, IrTraitImpl 'm] mod_reg;
  let synth_tis = comp_synthesize_variant_constructors (mod_reg, &decls, &empty_tis);
  let fin_res = comp_finalize_decls (mod_reg, &decls);
  match fin_res.0 {
    some err => { return (Optional::some err, *f); },
    none _ => ()
  }
  let out_f = *f;
  out_f.file_imports <- cleaned_imps;
  out_f.decls <- fin_res.1;
  out_f.raw_decls <- decls;
  out_f.synth_trait_impls <- synth_tis;
  (Optional::none (), out_f)
}

fn comp_parse_ast_file ['m: Region, 'f: Region](
  mod_reg: RegionHandle 'm,
  filename: String 'f,
  is_base: bool
) -> Result (CompAstFile 'm) (String 'm) {
  let sf = (parser_ffi::parse_ast_file (mod_reg, filename))?;

  let mod_impls = Vec::mk ['m, IrImpl 'm] mod_reg;
  for rel in sf.file_impls {
    mod_impls.push (struct { relative_filename = rel });
  }

  let mod_flags = Vec::mk mod_reg;
  for fl in sf.file_flags {
    mod_flags.push (String::from_view (mod_reg, fl.value));
  }

  let file_imports = Vec::mk ['m, IrImport 'm] mod_reg;
  for mid in sf.file_imports {
    file_imports.push (struct { module_id = mid });
  }

  let decls = Vec::mk mod_reg;
  let trait_impls = Vec::mk ['m, AstImpl 'm] mod_reg;
  let functions = Vec::mk ['m, AstFunction 'm] mod_reg;

  for s in sf.body {
    match s {
      ast_decl_source d => {
        let is_trait = match d.data { trait_decl _ => true, _ => false };
        if is_trait {
          decls.push (comp_desugar_trait_decl (mod_reg, &d));
        } else {
          decls.push d;
        }
      },
      ast_fn_source f => { functions.push f; () },
      ast_trait_source tr => {
        let ir_methods = Vec::mk ['m, IrSignature 'm] mod_reg;
        for m in tr.methods {
          let sig: IrSignature 'm = struct {
            id = m.id,
            type_params = m.type_params,
            args = m.args,
            ret_type = m.ret_type
          };
          ir_methods.push sig;
        }
        let d = IrDecl::new_trait (tr.id, tr.type_params, ir_methods, tr.export_flag, tr.pos);
        decls.push (comp_desugar_trait_decl (mod_reg, &d));
      },
      ast_impl_source im => {
        trait_impls.push im;
        ()
      }
    }
  }

  let fn_val: Filename 'm = struct {
    value = String::from_view (mod_reg, filename),
    pos = Pos::empty ()
  };
  let f: AstFile 'm = struct {
    case_val = if is_base {
      variant { IrFileCase file_base = () }
    } else {
      variant { IrFileCase file_impl = () }
    },
    filename = fn_val,
    file_imports = file_imports,
    decls = decls,
    raw_decls = Vec::mk ['m, IrDecl 'm] mod_reg,
    trait_impls = trait_impls,
    synth_trait_impls = Vec::mk ['m, IrTraitImpl 'm] mod_reg,
    functions = functions
  };

  let out: CompAstFile 'm = struct {
    module_id = sf.module_id,
    mod_impls = mod_impls,
    mod_flags = mod_flags,
    file = f
  };
  Result::ok out
}

type CompDesugaredFile ['m: Region] = struct {
  module_id: ModuleID 'm,
  mod_impls: Vec 'm (IrImpl 'm),
  mod_flags: Vec 'm (String 'm),
  file: IrFile 'm
}

fn comp_parse_and_desugar_file ['m: Region, 'f: Region](
  mod_reg: RegionHandle 'm,
  filename: String 'f,
  is_base: bool
) -> Result (CompDesugaredFile 'm) (String 'm) {
  let pf = (parser_ffi::parse_file (mod_reg, filename))?;

  let mod_impls = Vec::mk ['m, IrImpl 'm] mod_reg;
  for rel in pf.file_impls {
    mod_impls.push (struct { relative_filename = rel });
  }

  let mod_flags = Vec::mk mod_reg;
  for fl in pf.file_flags {
    mod_flags.push (String::from_view (mod_reg, fl.value));
  }

  let file_imports = Vec::mk ['m, IrImport 'm] mod_reg;
  for mid in pf.file_imports {
    file_imports.push (struct { module_id = mid });
  }

  let decls = Vec::mk mod_reg;
  for d in pf.decls {
    let is_trait = match d.data { trait_decl _ => true, _ => false };
    if is_trait {
      decls.push (comp_desugar_trait_decl (mod_reg, &d));
    } else {
      decls.push d;
    }
  }

  let trait_impls = Vec::mk mod_reg;
  for ti in pf.trait_impls {
    let new_methods = Vec::mk mod_reg;
    for m in ti.methods {
      new_methods.push (comp_substitute_self_in_function (mod_reg, &m, &(ti.type_name)));
    }
    ti.methods <- new_methods;
    trait_impls.push ti;
  }

  let fn_val: Filename 'm = struct {
    value = String::from_view (mod_reg, filename),
    pos = Pos::empty ()
  };
  let f: IrFile 'm = struct {
    case_val = if is_base {
      variant { IrFileCase file_base = () }
    } else {
      variant { IrFileCase file_impl = () }
    },
    filename = fn_val,
    file_imports = file_imports,
    decls = decls,
    trait_impls = trait_impls,
    functions = pf.functions
  };

  let out: CompDesugaredFile 'm = struct {
    module_id = pf.module_id,
    mod_impls = mod_impls,
    mod_flags = mod_flags,
    file = f
  };
  Result::ok out
}


pub type CompQuerier ['s: Region] = struct {
  reg: RegionHandle 's,
  finder: CompModuleFinder 's,
  cache: Map 's (String 's) (CompSourceFileQuery 's),
  parsed_cache: Map 's (String 's) (ParsedFile 's)
}

impl ['s: Region] CompQuerier 's {
  fn mk(reg: RegionHandle 's, finder: CompModuleFinder 's) -> CompQuerier 's {
    let q: CompQuerier 's = struct {
      reg = reg,
      finder = finder,
      cache = Map::mk ['s, String 's, CompSourceFileQuery 's] reg,
      parsed_cache = Map::mk ['s, String 's, ParsedFile 's] reg
    };
    q
  }

  fn parse_file ['r: Region](self: &Self, filename: String 'r) -> Result (ParsedFile 's) (String 's) {
    let key = String::from_view (self.reg, filename);
    match self.parsed_cache.get (&key) {
      some pf => return Result::ok pf,
      none _ => ()
    }
    let pf = (parser_ffi::parse_file (self.reg, filename))?;
    self.parsed_cache.insert (key, pf);
    Result::ok pf
  }

  fn query_source_file ['r: Region](self: &Self, filename: String 'r) -> Result (CompSourceFileQuery 's) (String 's) {
    let empty_q: CompSourceFileQuery 's = struct {
      file_imports = Vec::mk self.reg,
      file_impls = Vec::mk self.reg,
      file_flags = Vec::mk self.reg,
      decls = Vec::mk self.reg
    };
    if !(filename.ends_with ".bpl") {
      return Result::ok empty_q;
    }
    let pf = (self.parse_file filename)?;
    comp_query_parsed_file (self.reg, &pf)
  }

  fn register_module ['r: Region](self: &Self, name: String 'r, query: CompSourceFileQuery 's) -> () {
    let k = String::from_view (self.reg, name);
    self.cache.insert (k, query);
    ()
  }

  fn query_module ['m: Region](self: &Self, module_id: &ModuleID 'm) -> Result (CompSourceFileQuery 's) (String 's) {
    let key = String::from_view (self.reg, module_id.name);
    match self.cache.get (&key) {
      some v => { return Result::ok v; },
      none _ => ()
    }

    let base_fn = self.finder.base_source_filename (self.reg, module_id);
    if base_fn.value.empty () {
      let sb = StringBuilder::mk self.reg;
      format (&sb, "could not find module {module_id.name}");
      return Result::err (sb.freeze ());
    }

    let base_q = (self.query_source_file base_fn.value)?;
    let all_decls = Vec::mk ['s, IrDecl 's] self.reg;
    for d in base_q.decls {
      d.pos.filename <- String::from_view (self.reg, module_id.name);
      all_decls.push d;
    }

    for rel in base_q.file_impls {
      let impl_fn = self.finder.impl_source_filename (self.reg, &base_fn, &rel);
      match self.query_source_file impl_fn.value {
        ok iq => {
          for d in iq.decls {
            d.pos.filename <- String::from_view (self.reg, module_id.name);
            all_decls.push d;
          }
        },
        err _ => ()
      }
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

  fn query_module_exports ['m: Region](self: &Self, module_id: &ModuleID 'm) -> Result (CompSourceFileQuery 's) (String 's) {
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
