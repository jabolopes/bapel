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

pub fn to_header_path ['m: Region](reg: RegionHandle 'm, module_id: &ModuleID) -> String 'm {
  let out: StringBuilder 'm = StringBuilder::mk reg;
  let s: &stl::string = &(module_id.name);
  let n: i64 = s.size ();
  let i: i64 = 0;
  for i < n {
    let c: i8 = s.at i;
    if c == '.' {
      out.append "/";
      ()
    } else {
      let ch: stl::string = s.substr (i, 1);
      out.append (ch.view ());
      ()
    }
    i <- i + 1;
  }
  out.append ".h";
  out.freeze ()
}

pub fn inherent_cpp_name ['m: Region](reg: RegionHandle 'm, bapel_name: &stl::string) -> String 'm {
  let sep: stl::string = stl::string::from_view "::";
  let pos: i64 = bapel_name.rfind (&sep);
  let res: StringBuilder 'm = StringBuilder::mk reg;
  if pos < 0 {
    res.append "inherents::";
    res.append (bapel_name.view ());
    return res.freeze ();
  }
  let pfx: stl::string = bapel_name.substr (0, pos);
  let name: stl::string = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  res.append (pfx.view ());
  res.append "::inherents::";
  res.append (name.view ());
  res.freeze ()
}

pub fn trait_cpp_name ['m: Region](reg: RegionHandle 'm, bapel_name: &stl::string) -> String 'm {
  let sep: stl::string = stl::string::from_view "::";
  let pos: i64 = bapel_name.rfind (&sep);
  let res: StringBuilder 'm = StringBuilder::mk reg;
  if pos < 0 {
    res.append "traits::";
    res.append (bapel_name.view ());
    return res.freeze ();
  }
  let pfx: stl::string = bapel_name.substr (0, pos);
  let name: stl::string = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  res.append (pfx.view ());
  res.append "::traits::";
  res.append (name.view ());
  res.freeze ()
}

pub fn is_operator(id: &stl::string) -> bool {
  let v: StringView = id.view ();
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
