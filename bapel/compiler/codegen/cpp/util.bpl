implements bapel.compiler.codegen.cpp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}

fn rfind_colon_colon(s: String) -> i64 {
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

fn is_anonymous_type_id(id: String) -> bool {
  id.starts_with "anonymous::__anonym_"
}

fn is_operator(v: String) -> bool {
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

fn is_cpp_statement(term: &IrTerm) -> bool {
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
    _ => false
  }
}

scope ['m: Region] {
fn to_header_path(reg: RegionHandle 'm, module_id: &ModuleID) -> String 'm {
  let sb = StringBuilder.mk reg;
  sb.append (replace_dots (reg, module_id.name, "/"));
  sb.append ".h";
  sb.freeze ()
}

fn mod_cpp_ns(reg: RegionHandle 'm, mod_id: String) -> String 'm {
  replace_dots (reg, mod_id, "_")
}

fn anonymous_hash_suffix(id: String 'm) -> String 'm {
  id.substr (20, id.size () - 20)
}

fn replace_dots(reg: RegionHandle 'm, s: String, repl: String) -> String 'm {
  let sb = StringBuilder.mk reg;
  for i in Range.mk (0, s.size ()) {
    if s.at i == '.' {
      sb.append repl;
    } else {
      sb.append (s.substr (i, 1));
    }
  }
  sb.freeze ()
}

fn inherent_cpp_name(reg: RegionHandle 'm, mod_id: String, bapel_name: String) -> String 'm {
  subns_cpp_name (reg, mod_id, "inherents", bapel_name)
}

fn trait_cpp_name(reg: RegionHandle 'm, mod_id: String, bapel_name: String) -> String 'm {
  subns_cpp_name (reg, mod_id, "traits", bapel_name)
}

fn subns_cpp_name(reg: RegionHandle 'm, mod_id: String, subns: String, bapel_name: String) -> String 'm {
  let pos = rfind_colon_colon bapel_name;
  let res = StringBuilder.mk reg;
  if !(mod_id.empty ()) {
    res.append "modules::";
    res.append (mod_cpp_ns (reg, mod_id));
    res.append "::";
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
}

scope ['m: Region, 'r: Region] {
impl CppPrinter 'm 'r {
fn write_module_qualified(self: &Self, mod_id: String, is_internal: bool, cid: String) -> () {
  self.write "::modules::";
  self.write (mod_cpp_ns (self.mod_reg, mod_id));
  if is_internal {
    self.write "::internal::";
  } else {
    self.write "::";
  }
  if cid.starts_with "::" {
    self.write (cid.substr (2, cid.size () - 2));
  } else {
    self.write cid;
  }
}
}
}
