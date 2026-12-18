implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.compiler.parser
  bapel.core
  bapel.fs
  bapel.region
}

pub fn filter_exported_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out = Vec::mk mod_reg;
  region tmp : Global {
    let exported_types = Set::mk [tmp, String tmp] tmp;
    exported_types.insert "Ptr";

    let n = decls.size ();
    let i = 0;
    for i < n {
      let d = decls.get i;
      if d.export_flag {
        match d.data {
          name_decl nd => { exported_types.insert (String::from_view (tmp, nd.id)); () },
          alias_decl ad => { exported_types.insert (String::from_view (tmp, ad.id)); () },
          _ => ()
        }
      }
      i <- i + 1;
    }

    let j = 0;
    for j < n {
      let d = decls.get j;
      let keep = match d.data {
        impl_decl im => {
          let head_name = String::from_view (tmp, im.type_name.base_name ());
          !(head_name.empty ()) && exported_types.contains (&head_name)
        },
        _ => d.export_flag
      };
      if keep {
        out.push d;
        ()
      }
      j <- j + 1;
    }
    ()
  };
  out
}

fn clean_imports ['m: Region](mod_reg: RegionHandle 'm, imps: &Vec 'm (IrImport 'm)) -> Vec 'm (IrImport 'm) {
  let out = Vec::mk mod_reg;
  region tmp : Global {
    let seen = Map::mk tmp;
    let n = imps.size ();
    let i = 0;
    for i < n {
      let imp = imps.get i;
      let norm = imp.module_id.to_filename tmp;
      if !(seen.contains (&norm)) {
        seen.insert (norm, true);
        out.push imp;
        ()
      }
      i <- i + 1;
    }
    ()
  };
  out
}

fn sort_resolved_imports ['m: Region](mod_reg: RegionHandle 'm, imps: &Vec 'm (IrResolvedImport 'm)) -> Vec 'm (IrResolvedImport 'm) {
  let res = Vec::mk mod_reg;
  let n = imps.size ();
  let ci = 0;
  for ci < n {
    res.push (imps.get ci);
    ci <- ci + 1;
  }
  let i = 1;
  for i < n {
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
    i <- i + 1;
  }
  res
}

fn prepare_file_decls ['m: Region](mod_reg: RegionHandle 'm, f: &IrFile 'm) -> (Optional (String 'm), IrFile 'm) {
  let decls = Vec::mk mod_reg;
  let dn = f.decls.size ();
  let di = 0;
  for di < dn {
    decls.push (f.decls.get di);
    di <- di + 1;
  }
  let fn_n = f.functions.size ();
  let fi = 0;
  for fi < fn_n {
    let fn_val = f.functions.get fi;
    decls.push (fn_val.to_decl mod_reg);
    fi <- fi + 1;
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

fn normalize_annotation_decl ['r: Region](reg: RegionHandle 'r, raw: String 'r) -> Optional (String 'r) {
  let n = raw.size ();
  let first = 0;
  for first < n && (raw.at first == ' ' || raw.at first == '\t' || raw.at first == '\r' || raw.at first == '\n') {
    first <- first + 1;
  }
  if first >= n {
    return Optional::none ();
  }
  let s = raw.substr (first, n - first);
  if s.starts_with "export " {
    let rest = s.substr (7, s.size () - 7);
    let sb = StringBuilder::mk reg;
    sb.append "pub ";
    sb.append rest;
    s <- sb.freeze ();
  }
  s <- replace_all ['r] (reg, s, "∗", "*");
  s <- replace_all ['r] (reg, s, ":: * -> * -> *", "['a, 'b]");
  s <- replace_all ['r] (reg, s, ":: * -> *", "['a]");
  Optional::some s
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
  if filename.ends_with ".cc" || filename.ends_with ".cpp" ||
     filename.ends_with ".cxx" || filename.ends_with ".c" {
    return Result::ok empty_q;
  }
  if filename.ends_with ".h" {
    let decls = Vec::mk mod_reg;
    let open_ok = region tmp : Global {
      match read_file (tmp, filename) {
        none _ => false,
        some cs => {
          let clen = cs.size ();
          let pos = 0;
          let line_no = 1;
          for pos < clen {
            let nl = cs.find ("\n", pos);
            let line_end = if nl < 0 { clen } else { nl };
            let line = cs.substr (pos, line_end - pos);
            let idx = line.find ("@bpl:", 0);
            if idx >= 0 {
              let raw_v = line.substr (idx + 5, line.size () - (idx + 5));
              match normalize_annotation_decl (tmp, raw_v) {
                some ds => {
                  match parser_ffi::parse_decl (mod_reg, ds, filename) {
                    ok d => {
                      d.pos <- Pos::mk (String::from_view (mod_reg, filename), line_no, line_no);
                      decls.push d;
                      ()
                    },
                    err _ => ()
                  }
                },
                none _ => ()
              }
            }
            pos <- if nl < 0 { clen } else { nl + 1 };
            line_no <- line_no + 1;
          }
          true
        }
      }
    };
    if !open_ok {
      let sb = StringBuilder::mk mod_reg;
      sb.append "failed to open header file: ";
      sb.append filename;
      return Result::err (sb.freeze ());
    }
    let q: CompSourceFileQuery 'm = struct {
      file_imports = Vec::mk mod_reg,
      file_impls = Vec::mk mod_reg,
      file_flags = Vec::mk mod_reg,
      decls = decls
    };
    return Result::ok q;
  }

  let pf = (parser_ffi::parse_file (mod_reg, filename))?;
  let decls = Vec::mk mod_reg;
  let dn = pf.decls.size ();
  let di = 0;
  for di < dn {
    let d = pf.decls.get di;
    let is_trait = match d.data { trait_decl _ => true, _ => false };
    if is_trait {
      decls.push (comp_desugar_trait_decl (mod_reg, &d));
    } else {
      decls.push d;
    }
    di <- di + 1;
  }
  let fnn = pf.functions.size ();
  let fni = 0;
  for fni < fnn {
    let f = pf.functions.get fni;
    decls.push (f.to_decl mod_reg);
    fni <- fni + 1;
  }
  let tin = pf.trait_impls.size ();
  let tii = 0;
  for tii < tin {
    let ti = pf.trait_impls.get tii;
    let new_methods = Vec::mk mod_reg;
    let mn = ti.methods.size ();
    let mi = 0;
    for mi < mn {
      let m = ti.methods.get mi;
      new_methods.push (comp_substitute_self_in_function (mod_reg, &m, &(ti.type_name)));
      mi <- mi + 1;
    }
    ti.methods <- new_methods;
    decls.push (ti.to_decl mod_reg);
    tii <- tii + 1;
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

pub type CompDesugaredFile ['m: Region] = struct {
  module_id: ModuleID 'm,
  mod_impls: Vec 'm (IrImpl 'm),
  mod_flags: Vec 'm (String 'm),
  file: IrFile 'm
}

fn comp_parse_and_desugar_file ['m: Region, 's: Region](
  mod_reg: RegionHandle 'm,
  filename: String 's,
  is_base: bool
) -> Result (CompDesugaredFile 'm) (String 'm) {
  let pf = (parser_ffi::parse_file (mod_reg, filename))?;

  let mod_impls = Vec::mk ['m, IrImpl 'm] mod_reg;
  let imn = pf.file_impls.size ();
  let imi = 0;
  for imi < imn {
    let rel = pf.file_impls.get imi;
    mod_impls.push (struct { relative_filename = rel });
    imi <- imi + 1;
  }

  let mod_flags = Vec::mk mod_reg;
  let fln = pf.file_flags.size ();
  let fli = 0;
  for fli < fln {
    let fl = pf.file_flags.get fli;
    mod_flags.push (String::from_view (mod_reg, fl.value));
    fli <- fli + 1;
  }

  let file_imports = Vec::mk ['m, IrImport 'm] mod_reg;
  let in_n = pf.file_imports.size ();
  let ii = 0;
  for ii < in_n {
    let mid = pf.file_imports.get ii;
    file_imports.push (struct { module_id = mid });
    ii <- ii + 1;
  }

  let decls = Vec::mk mod_reg;
  let dn = pf.decls.size ();
  let di = 0;
  for di < dn {
    let d = pf.decls.get di;
    let is_trait = match d.data { trait_decl _ => true, _ => false };
    if is_trait {
      decls.push (comp_desugar_trait_decl (mod_reg, &d));
    } else {
      decls.push d;
    }
    di <- di + 1;
  }

  let trait_impls = Vec::mk mod_reg;
  let tin = pf.trait_impls.size ();
  let tii = 0;
  for tii < tin {
    let ti = pf.trait_impls.get tii;
    let new_methods = Vec::mk mod_reg;
    let mn = ti.methods.size ();
    let mi = 0;
    for mi < mn {
      let m = ti.methods.get mi;
      new_methods.push (comp_substitute_self_in_function (mod_reg, &m, &(ti.type_name)));
      mi <- mi + 1;
    }
    ti.methods <- new_methods;
    trait_impls.push ti;
    tii <- tii + 1;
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
  cache: Map 's (String 's) (CompSourceFileQuery 's)
}

impl ['s: Region] CompQuerier 's {
  fn mk(reg: RegionHandle 's, finder: CompModuleFinder 's) -> CompQuerier 's {
    let q: CompQuerier 's = struct {
      reg = reg,
      finder = finder,
      cache = Map::mk ['s, String 's, CompSourceFileQuery 's] reg
    };
    q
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
      sb.append "could not find module ";
      sb.append module_id.name;
      return Result::err (sb.freeze ());
    }

    let base_q = (comp_query_source_file (self.reg, base_fn.value))?;
    let all_decls = Vec::mk ['s, IrDecl 's] self.reg;
    let bn = base_q.decls.size ();
    let bi = 0;
    for bi < bn {
      let d = base_q.decls.get bi;
      d.pos.filename <- String::from_view (self.reg, module_id.name);
      all_decls.push d;
      bi <- bi + 1;
    }

    let in_n = base_q.file_impls.size ();
    let ii = 0;
    for ii < in_n {
      let rel = base_q.file_impls.get ii;
      let impl_fn = self.finder.impl_source_filename (self.reg, &base_fn, &rel);
      match comp_query_source_file (self.reg, impl_fn.value) {
        ok iq => {
          let idn = iq.decls.size ();
          let idi = 0;
          for idi < idn {
            let d = iq.decls.get idi;
            d.pos.filename <- String::from_view (self.reg, module_id.name);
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
