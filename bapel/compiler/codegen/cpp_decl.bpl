implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

fn open_namespace ['m: Region](p: &CppPrinter 'm, id_sv: StringView) -> (bool, stl::string) {
  let id: stl::string = stl::string::from_view id_sv;
  let sep: stl::string = stl::string::from_view "::";
  let pos: i64 = id.rfind (&sep);
  if pos < 0 {
    return (false, id);
  }
  let ns: stl::string = id.substr (0, pos);
  let base_id: stl::string = id.substr (pos + 2, id.size () - (pos + 2));
  p.write "namespace ";
  p.write_str (&ns);
  p.write " { ";
  (true, base_id)
}

fn close_namespace ['m: Region](p: &CppPrinter 'm, opened: bool) -> () {
  if opened {
    p.write " }";
  }
  ()
}

fn is_mode_public(mode: &PrinterMode) -> bool {
  match *mode {
    mode_public_header _ => true,
    _ => false
  }
}

fn is_mode_private(mode: &PrinterMode) -> bool {
  match *mode {
    mode_private_header _ => true,
    _ => false
  }
}

fn is_mode_source(mode: &PrinterMode) -> bool {
  match *mode {
    mode_source _ => true,
    _ => false
  }
}

fn non_region_lambda_vars ['m: Region](reg: RegionHandle 'm, typ: &IrType 'm) -> Vec 'm stl::string {
  let out: Vec 'm stl::string = Vec::mk ['m, stl::string] reg;
  let cur: IrType 'm = *typ;
  let running: bool = true;
  for running {
    match cur.data {
      lambda_t l => {
        if !(l.kind.is_region_kind ()) {
          out.push (stl::string::from_view (l.var.view ()));
          ()
        }
        cur <- *(l.body.as_raw ());
      },
      _ => { running <- false; }
    }
  }
  out
}

pub fn print_alias_decl ['m: Region](p: &CppPrinter 'm, id: &stl::string, typ: &IrType 'm, tvars: &Vec 'm stl::string) -> () {
  match typ.data {
    lambda_t _ => {
      let lvars: Vec 'm stl::string = non_region_lambda_vars (p.mod_reg, typ);
      let n: i64 = lvars.size ();
      if n > 0 {
        p.write "template <";
        let i: i64 = 0;
        for i < n {
          if i > 0 { p.write ", "; }
          p.write "typename ";
          let tv: stl::string = lvars.get i;
          p.write_str (&tv);
          i <- i + 1;
        }
        p.write "> ";
      }
      let body: IrType 'm = typ.lambda_body ();
      print_alias_decl (p, id, &body, &lvars);
    },
    mu_t m => {
      let self_name: stl::string = stl::string::from_view "::";
      let cid: stl::string = p.to_id id;
      self_name.append (cid.view ());
      let tn: i64 = tvars.size ();
      if tn > 0 {
        self_name.append "<";
        let ti: i64 = 0;
        for ti < tn {
          if ti > 0 { self_name.append ", "; }
          let tv: stl::string = tvars.get ti;
          self_name.append (tv.view ());
          ti <- ti + 1;
        }
        self_name.append ">";
      }
      let cur_map: Map 'm stl::string stl::string = p.mu_self_names;
      let mv: stl::string = stl::string::from_view (m.var.view ());
      let prev: Optional stl::string = cur_map.get (&mv);
      cur_map.insert (mv, self_name);
      print_alias_decl (p, id, m.body.as_raw (), tvars);
      if prev.has_value () {
        cur_map.insert (mv, prev.get_value ());
        ()
      } else {
        cur_map.remove (&mv);
        ()
      }
    },
    name_t _ => {
      p.write "using ";
      p.write_str id;
      p.write " = ";
      print_type (p, typ);
    },
    struct_t fields => {
      p.write "struct ";
      p.write_str id;
      p.write " {\n";
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        print_type (p, f.typ.as_raw ());
        p.write " ";
        p.write (f.id.view ());
        p.write ";\n";
        i <- i + 1;
      }
      p.write "}";
    },
    tuple_t _ => {
      p.write "struct ";
      p.write_str id;
      p.write " : ";
      let old_pos: Position = p.position;
      p.position <- variant { Position bind_position = () };
      print_type (p, typ);
      p.write " { ";
      p.write_str id;
      p.write "(const ";
      print_type (p, typ);
      p.write "& arg) : ";
      print_type (p, typ);
      p.write "(arg) {}}";
      p.position <- old_pos;
    },
    variant_t tags => {
      p.write "BAPEL_VARIANT(";
      p.write_str id;
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        p.write ", (";
        let tag_s: stl::string = stl::string::from_view (tag.id.view ());
        let tid: stl::string = p.to_id (&tag_s);
        p.write_str (&tid);
        p.write ", (";
        let old_pos: Position = p.position;
        p.position <- variant { Position bind_position = () };
        print_type (p, tag.typ.as_raw ());
        p.position <- old_pos;
        p.write "))";
        i <- i + 1;
      }
      p.write ")";
    },
    _ => ()
  }
}

pub fn print_trait_decl ['m: Region](p: &CppPrinter 'm, d: &IrDecl 'm) -> () {
  match d.data {
    trait_decl td => {
      let td_id_s: stl::string = stl::string::from_view (td.id.view ());
      let tname_r: String 'm = trait_cpp_name (p.mod_reg, &td_id_s);
      let ns_res: (bool, stl::string) = open_namespace (p, tname_r.view ());
      let base_id: stl::string = ns_res.1;
      p.write "template <typename Self";
      let tps: Vec 'm (TypeParam 'm (IrType 'm)) = td.type_params;
      let n: i64 = tps.size ();
      let i: i64 = 0;
      for i < n {
        let tp: TypeParam 'm (IrType 'm) = tps.get i;
        p.write ", typename ";
        p.write (tp.var.view ());
        i <- i + 1;
      }
      p.write ">\nstruct ";
      p.write_str (&base_id);
      p.write ";\n";
      close_namespace (p, ns_res.0);
    },
    _ => ()
  }
}

pub fn print_decl ['m: Region](p: &CppPrinter 'm, d: &IrDecl 'm) -> () {
  let m: PrinterMode = p.mode;
  if is_mode_source (&m) { return (); }
  if is_mode_public (&m) && !(d.export_flag) { return (); }
  if is_mode_private (&m) && d.export_flag { return (); }

  match d.data {
    trait_decl _ => {
      print_trait_decl (p, d);
    },
    name_decl _ => (),
    alias_decl ad => {
      let ns_res: (bool, stl::string) = open_namespace (p, ad.id.view ());
      let base_id: stl::string = ns_res.1;
      match ad.typ.data {
        lambda_t _ => {
          let tvars: Vec 'm stl::string = non_region_lambda_vars (p.mod_reg, &(ad.typ));
          let n: i64 = tvars.size ();
          if n > 0 {
            p.write "template <";
            let i: i64 = 0;
            for i < n {
              if i > 0 { p.write ", "; }
              p.write "typename ";
              let tv: stl::string = tvars.get i;
              p.write_str (&tv);
              i <- i + 1;
            }
            p.write "> ";
          }
          p.write "struct ";
          p.write_str (&base_id);
        },
        _ => {
          p.write "struct ";
          p.write_str (&base_id);
        }
      }
      p.write ";\n";
      close_namespace (p, ns_res.0);
    },
    term_decl td => {
      let td_id_s: stl::string = stl::string::from_view (td.id.view ());
      if p.has_function (&td_id_s) { return (); }
      let typ: IrType 'm = td.typ;
      match typ.data {
        forall_t _ => {
          let ns_res: (bool, stl::string) = open_namespace (p, td.id.view ());
          let base_id: stl::string = ns_res.1;
          let tvars: Vec 'm (TypeParam 'm (IrType 'm)) = typ.forall_type_params p.mod_reg;
          print_template_params (p, &tvars, false);
          let inner_decl: IrDecl 'm = IrDecl::new_term (String::from_view (p.mod_reg, base_id.view ()), typ.forall_body (), d.export_flag, d.pos);
          print_decl (p, &inner_decl);
          close_namespace (p, ns_res.0);
        },
        fun_t fn_t => {
          let ns_res: (bool, stl::string) = open_namespace (p, td.id.view ());
          let base_id: stl::string = ns_res.1;
          let old_pos: Position = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, fn_t.ret.as_raw ());
          p.position <- old_pos;
          p.write " ";
          p.write_str (&base_id);
          p.write "(";
          print_type (p, fn_t.arg.as_raw ());
          p.write ");";
          close_namespace (p, ns_res.0);
        },
        app_t _ => {
          let ns_res: (bool, stl::string) = open_namespace (p, td.id.view ());
          let base_id: stl::string = ns_res.1;
          let old_pos: Position = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, &typ);
          p.write " ";
          p.write_str (&base_id);
          p.position <- old_pos;
          close_namespace (p, ns_res.0);
        },
        array_t _ => {
          let ns_res: (bool, stl::string) = open_namespace (p, td.id.view ());
          let base_id: stl::string = ns_res.1;
          let old_pos: Position = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, &typ);
          p.write " ";
          p.write_str (&base_id);
          p.position <- old_pos;
          close_namespace (p, ns_res.0);
        },
        exist_var_t _ => {
          let ns_res: (bool, stl::string) = open_namespace (p, td.id.view ());
          let base_id: stl::string = ns_res.1;
          let old_pos: Position = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, &typ);
          p.write " ";
          p.write_str (&base_id);
          p.position <- old_pos;
          close_namespace (p, ns_res.0);
        },
        name_t _ => {
          let ns_res: (bool, stl::string) = open_namespace (p, td.id.view ());
          let base_id: stl::string = ns_res.1;
          let old_pos: Position = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, &typ);
          p.write " ";
          p.write_str (&base_id);
          p.position <- old_pos;
          close_namespace (p, ns_res.0);
        },
        tuple_t _ => {
          let ns_res: (bool, stl::string) = open_namespace (p, td.id.view ());
          let base_id: stl::string = ns_res.1;
          let old_pos: Position = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, &typ);
          p.write " ";
          p.write_str (&base_id);
          p.position <- old_pos;
          close_namespace (p, ns_res.0);
        },
        var_t _ => {
          let ns_res: (bool, stl::string) = open_namespace (p, td.id.view ());
          let base_id: stl::string = ns_res.1;
          let old_pos: Position = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, &typ);
          p.write " ";
          p.write_str (&base_id);
          p.position <- old_pos;
          close_namespace (p, ns_res.0);
        },
        _ => ()
      }
    },
    impl_decl _ => ()
  }
  ()
}

pub fn print_type_def ['m: Region](p: &CppPrinter 'm, d: &IrDecl 'm) -> () {
  let m: PrinterMode = p.mode;
  if is_mode_source (&m) { return (); }
  if is_mode_public (&m) && !(d.export_flag) { return (); }
  if is_mode_private (&m) && d.export_flag { return (); }

  match d.data {
    name_decl nd => {
      let nt: IrType 'm = IrType::new_name (String::from_view (p.mod_reg, nd.id.view ()));
      print_type (p, &nt);
      p.write ";\n";
    },
    alias_decl ad => {
      let is_anonym: bool = ad.id.starts_with "__anonym_";
      if is_anonym {
        p.write "#ifndef ";
        p.write (ad.id.view ());
        p.write "_DEFINED\n#define ";
        p.write (ad.id.view ());
        p.write "_DEFINED\n";
      }
      let ns_res: (bool, stl::string) = open_namespace (p, ad.id.view ());
      let base_id: stl::string = ns_res.1;
      let empty_tvars: Vec 'm stl::string = Vec::mk ['m, stl::string] p.mod_reg;
      print_alias_decl (p, &base_id, &(ad.typ), &empty_tvars);
      p.write ";\n";
      close_namespace (p, ns_res.0);
      if is_anonym {
        p.write "#endif\n";
      }
      ()
    },
    _ => ()
  }
}

pub fn print_function_signature ['m: Region](p: &CppPrinter 'm, f: &IrFunction 'm) -> () {
  let ns_res: (bool, stl::string) = open_namespace (p, f.id.view ());
  let base_id: stl::string = ns_res.1;
  let tps: Vec 'm (TypeParam 'm (IrType 'm)) = f.type_params;
  print_template_params (p, &tps, false);
  let old_pos: Position = p.position;
  p.position <- variant { Position bind_position = () };
  print_type (p, &(f.ret_type));
  p.position <- old_pos;
  p.write " ";
  p.write_str (&base_id);
  p.write "(";
  let args: Vec 'm (FunctionArg 'm) = f.args;
  let n: i64 = args.size ();
  let i: i64 = 0;
  for i < n {
    if i > 0 { p.write ", "; }
    let a: FunctionArg 'm = args.get i;
    print_type (p, &(a.typ));
    p.write " ";
    p.write (a.id.view ());
    i <- i + 1;
  }
  p.write ");\n";
  close_namespace (p, ns_res.0);
}

fn is_unit_type ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    tuple_t elems => elems.size () == 0,
    _ => false
  }
}

fn print_function_body ['m: Region](p: &CppPrinter 'm, body: &IrTerm 'm, ret_type: &IrType 'm) -> () {
  let hoisted: IrTerm 'm = hoist_function_body (p.mod_reg, body);
  let old_last: bool = p.last_term;
  p.last_term <- true;
  if is_unit_type ret_type {
    match hoisted.data {
      block terms => {
        p.write "{\n";
        let n: i64 = terms.size ();
        let i: i64 = 0;
        let needs_unit_ret: bool = n == 0;
        for i < n {
          let t: IrTerm 'm = terms.get i;
          if i + 1 == n {
            print_term (p, &t);
            p.write ";\n";
            if is_cpp_statement (&t) {
              needs_unit_ret <- true;
            }
          } else {
            p.last_term <- false;
            print_term (p, &t);
            p.write ";\n";
            p.last_term <- true;
          }
          i <- i + 1;
        }
        if needs_unit_ret {
          p.write "return std::monostate();\n";
        }
        p.write "}\n";
        p.last_term <- old_last;
        return ();
      },
      _ => ()
    }
  }
  print_term (p, &hoisted);
  p.last_term <- old_last;
  ()
}

pub fn print_function_full ['m: Region](p: &CppPrinter 'm, f: &IrFunction 'm) -> () {
  let ns_res: (bool, stl::string) = open_namespace (p, f.id.view ());
  let base_id: stl::string = ns_res.1;
  let tps: Vec 'm (TypeParam 'm (IrType 'm)) = f.type_params;
  print_template_params (p, &tps, true);
  let old_pos: Position = p.position;
  p.position <- variant { Position bind_position = () };
  print_type (p, &(f.ret_type));
  p.position <- old_pos;
  p.write " ";
  p.write_str (&base_id);
  p.write "(";
  let args: Vec 'm (FunctionArg 'm) = f.args;
  let n: i64 = args.size ();
  let i: i64 = 0;
  for i < n {
    if i > 0 { p.write ", "; }
    let a: FunctionArg 'm = args.get i;
    print_type (p, &(a.typ));
    p.write " ";
    p.write (a.id.view ());
    i <- i + 1;
  }
  p.write ")\n";
  print_function_body (p, &(f.body), &(f.ret_type));
  p.write "\n";
  close_namespace (p, ns_res.0);
}

fn print_impl_methods ['m: Region](p: &CppPrinter 'm, methods: &Vec 'm (IrFunction 'm)) -> () {
  let mn: i64 = methods.size ();
  let mi: i64 = 0;
  for mi < mn {
    let m: IrFunction 'm = methods.get mi;
    let mtps: Vec 'm (TypeParam 'm (IrType 'm)) = m.type_params;
    print_template_params (p, &mtps, false);
    p.write "  static inline ";
    let old_pos: Position = p.position;
    p.position <- variant { Position bind_position = () };
    print_type (p, &(m.ret_type));
    p.position <- old_pos;
    p.write " ";
    p.write (m.id.view ());
    p.write "(";
    let margs: Vec 'm (FunctionArg 'm) = m.args;
    let an: i64 = margs.size ();
    let ai: i64 = 0;
    for ai < an {
      if ai > 0 { p.write ", "; }
      let a: FunctionArg 'm = margs.get ai;
      print_type (p, &(a.typ));
      p.write " ";
      p.write (a.id.view ());
      ai <- ai + 1;
    }
    p.write ") ";
    print_function_body (p, &(m.body), &(m.ret_type));
    p.write "\n";
    mi <- mi + 1;
  }
  ()
}

pub fn print_trait_impl ['m: Region](p: &CppPrinter 'm, ti: &IrTraitImpl 'm) -> () {
  let exported: bool = false;
  let base_name: stl::string = stl::string::from_view (ti.type_name.base_name ());
  if !(base_name.empty ()) {
    let opt_d: Optional (IrDecl 'm) = p.find_decl (&base_name);
    if opt_d.has_value () {
      let d: IrDecl 'm = opt_d.get_value ();
      exported <- d.export_flag;
    }
  }

  let m: PrinterMode = p.mode;
  if is_mode_source (&m) { return (); }
  if is_mode_public (&m) && !exported { return (); }
  if is_mode_private (&m) && exported { return (); }

  let tps_raw: Vec 'm (TypeParam 'm (IrType 'm)) = ti.type_params;
  let tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] p.mod_reg;
  let raw_n: i64 = tps_raw.size ();
  let ri: i64 = 0;
  for ri < raw_n {
    let tp: TypeParam 'm (IrType 'm) = tps_raw.get ri;
    if !(tp.kind.is_region_kind ()) {
      tps.push tp;
      ()
    }
    ri <- ri + 1;
  }
  let tn: i64 = tps.size ();
  let methods: Vec 'm (IrFunction 'm) = ti.methods;

  match ti.case_val {
    inherent_impl _ => {
      let inh_r: String 'm = inherent_cpp_name (p.mod_reg, &base_name);
      let ns_res: (bool, stl::string) = open_namespace (p, inh_r.view ());
      let base_id: stl::string = ns_res.1;
      if tn > 0 {
        p.write "template <";
        let i: i64 = 0;
        for i < tn {
          if i > 0 { p.write ", "; }
          let tp: TypeParam 'm (IrType 'm) = tps.get i;
          p.write "typename ";
          p.write (tp.var.view ());
          i <- i + 1;
        }
        p.write ">\n";
      }
      p.write "struct ";
      p.write_str (&base_id);
      p.write " {\n  ";
      p.write_str (&base_id);
      p.write "() = delete;\n";
      print_impl_methods (p, &methods);
      p.write "};\n";
      close_namespace (p, ns_res.0);
    },
    trait_impl _ => {
      let trait_name: stl::string = stl::string::from_view (ti.trait_type.base_name ());
      let tcpp_r: String 'm = trait_cpp_name (p.mod_reg, &trait_name);
      let ns_res: (bool, stl::string) = open_namespace (p, tcpp_r.view ());
      let base_id: stl::string = ns_res.1;
      if tn > 0 {
        p.write "template <";
        let i: i64 = 0;
        for i < tn {
          if i > 0 { p.write ", "; }
          let tp: TypeParam 'm (IrType 'm) = tps.get i;
          p.write "typename ";
          p.write (tp.var.view ());
          i <- i + 1;
        }
        p.write ">\n";
      } else {
        p.write "template <>\n";
      }
      p.write "struct ";
      p.write_str (&base_id);
      p.write "<";
      let old_pos: Position = p.position;
      p.position <- variant { Position bind_position = () };
      print_type (p, &(ti.type_name));
      let targs: Vec 'm (IrType 'm) = ti.trait_type.app_args p.mod_reg;
      let an: i64 = targs.size ();
      let ai: i64 = 0;
      for ai < an {
        p.write ", ";
        let a: IrType 'm = targs.get ai;
        print_type (p, &a);
        ai <- ai + 1;
      }
      p.position <- old_pos;
      p.write "> {\n";
      print_impl_methods (p, &methods);
      p.write "};\n";
      close_namespace (p, ns_res.0);
    }
  }
  ()
}

pub fn print_module_top ['m: Region](p: &CppPrinter 'm) -> () {
  let mod_ref: &IrTypedModule 'm = p.mod;
  match p.mode {
    mode_public_header _ => {
      p.write "#pragma once\n\n#include <array>\n#include <cstdlib>\n#include <cmath>\n#include <functional>\n#include <optional>\n#include <string>\n#include <tuple>\n#include <variant>\n#include <vector>\n\n#include \"bapel/core_variant.h\"\n\n";
    },
    mode_private_header _ => {
      p.write "#pragma once\n\n#include \"";
      let h_path: String 'm = to_header_path (p.mod_reg, &(mod_ref.module_id));
      p.write (h_path.view ());
      p.write "\"\n\n";
    },
    mode_source _ => {
      p.write "\n#include \"";
      let h_path: String 'm = to_header_path (p.mod_reg, &(mod_ref.module_id));
      let priv_prefix: String 'm = if h_path.ends_with ".h" { h_path.substr (0, h_path.size () - 2) } else { h_path };
      p.write (priv_prefix.view ());
      p.write "_private.h";
      p.write "\"\n\n";
    }
  }
  ()
}

pub fn print_imports ['m: Region](p: &CppPrinter 'm) -> () {
  let m: PrinterMode = p.mode;
  if is_mode_public (&m) || is_mode_source (&m) {
    let mod_ref: &IrTypedModule 'm = p.mod;
    let imps: Vec 'm (IrResolvedImport 'm) = mod_ref.mod_imports;
    p.write "\n";
    let n: i64 = imps.size ();
    let i: i64 = 0;
    for i < n {
      let imp: IrResolvedImport 'm = imps.get i;
      p.write "#include \"";
      let hp: String 'm = to_header_path (p.mod_reg, &(imp.module_id));
      p.write (hp.view ());
      p.write "\"\n";
      i <- i + 1;
    }
    p.write "\n";
  }
  ()
}

pub fn print_impls ['m: Region](p: &CppPrinter 'm) -> () {
  let m: PrinterMode = p.mode;
  if !is_mode_public (&m) { return (); }
  let mod_ref: &IrTypedModule 'm = p.mod;
  let mod_impls: Vec 'm IrImpl = mod_ref.mod_impls;
  let dot_h: stl::string = stl::string::from_view ".h";
  p.write "\n";
  let n: i64 = mod_impls.size ();
  let i: i64 = 0;
  for i < n {
    let imp: IrImpl = mod_impls.get i;
    let fn_str: stl::string = imp.relative_filename.value;
    if fn_str.ends_with (&dot_h) {
      p.write "#include \"";
      p.write_str (&fn_str);
      p.write "\"\n";
    }
    i <- i + 1;
  }
  p.write "\n";
}

pub fn print_decls ['m: Region](p: &CppPrinter 'm, decls: &Vec 'm (IrDecl 'm)) -> () {
  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    match d.data {
      alias_decl ad => {
        if ad.typ.is_mu_alias () {
          print_decl (p, &d);
        }
      },
      _ => ()
    }
    i <- i + 1;
  }
  let j: i64 = 0;
  for j < n {
    let d: IrDecl 'm = decls.get j;
    match d.data {
      alias_decl _ => print_type_def (p, &d),
      _ => print_decl (p, &d)
    }
    j <- j + 1;
  }
  ()
}

fn has_non_region_type_params ['m: Region](tps: &Vec 'm (TypeParam 'm (IrType 'm))) -> bool {
  let n: i64 = tps.size ();
  let i: i64 = 0;
  for i < n {
    let tp: TypeParam 'm (IrType 'm) = tps.get i;
    if !(tp.kind.is_region_kind ()) {
      return true;
    }
    i <- i + 1;
  }
  false
}

pub fn print_module_content ['m: Region](p: &CppPrinter 'm) -> () {
  let mod_ref: &IrTypedModule 'm = p.mod;
  print_module_top p;
  print_impls p;
  print_imports p;

  let decls: Vec 'm (IrDecl 'm) = mod_ref.decls;
  print_decls (p, &decls);

  let m: PrinterMode = p.mode;
  let fns: Vec 'm (IrFunction 'm) = mod_ref.functions;
  let fn_len: i64 = fns.size ();

  if is_mode_public (&m) || is_mode_private (&m) {
    let i: i64 = 0;
    for i < fn_len {
      let f: IrFunction 'm = fns.get i;
      let is_pub: bool = f.export_flag;
      if (is_mode_public (&m) && is_pub) || (is_mode_private (&m) && !is_pub) {
        print_function_signature (p, &f);
      }
      i <- i + 1;
    }
    let j: i64 = 0;
    for j < fn_len {
      let f: IrFunction 'm = fns.get j;
      let is_pub: bool = f.export_flag;
      let f_tps: Vec 'm (TypeParam 'm (IrType 'm)) = f.type_params;
      let is_template: bool = has_non_region_type_params (&f_tps);
      if is_template && ((is_mode_public (&m) && is_pub) || (is_mode_private (&m) && !is_pub)) {
        print_function_full (p, &f);
      }
      j <- j + 1;
    }
  } else if is_mode_source (&m) {
    let i: i64 = 0;
    for i < fn_len {
      let f: IrFunction 'm = fns.get i;
      let f_tps: Vec 'm (TypeParam 'm (IrType 'm)) = f.type_params;
      if !has_non_region_type_params (&f_tps) {
        print_function_full (p, &f);
      }
      i <- i + 1;
    }
    return ();
  }

  let tis: Vec 'm (IrTraitImpl 'm) = mod_ref.trait_impls;
  let tin: i64 = tis.size ();
  let ti: i64 = 0;
  for ti < tin {
    let impl_item: IrTraitImpl 'm = tis.get ti;
    print_trait_impl (p, &impl_item);
    ti <- ti + 1;
  }
  ()
}

pub fn print_module_to_string ['m: Region](mod_reg: RegionHandle 'm, mod_in: &IrTypedModule 'm, mode: PrinterMode) -> stl::string {
  let p: CppPrinter 'm = CppPrinter::mk (mod_reg, mode, mod_in);
  print_module_content (&p);
  let sb: StringBuilder 'm = p.out;
  sb.to_string ()
}
