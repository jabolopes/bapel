implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

pub fn filter_exported_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out = Vec::mk ['m, IrDecl 'm] mod_reg;
  region tmp : Global {
    let exported_types = Set::mk [tmp, String tmp] tmp;
    exported_types.insert (String::from_view (tmp, "Ptr"));
    exported_types.insert (String::from_view (tmp, "StringView"));

    let n = decls.size ();
    let i = 0;
    for i < n {
      let d = decls.get i;
      if d.export_flag {
        match d.data {
          name_decl nd => { exported_types.insert (String::from_view (tmp, nd.id.view ())); () },
          alias_decl ad => { exported_types.insert (String::from_view (tmp, ad.id.view ())); () },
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

pub fn clean_imports ['m: Region](mod_reg: RegionHandle 'm, imps: &Vec 'm IrImport) -> Vec 'm IrImport {
  let out = Vec::mk ['m, IrImport] mod_reg;
  region tmp : Global {
    let seen = Map::mk [tmp, stl::string, bool] tmp;
    let n = imps.size ();
    let i = 0;
    for i < n {
      let imp = imps.get i;
      let norm = imp.module_id.to_filename ();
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
  let res = Vec::mk ['m, IrResolvedImport 'm] mod_reg;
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

pub fn prepare_file_decls ['m: Region](mod_reg: RegionHandle 'm, f: &IrFile 'm) -> (Optional stl::string, IrFile 'm) {
  let decls = Vec::mk ['m, IrDecl 'm] mod_reg;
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
  let fin_res = finalize_decls (mod_reg, &decls);
  if fin_res.0.has_value () {
    return (fin_res.0, *f);
  }
  let out_f = *f;
  out_f.file_imports <- cleaned_imps;
  out_f.decls <- fin_res.1;
  out_f.trait_impls <- synth_tis;
  (Optional::none [stl::string] (), out_f)
}

fn replace_all ['r: Region](reg: RegionHandle 'r, src: String 'r, from: StringView, to: StringView) -> String 'r {
  let sb = StringBuilder::mk reg;
  let from_len = from.size ();
  let slen = src.size ();
  let pos = 0;
  for pos < slen {
    let idx = src.find (from, pos);
    if idx < 0 {
      let rem = src.substr (pos, slen - pos);
      sb.append (rem.view ());
      pos <- slen;
    } else {
      let chunk = src.substr (pos, idx - pos);
      sb.append (chunk.view ());
      sb.append to;
      pos <- idx + from_len;
    }
  }
  sb.freeze ()
}

pub fn normalize_annotation_decl(raw: &stl::string) -> Optional stl::string {
  let n = raw.size ();
  let first = 0;
  for first < n && (raw.at first == ' ' || raw.at first == '\t' || raw.at first == '\r' || raw.at first == '\n') {
    first <- first + 1;
  }
  if first >= n {
    return Optional::none [stl::string] ();
  }
  region tmp : Global {
    let raw_s = String::from_view (tmp, raw.view ());
    let s = raw_s.substr (first, n - first);
    if s.starts_with "export " {
      let rest = s.substr (7, s.size () - 7);
      let sb = StringBuilder::mk tmp;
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
