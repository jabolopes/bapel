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

pub fn to_header_path(module_id: &ModuleID) -> stl::string {
  let out: stl::string = stl::string::from_view "";
  let s: &stl::string = &(module_id.name);
  let n: i64 = s.size ();
  let i: i64 = 0;
  for i < n {
    let c: i8 = s.at i;
    if c == '.' {
      out.push_back '/';
    } else {
      out.push_back c;
    }
    i <- i + 1;
  }
  out.append ".h";
  out
}

pub fn inherent_cpp_name(bapel_name: &stl::string) -> stl::string {
  let sep: stl::string = stl::string::from_view "::";
  let pos: i64 = bapel_name.rfind (&sep);
  if pos < 0 {
    let res: stl::string = stl::string::from_view "inherents::";
    res.append (bapel_name.view ());
    return res;
  }
  let pfx: stl::string = bapel_name.substr (0, pos);
  let name: stl::string = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  let res: stl::string = pfx;
  res.append "::inherents::";
  res.append (name.view ());
  res
}

pub fn trait_cpp_name(bapel_name: &stl::string) -> stl::string {
  let sep: stl::string = stl::string::from_view "::";
  let pos: i64 = bapel_name.rfind (&sep);
  if pos < 0 {
    let res: stl::string = stl::string::from_view "traits::";
    res.append (bapel_name.view ());
    return res;
  }
  let pfx: stl::string = bapel_name.substr (0, pos);
  let name: stl::string = bapel_name.substr (pos + 2, bapel_name.size () - (pos + 2));
  let res: stl::string = pfx;
  res.append "::traits::";
  res.append (name.view ());
  res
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
