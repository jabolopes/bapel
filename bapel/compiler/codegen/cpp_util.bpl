implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.compiler.ir
}

pub fn rfind_colon_colon ['r: Region](s: String 'r) -> i64 {
  let n = s.size ();
  let i = n - 2;
  for i >= 0 {
    if s.substr (i, 2) == "::" {
      return i;
    }
    i <- i - 1;
  }
  0 - 1
}

fn replace_dots ['m: Region, 'r: Region](reg: RegionHandle 'm, s: String 'm, repl: String 'r) -> String 'm {
  let sb = StringBuilder::mk reg;
  let n = s.size ();
  let i = 0;
  for i < n {
    if s.at i == '.' {
      sb.append repl;
      ()
    } else {
      sb.append (s.substr (i, 1));
      ()
    }
    i <- i + 1;
  }
  sb.freeze ()
}

fn to_header_path ['m: Region](reg: RegionHandle 'm, module_id: &ModuleID 'm) -> String 'm {
  let sb = StringBuilder::mk reg;
  sb.append (replace_dots (reg, module_id.name, "/"));
  sb.append ".h";
  sb.freeze ()
}

fn subns_cpp_name ['m: Region, 's: Region, 'k: Region](reg: RegionHandle 'm, mod_id: String 'm, subns: String 'k, bapel_name: String 's) -> String 'm {
  let pos = rfind_colon_colon bapel_name;
  let res = StringBuilder::mk reg;
  if !(mod_id.empty ()) {
    res.append "modules::";
    res.append (mod_cpp_ns (reg, mod_id));
    res.append "::";
    ()
  }
  if pos < 0 {
    res.append subns;
    res.append "::";
    res.append bapel_name;
    return res.freeze ();
  }
  let pfx = bapel_name.substr (0, pos);
  let name = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  res.append pfx;
  res.append "::";
  res.append subns;
  res.append "::";
  res.append name;
  res.freeze ()
}

pub fn inherent_cpp_name ['m: Region, 's: Region](reg: RegionHandle 'm, mod_id: String 'm, bapel_name: String 's) -> String 'm {
  subns_cpp_name (reg, mod_id, "inherents", bapel_name)
}

fn trait_cpp_name ['m: Region, 's: Region](reg: RegionHandle 'm, mod_id: String 'm, bapel_name: String 's) -> String 'm {
  subns_cpp_name (reg, mod_id, "traits", bapel_name)
}

pub fn mod_cpp_ns ['m: Region](reg: RegionHandle 'm, mod_id: String 'm) -> String 'm {
  replace_dots (reg, mod_id, "_")
}

pub fn is_anonymous_type_id ['r: Region](id: String 'r) -> bool {
  id.starts_with "anonymous::__anonym_"
}

pub fn anonymous_hash_suffix ['r: Region](id: String 'r) -> String 'r {
  id.substr (20, id.size () - 20)
}

fn write_module_qualified ['m: Region](p: &CppPrinter 'm, mod_id: String 'm, is_internal: bool, cid: String 'm) -> () {
  p.write "::modules::";
  p.write (mod_cpp_ns (p.mod_reg, mod_id));
  if is_internal {
    p.write "::internal::";
  } else {
    p.write "::";
  }
  if cid.starts_with "::" {
    p.write (cid.substr (2, cid.size () - 2));
  } else {
    p.write cid;
  }
}

pub fn is_inherent_ffi_name ['m: Region](name: String 'm) -> bool {
  let idx = name.find ("::", 0);
  if idx <= 0 { return false; }
  let c = name.at 0;
  c >= 'A' && c <= 'Z'
}

fn is_operator ['r: Region](v: String 'r) -> bool {
  if v == "+" { return true; }
  if v == "-" { return true; }
  if v == "*" { return true; }
  if v == "/" { return true; }
  if v == "%" { return true; }
  if v == "==" { return true; }
  if v == "!=" { return true; }
  if v == "<" { return true; }
  if v == "<=" { return true; }
  if v == ">" { return true; }
  if v == ">=" { return true; }
  if v == "&&" { return true; }
  if v == "||" { return true; }
  if v == "!" { return true; }
  if v == "&" { return true; }
  if v == "|" { return true; }
  if v == "^" { return true; }
  if v == "~" { return true; }
  if v == "<<" { return true; }
  if v == ">>" { return true; }
  false
}

fn is_cpp_statement ['m: Region](term: &IrTerm 'm) -> bool {
  match term.data {
    assign _ => true,
    block _ => true,
    let_t _ => true,
    match_t _ => true,
    return_t _ => true,
    loop_t _ => true,
    region_t _ => true,
    break_t _ => true,
    continue_t _ => true,
    app_term at => {
      let fun_term = at.fun.as_raw ();
      let inner: &IrTerm 'm = match fun_term.data {
        app_type ap => ap.fun.as_raw (),
        _ => fun_term
      };
      match inner.data {
        var_t v => v.name == "ifthen" || v.name == "ifelse",
        _ => false
      }
    },
    _ => false
  }
}
