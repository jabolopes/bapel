implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

pub fn filter_exported_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  region tmp : Global {
    let exported_types: Set tmp (String tmp) = Set::mk [tmp, String tmp] tmp;
    exported_types.insert (String::from_view (tmp, "Ptr"));
    exported_types.insert (String::from_view (tmp, "StringView"));

    let n: i64 = decls.size ();
    let i: i64 = 0;
    for i < n {
      let d: IrDecl 'm = decls.get i;
      if d.export_flag {
        match d.data {
          name_decl nd => { exported_types.insert (String::from_view (tmp, nd.id.view ())); () },
          alias_decl ad => { exported_types.insert (String::from_view (tmp, ad.id.view ())); () },
          _ => ()
        }
      }
      i <- i + 1;
    }

    let j: i64 = 0;
    for j < n {
      let d: IrDecl 'm = decls.get j;
      let keep: bool = match d.data {
        impl_decl im => {
          let head_name: String tmp = String::from_view (tmp, im.type_name.base_name ());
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

pub fn clean_imports ['m: Region](mod_reg: RegionHandle 'm, imps: &Vec 'm IrImport) -> Vec 'm IrImport {
  let out: Vec 'm IrImport = Vec::mk ['m, IrImport] mod_reg;
  region tmp : Global {
    let seen: Map tmp stl::string bool = Map::mk [tmp, stl::string, bool] tmp;
    let n: i64 = imps.size ();
    let i: i64 = 0;
    for i < n {
      let imp: IrImport = imps.get i;
      let norm: stl::string = imp.module_id.to_filename ();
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

pub fn sort_resolved_imports ['m: Region](mod_reg: RegionHandle 'm, imps: &Vec 'm (IrResolvedImport 'm)) -> Vec 'm (IrResolvedImport 'm) {
  let res: Vec 'm (IrResolvedImport 'm) = Vec::mk ['m, IrResolvedImport 'm] mod_reg;
  let n: i64 = imps.size ();
  let ci: i64 = 0;
  for ci < n {
    res.push (imps.get ci);
    ci <- ci + 1;
  }
  let i: i64 = 1;
  for i < n {
    let key: IrResolvedImport 'm = res.get i;
    let j: i64 = i - 1;
    let done: bool = false;
    for j >= 0 && !done {
      let cur: IrResolvedImport 'm = res.get j;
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

pub fn prepare_file_decls ['m: Region](mod_reg: RegionHandle 'm, f: &IrFile 'm) -> (Optional stl::string, IrFile 'm) {
  let decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let dn: i64 = f.decls.size ();
  let di: i64 = 0;
  for di < dn {
    decls.push (f.decls.get di);
    di <- di + 1;
  }
  let fn_n: i64 = f.functions.size ();
  let fi: i64 = 0;
  for fi < fn_n {
    let fn_val: IrFunction 'm = f.functions.get fi;
    decls.push (fn_val.to_decl mod_reg);
    fi <- fi + 1;
  }
  let cleaned_imps: Vec 'm IrImport = clean_imports (mod_reg, &(f.file_imports));
  let cleaned_tis: Vec 'm (IrTraitImpl 'm) = clean_trait_impls (mod_reg, &(f.trait_impls));
  let synth_tis: Vec 'm (IrTraitImpl 'm) = comp_synthesize_variant_constructors (mod_reg, &decls, &cleaned_tis);
  let fin_res: (Optional stl::string, Vec 'm (IrDecl 'm)) = finalize_decls (mod_reg, &decls);
  if fin_res.0.has_value () {
    return (fin_res.0, *f);
  }
  let out_f: IrFile 'm = *f;
  out_f.file_imports <- cleaned_imps;
  out_f.decls <- fin_res.1;
  out_f.trait_impls <- synth_tis;
  (Optional::none [stl::string] (), out_f)
}

fn replace_all ['r: Region](reg: RegionHandle 'r, src: String 'r, from: StringView, to: StringView) -> String 'r {
  let sb: StringBuilder 'r = StringBuilder::mk reg;
  let from_len: i64 = from.size ();
  let slen: i64 = src.size ();
  let pos: i64 = 0;
  for pos < slen {
    let idx: i64 = src.find (from, pos);
    if idx < 0 {
      let rem: String 'r = src.substr (pos, slen - pos);
      sb.append (rem.view ());
      pos <- slen;
    } else {
      let chunk: String 'r = src.substr (pos, idx - pos);
      sb.append (chunk.view ());
      sb.append to;
      pos <- idx + from_len;
    }
  }
  sb.freeze ()
}

pub fn normalize_annotation_decl(raw: &stl::string) -> Optional stl::string {
  let n: i64 = raw.size ();
  let first: i64 = 0;
  for first < n && (raw.at first == ' ' || raw.at first == '\t' || raw.at first == '\r' || raw.at first == '\n') {
    first <- first + 1;
  }
  if first >= n {
    return Optional::none [stl::string] ();
  }
  region tmp : Global {
    let raw_s: String tmp = String::from_view (tmp, raw.view ());
    let s: String tmp = raw_s.substr (first, n - first);
    if s.starts_with "export " {
      let rest: String tmp = s.substr (7, s.size () - 7);
      let sb: StringBuilder tmp = StringBuilder::mk tmp;
      sb.append "pub ";
      sb.append (rest.view ());
      s <- sb.freeze ();
    }
    s <- replace_all [tmp] (tmp, s, "∗", "*");
    s <- replace_all [tmp] (tmp, s, ":: * -> * -> *", "['a, 'b]");
    s <- replace_all [tmp] (tmp, s, ":: * -> *", "['a]");
    Optional::make_optional [stl::string] (stl::string::from_view (s.view ()))
  }
}
