implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

pub type AnonymousType ['m: Region] = struct {
  name_type: IrType 'm,
  alias_decl: IrDecl 'm
}

pub fn rfind_colon_colon(s: StringView) -> i64 {
  let n: i64 = s.size ();
  let i: i64 = n - 2;
  for i >= 0 {
    if s.substr (i, 2) == "::" {
      return i;
    }
    i <- i - 1;
  }
  0 - 1
}

pub fn to_header_path ['m: Region](reg: RegionHandle 'm, module_id: &ModuleID) -> String 'm {
  let out: StringBuilder 'm = StringBuilder::mk reg;
  let sv: StringView = module_id.name.view ();
  let n: i64 = sv.size ();
  let i: i64 = 0;
  for i < n {
    let ch: StringView = sv.substr (i, 1);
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

pub fn inherent_cpp_name ['m: Region](reg: RegionHandle 'm, bapel_name: StringView) -> String 'm {
  let pos: i64 = rfind_colon_colon bapel_name;
  let res: StringBuilder 'm = StringBuilder::mk reg;
  if pos < 0 {
    res.append "inherents::";
    res.append bapel_name;
    return res.freeze ();
  }
  let pfx: StringView = bapel_name.substr (0, pos);
  let name: StringView = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  res.append pfx;
  res.append "::inherents::";
  res.append name;
  res.freeze ()
}

pub fn trait_cpp_name ['m: Region](reg: RegionHandle 'm, bapel_name: StringView) -> String 'm {
  let pos: i64 = rfind_colon_colon bapel_name;
  let res: StringBuilder 'm = StringBuilder::mk reg;
  if pos < 0 {
    res.append "traits::";
    res.append bapel_name;
    return res.freeze ();
  }
  let pfx: StringView = bapel_name.substr (0, pos);
  let name: StringView = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  res.append pfx;
  res.append "::traits::";
  res.append name;
  res.freeze ()
}

pub fn is_operator(v: StringView) -> bool {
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

pub fn is_cpp_statement ['m: Region](term: &IrTerm 'm) -> bool {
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
      let fun_term: &IrTerm 'm = at.fun.as_raw ();
      match fun_term.data {
        var_t v => {
          let sv: StringView = v.view ();
          if sv == "ifthen" { return true; }
          if sv == "ifelse" { return true; }
          false
        },
        app_type ap => {
          let inner: &IrTerm 'm = ap.fun.as_raw ();
          match inner.data {
            var_t v => {
              let sv: StringView = v.view ();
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
