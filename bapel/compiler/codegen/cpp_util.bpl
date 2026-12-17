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

fn to_header_path ['m: Region](reg: RegionHandle 'm, module_id: &ModuleID 'm) -> String 'm {
  let out = StringBuilder::mk reg;
  let sv = module_id.name;
  let n = sv.size ();
  let i = 0;
  for i < n {
    let ch = sv.substr (i, 1);
    if ch == "." {
      out.append "/";
      ()
    } else {
      out.append ch;
      ()
    }
    i <- i + 1;
  }
  out.append ".h";
  out.freeze ()
}

pub fn inherent_cpp_name ['m: Region, 's: Region](reg: RegionHandle 'm, mod_id: String 'm, bapel_name: String 's) -> String 'm {
  let pos = rfind_colon_colon bapel_name;
  let res = StringBuilder::mk reg;
  if !(mod_id.empty ()) {
    res.append "modules::";
    res.append (mod_cpp_ns (reg, mod_id));
    res.append "::";
    ()
  }
  if pos < 0 {
    res.append "inherents::";
    res.append bapel_name;
    return res.freeze ();
  }
  let pfx = bapel_name.substr (0, pos);
  let name = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  res.append pfx;
  res.append "::inherents::";
  res.append name;
  res.freeze ()
}

fn trait_cpp_name ['m: Region, 's: Region](reg: RegionHandle 'm, mod_id: String 'm, bapel_name: String 's) -> String 'm {
  let pos = rfind_colon_colon bapel_name;
  let res = StringBuilder::mk reg;
  if !(mod_id.empty ()) {
    res.append "modules::";
    res.append (mod_cpp_ns (reg, mod_id));
    res.append "::";
    ()
  }
  if pos < 0 {
    res.append "traits::";
    res.append bapel_name;
    return res.freeze ();
  }
  let pfx = bapel_name.substr (0, pos);
  let name = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  res.append pfx;
  res.append "::traits::";
  res.append name;
  res.freeze ()
}

pub fn mod_cpp_ns ['m: Region](reg: RegionHandle 'm, mod_id: String 'm) -> String 'm {
  let sb = StringBuilder::mk reg;
  let n = mod_id.size ();
  let i = 0;
  for i < n {
    let c = mod_id.at i;
    if c == '.' {
      sb.append "_";
    } else {
      sb.append (mod_id.substr (i, 1));
    }
    i <- i + 1;
  }
  sb.freeze ()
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
      match fun_term.data {
        var_t v => {
          let sv = v.name;
          if sv == "ifthen" { return true; }
          if sv == "ifelse" { return true; }
          false
        },
        app_type ap => {
          let inner = ap.fun.as_raw ();
          match inner.data {
            var_t v => {
              let sv = v.name;
              if sv == "ifthen" { return true; }
              if sv == "ifelse" { return true; }
              false
            },
            _ => false
          }
        },
        _ => false
      }
    },
    _ => false
  }
}
