implements bapel.compiler.codegen.cpp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}

scope ['m: Region, 'o: Region] {
fn open_namespace ['s: Region](p: &CppPrinter 'm 'o, id_sv: String 's) -> (bool, String 's) {
  let pos = rfind_colon_colon id_sv;
  if pos < 0 {
    return (false, id_sv);
  }
  let ns = id_sv.substr (0, pos);
  let base_id = id_sv.substr (pos + 2, id_sv.size () - (pos + 2));
  p.write "namespace ";
  p.write ns;
  p.write " { ";
  (true, base_id)
}

fn close_namespace(p: &CppPrinter 'm 'o, opened: bool) -> () {
  if opened {
    p.write " }";
  }
  ()
}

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

fn should_emit_in_header(m: &PrinterMode, export_flag: bool) -> bool {
  (is_mode_public m && export_flag) || (is_mode_private m && !export_flag)
}

scope ['m: Region, 'o: Region] {
fn print_typename_template_header(p: &CppPrinter 'm 'o, tvars: &Vec 'm (String 'm)) -> () {
  let n = tvars.size ();
  if n > 0 {
    p.write "template <";
    let i = 0;
    for i < n {
      if i > 0 { p.write ", "; }
      p.write "typename ";
      let tv = tvars.get i;
      p.write tv;
      i <- i + 1;
    }
    p.write "> ";
  }
  ()
}

}

fn non_region_lambda_vars ['m: Region](reg: RegionHandle 'm, typ: &IrType 'm) -> Vec 'm (String 'm) {
  let out = Vec::mk reg;
  let cur = *typ;
  let running = true;
  for running {
    match cur.data {
      lambda_t l => {
        if !(l.kind.is_region_kind ()) {
          out.push l.var;
          ()
        }
        cur <- l.body.get ();
      },
      _ => { running <- false; }
    }
  }
  out
}

scope ['m: Region, 'o: Region] {
fn print_alias_decl ['s: Region](p: &CppPrinter 'm 'o, id: String 's, typ: &IrType 'm, tvars: &Vec 'm (String 'm), is_internal: bool) -> () {
  match typ.data {
    lambda_t _ => {
      let lvars = non_region_lambda_vars (p.mod_reg, typ);
      print_typename_template_header (p, &lvars);
      let body = typ.lambda_body ();
      print_alias_decl (p, id, &body, &lvars, is_internal);
    },
    mu_t m => {
      let self_name = StringBuilder::mk p.mod_reg;
      let mod_ref = p.mod;
      self_name.append "::modules::";
      self_name.append (mod_cpp_ns (p.mod_reg, mod_ref.module_id.name));
      if is_internal {
        self_name.append "::internal::";
      } else {
        self_name.append "::";
      }
      let cid = p.to_id id;
      if cid.starts_with "::" {
        self_name.append (cid.substr (2, cid.size () - 2));
      } else {
        self_name.append cid;
      }
      let tn = tvars.size ();
      if tn > 0 {
        self_name.append "<";
        let ti = 0;
        for ti < tn {
          if ti > 0 { self_name.append ", "; () }
          let tv = tvars.get ti;
          self_name.append tv;
          ti <- ti + 1;
        }
        self_name.append ">";
        ()
      }
      let cur_map = p.mu_self_names;
      let prev = cur_map.get (&(m.var));
      cur_map.insert (m.var, self_name.freeze ());
      print_alias_decl (p, id, m.body.as_raw (), tvars, is_internal);
      match prev {
        some v => {
          cur_map.insert (m.var, v);
          ()
        },
        none _ => {
          cur_map.remove (&(m.var));
          ()
        }
      }
    },
    name_t _ => {
      p.write "using ";
      p.write id;
      p.write " = ";
      print_type (p, typ);
    },
    struct_t fields => {
      p.write "struct ";
      p.write id;
      p.write " {\n";
      let n = fields.size ();
      let i = 0;
      for i < n {
        let f = fields.get i;
        print_type (p, f.typ.as_raw ());
        p.write " ";
        p.write f.id;
        p.write ";\n";
        i <- i + 1;
      }
      p.write "}";
    },
    tuple_t _ => {
      p.write "struct ";
      p.write id;
      p.write " : ";
      let old_pos = p.position;
      p.position <- variant { Position bind_position = () };
      print_type (p, typ);
      p.write " { ";
      p.write id;
      p.write "(const ";
      print_type (p, typ);
      p.write "& arg) : ";
      print_type (p, typ);
      p.write "(arg) {}}";
      p.position <- old_pos;
    },
    variant_t tags => {
      p.write "BAPEL_VARIANT(";
      p.write id;
      let n = tags.size ();
      let i = 0;
      for i < n {
        let tag = tags.get i;
        p.write ", (";
        let tid = p.to_id tag.id;
        p.write tid;
        p.write ", (";
        let old_pos = p.position;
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

fn print_trait_decl(p: &CppPrinter 'm 'o, d: &IrDecl 'm) -> () {
  match d.data {
    trait_decl td => {
      let mod_ref = p.mod;
      let tname_r = trait_cpp_name (p.mod_reg, mod_ref.module_id.name, td.id);
      let ns_res = open_namespace (p, tname_r);
      let base_id = ns_res.1;
      p.write "template <typename Self";
      let tps = td.type_params;
      let n = tps.size ();
      let i = 0;
      for i < n {
        let tp = tps.get i;
        p.write ", typename ";
        p.write tp.var;
        i <- i + 1;
      }
      p.write ">\nstruct ";
      p.write base_id;
      p.write ";\n";
      close_namespace (p, ns_res.0);
    },
    _ => ()
  }
}

fn open_module_ns(p: &CppPrinter 'm 'o, is_internal: bool) -> () {
  let mod_ref = p.mod;
  let mns = mod_cpp_ns (p.mod_reg, mod_ref.module_id.name);
  p.write "namespace modules::";
  p.write mns;
  if is_internal {
    p.write "::internal";
  }
  p.write " {\n";
}

fn close_module_ns(p: &CppPrinter 'm 'o) -> () {
  p.write "}\n";
}

fn print_module_using(p: &CppPrinter 'm 'o, id: String 'm, is_internal: bool) -> () {
  open_module_ns (p, is_internal);
  let ns_res = open_namespace (p, id);
  p.write "using ::";
  p.write id;
  p.write ";\n";
  close_namespace (p, ns_res.0);
  close_module_ns p;
}

fn print_decl(p: &CppPrinter 'm 'o, d: &IrDecl 'm) -> () {
  if d.is_extern { return (); }
  let m = p.mode;
  if !should_emit_in_header (&m, d.export_flag) { return (); }

  match d.data {
    trait_decl _ => {
      print_trait_decl (p, d);
    },
    name_decl nd => print_module_using (p, nd.id, !(d.export_flag)),
    alias_decl ad => {
      let is_anonym = is_anonymous_type_id ad.id;
      if !is_anonym { open_module_ns (p, !(d.export_flag)); }
      let ns_res = open_namespace (p, ad.id);
      let base_id = ns_res.1;
      match ad.typ.data {
        lambda_t _ => {
          let tvars = non_region_lambda_vars (p.mod_reg, &(ad.typ));
          print_typename_template_header (p, &tvars);
          p.write "struct ";
          p.write base_id;
        },
        _ => {
          p.write "struct ";
          p.write base_id;
        }
      }
      p.write ";\n";
      close_namespace (p, ns_res.0);
      if !is_anonym { close_module_ns p; }
    },
    term_decl td => {
      if p.has_function td.id { return (); }
      let typ = td.typ;
      match typ.data {
        forall_t _ => {
          let ns_res = open_namespace (p, td.id);
          let base_id = ns_res.1;
          let tvars = typ.forall_type_params p.mod_reg;
          print_template_params (p, &tvars, false);
          let inner_decl = IrDecl::new_term (String::from_view (p.mod_reg, base_id), typ.forall_body (), d.export_flag, d.pos);
          print_decl (p, &inner_decl);
          close_namespace (p, ns_res.0);
        },
        fun_t fn_t => {
          let ns_res = open_namespace (p, td.id);
          let base_id = ns_res.1;
          let old_pos = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, fn_t.ret.as_raw ());
          p.position <- old_pos;
          p.write " ";
          p.write base_id;
          p.write "(";
          print_type (p, fn_t.arg.as_raw ());
          p.write ");";
          close_namespace (p, ns_res.0);
        },
        _ => {
          let ns_res = open_namespace (p, td.id);
          let base_id = ns_res.1;
          let old_pos = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, &typ);
          p.write " ";
          p.write base_id;
          p.position <- old_pos;
          close_namespace (p, ns_res.0);
        }
      }
    },
    impl_decl _ => ()
  }
  ()
}

fn print_type_def(p: &CppPrinter 'm 'o, d: &IrDecl 'm) -> () {
  if d.is_extern { return (); }
  let m = p.mode;
  if !should_emit_in_header (&m, d.export_flag) { return (); }

  match d.data {
    alias_decl ad => {
      let is_anonym = is_anonymous_type_id ad.id;
      if is_anonym {
        let hash_suffix = anonymous_hash_suffix ad.id;
        p.write "#ifndef BAPEL_ANONYMOUS_";
        p.write hash_suffix;
        p.write "\n#define BAPEL_ANONYMOUS_";
        p.write hash_suffix;
        p.write "\n";
      } else {
        open_module_ns (p, !(d.export_flag));
      }
      let ns_res = open_namespace (p, ad.id);
      let base_id = ns_res.1;
      let empty_tvars = Vec::mk p.mod_reg;
      print_alias_decl (p, base_id, &(ad.typ), &empty_tvars, !(d.export_flag));
      p.write ";\n";
      close_namespace (p, ns_res.0);
      if is_anonym {
        p.write "\n#endif\n";
      } else {
        close_module_ns p;
      }
      ()
    },
    _ => ()
  }
}

fn print_function_signature(p: &CppPrinter 'm 'o, f: &IrFunction 'm) -> () {
  let is_main = f.id == "main";
  if !is_main { open_module_ns (p, !(f.export_flag)); }
  let ns_res = open_namespace (p, f.id);
  let base_id = ns_res.1;
  let tps = f.type_params;
  print_template_params (p, &tps, false);
  let old_pos = p.position;
  p.position <- variant { Position bind_position = () };
  print_type (p, &(f.ret_type));
  p.position <- old_pos;
  p.write " ";
  p.write base_id;
  p.write "(";
  let args = f.args;
  let n = args.size ();
  let i = 0;
  for i < n {
    if i > 0 { p.write ", "; }
    let a = args.get i;
    print_type (p, &(a.typ));
    p.write " ";
    p.write a.id;
    i <- i + 1;
  }
  p.write ");\n";
  close_namespace (p, ns_res.0);
  if !is_main { close_module_ns p; }
}

}

fn is_unit_type ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    tuple_t elems => elems.size () == 0,
    _ => false
  }
}

fn print_function_body ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, body: &IrTerm 'm, ret_type: &IrType 'm) -> () {
  let hoisted = hoist_function_body (p.mod_reg, body);
  let old_last = p.last_term;
  p.last_term <- true;
  if is_unit_type ret_type {
    match hoisted.data {
      block terms => {
        p.write "{\n";
        let n = terms.size ();
        let i = 0;
        let needs_unit_ret = n == 0;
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

fn print_function_full ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, f: &IrFunction 'm) -> () {
  let is_main = f.id == "main";
  if !is_main { open_module_ns (p, !(f.export_flag)); }
  let ns_res = open_namespace (p, f.id);
  let base_id = ns_res.1;
  let tps = f.type_params;
  print_template_params (p, &tps, true);
  let old_pos = p.position;
  p.position <- variant { Position bind_position = () };
  print_type (p, &(f.ret_type));
  p.position <- old_pos;
  p.write " ";
  p.write base_id;
  p.write "(";
  let args = f.args;
  let n = args.size ();
  let i = 0;
  for i < n {
    if i > 0 { p.write ", "; }
    let a = args.get i;
    print_type (p, &(a.typ));
    p.write " ";
    p.write a.id;
    i <- i + 1;
  }
  p.write ")\n";
  print_function_body (p, &(f.body), &(f.ret_type));
  p.write "\n";
  close_namespace (p, ns_res.0);
  if !is_main { close_module_ns p; }
}

fn non_region_type_vars ['m: Region](reg: RegionHandle 'm, tps_raw: &Vec 'm (TypeParam 'm (IrType 'm))) -> Vec 'm (String 'm) {
  let tvars = Vec::mk reg;
  let raw_n = tps_raw.size ();
  let ri = 0;
  for ri < raw_n {
    let tp = tps_raw.get ri;
    if !(tp.kind.is_region_kind ()) {
      tvars.push tp.var;
      ()
    }
    ri <- ri + 1;
  }
  tvars
}

fn impl_is_exported ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, ti: &IrTraitImpl 'm) -> bool {
  let base_name = ti.type_name.base_name ();
  if base_name != "" {
    match p.find_decl base_name {
      some d => return d.export_flag,
      none _ => ()
    }
  }
  false
}

fn group_inherent_impls ['m: Region](reg: RegionHandle 'm, tis: &Vec 'm (IrTraitImpl 'm)) -> Vec 'm (IrTraitImpl 'm) {
  let out: Vec 'm (IrTraitImpl 'm) = Vec::mk reg;
  let inh_idx = Map::mk ['m, String 'm, i64] reg;
  let n = tis.size ();
  let i = 0;
  for i < n {
    let ti = tis.get i;
    match ti.case_val {
      inherent_impl _ => {
        let bn = ti.type_name.base_name ();
        match inh_idx.get (&bn) {
          some idx => {
            let existing = out.get idx;
            let merged_methods: Vec 'm (IrFunction 'm) = Vec::mk reg;
            let emn = existing.methods.size ();
            let emi = 0;
            for emi < emn {
              merged_methods.push (existing.methods.get emi);
              emi <- emi + 1;
            }
            let mn = ti.methods.size ();
            let mi = 0;
            for mi < mn {
              merged_methods.push (ti.methods.get mi);
              mi <- mi + 1;
            }
            out.set (idx, struct {
              case_val = existing.case_val,
              type_params = existing.type_params,
              trait_type = existing.trait_type,
              type_name = existing.type_name,
              methods = merged_methods,
              is_extern = existing.is_extern,
              pos = existing.pos
            });
            ()
          },
          none _ => {
            let idx = out.size ();
            inh_idx.insert (bn, idx);
            out.push ti;
            ()
          }
        }
      },
      trait_impl _ => {
        out.push ti;
        ()
      }
    }
    i <- i + 1;
  }
  out
}

scope ['m: Region, 'o: Region] {
fn print_impl_method_decls(p: &CppPrinter 'm 'o, methods: &Vec 'm (IrFunction 'm)) -> () {
  let mn = methods.size ();
  let mi = 0;
  for mi < mn {
    let m = methods.get mi;
    let mtps = m.type_params;
    print_template_params (p, &mtps, false);
    p.write "  static ";
    let old_pos = p.position;
    p.position <- variant { Position bind_position = () };
    print_type (p, &(m.ret_type));
    p.position <- old_pos;
    p.write " ";
    p.write m.id;
    p.write "(";
    let margs = m.args;
    let an = margs.size ();
    let ai = 0;
    for ai < an {
      if ai > 0 { p.write ", "; }
      let a = margs.get ai;
      print_type (p, &(a.typ));
      p.write " ";
      p.write a.id;
      ai <- ai + 1;
    }
    p.write ");\n";
    mi <- mi + 1;
  }
  ()
}

fn print_impl_struct_decl(p: &CppPrinter 'm 'o, ti: &IrTraitImpl 'm) -> () {
  if ti.is_extern { return (); }
  let exported = impl_is_exported (p, ti);
  let m = p.mode;
  if !should_emit_in_header (&m, exported) { return (); }

  let base_name = ti.type_name.base_name ();
  let tps_raw = ti.type_params;
  let tvars = non_region_type_vars (p.mod_reg, &tps_raw);
  let tn = tvars.size ();
  let methods = ti.methods;

  match ti.case_val {
    inherent_impl _ => {
      let mod_ref = p.mod;
      let inh_r = inherent_cpp_name (p.mod_reg, mod_ref.module_id.name, base_name);
      let ns_res = open_namespace (p, inh_r);
      let base_id = ns_res.1;
      print_typename_template_header (p, &tvars);
      p.write "struct ";
      p.write base_id;
      p.write " {\n  ";
      p.write base_id;
      p.write "() = delete;\n";
      print_impl_method_decls (p, &methods);
      p.write "};\n";
      close_namespace (p, ns_res.0);
    },
    trait_impl _ => {
      let trait_name = ti.trait_type.base_name ();
      let tmod = match p.find_trait_decl trait_name {
        some td_ => td_.module_id,
        none _ => ""
      };
      let tcpp_r = trait_cpp_name (p.mod_reg, tmod, trait_name);
      let ns_res = open_namespace (p, tcpp_r);
      let base_id = ns_res.1;
      if tn > 0 {
        print_typename_template_header (p, &tvars);
      } else {
        p.write "template <>\n";
      }
      p.write "struct ";
      p.write base_id;
      p.write "<";
      let old_pos = p.position;
      p.position <- variant { Position bind_position = () };
      print_type (p, &(ti.type_name));
      let targs = ti.trait_type.app_args p.mod_reg;
      let an = targs.size ();
      let ai = 0;
      for ai < an {
        p.write ", ";
        let a = targs.get ai;
        print_type (p, &a);
        ai <- ai + 1;
      }
      p.position <- old_pos;
      p.write "> {\n";
      print_impl_method_decls (p, &methods);
      p.write "};\n";
      close_namespace (p, ns_res.0);
    }
  }
  ()
}

fn print_impl_method_defs(p: &CppPrinter 'm 'o, ti: &IrTraitImpl 'm, want_generic: bool) -> () {
  if ti.is_extern { return (); }
  let exported = impl_is_exported (p, ti);
  let mode = p.mode;
  if want_generic {
    if !should_emit_in_header (&mode, exported) { return (); }
  } else {
    if !is_mode_source (&mode) { return (); }
  }

  let base_name = ti.type_name.base_name ();
  let tps_raw = ti.type_params;
  let tvars = non_region_type_vars (p.mod_reg, &tps_raw);
  let tn = tvars.size ();
  let impl_is_generic = tn > 0;
  let methods = ti.methods;
  let mn = methods.size ();

  // Check if any method matches want_generic before opening namespace.
  let any_match = false;
  let ci = 0;
  for ci < mn {
    let cm = methods.get ci;
    let cmtps = cm.type_params;
    let m_generic = impl_is_generic || has_non_region_type_params (&cmtps);
    if m_generic == want_generic {
      any_match <- true;
      break;
    }
    ci <- ci + 1;
  }
  if !any_match { return (); }

  let ns_target = match ti.case_val {
    inherent_impl _ => {
      let mod_ref = p.mod;
      inherent_cpp_name (p.mod_reg, mod_ref.module_id.name, base_name)
    },
    trait_impl _ => {
      let trait_name = ti.trait_type.base_name ();
      let tmod = match p.find_trait_decl trait_name {
        some td_ => td_.module_id,
        none _ => ""
      };
      trait_cpp_name (p.mod_reg, tmod, trait_name)
    }
  };
  let ns_res = open_namespace (p, ns_target);
  let base_id = ns_res.1;

  let mi = 0;
  for mi < mn {
    let m = methods.get mi;
    let mtps = m.type_params;
    let m_is_generic = has_non_region_type_params (&mtps);
    let is_gen = impl_is_generic || m_is_generic;
    if is_gen == want_generic {
      if impl_is_generic {
        print_typename_template_header (p, &tvars);
      }
      if m_is_generic {
        print_template_params (p, &mtps, false);
      }
      if want_generic {
        p.write "inline ";
      }
      let old_pos = p.position;
      p.position <- variant { Position bind_position = () };
      print_type (p, &(m.ret_type));
      p.position <- old_pos;
      p.write " ";
      p.write base_id;
      match ti.case_val {
        inherent_impl _ => {
          if tn > 0 {
            p.write "<";
            let tvi = 0;
            for tvi < tn {
              if tvi > 0 { p.write ", "; }
              p.write (tvars.get tvi);
              tvi <- tvi + 1;
            }
            p.write ">";
          }
        },
        trait_impl _ => {
          p.write "<";
          let old_pos2 = p.position;
          p.position <- variant { Position bind_position = () };
          print_type (p, &(ti.type_name));
          let targs = ti.trait_type.app_args p.mod_reg;
          let an = targs.size ();
          let ai = 0;
          for ai < an {
            p.write ", ";
            let a = targs.get ai;
            print_type (p, &a);
            ai <- ai + 1;
          }
          p.position <- old_pos2;
          p.write ">";
        }
      }
      p.write "::";
      p.write m.id;
      p.write "(";
      let margs = m.args;
      let an = margs.size ();
      let ai = 0;
      for ai < an {
        if ai > 0 { p.write ", "; }
        let a = margs.get ai;
        print_type (p, &(a.typ));
        p.write " ";
        p.write a.id;
        ai <- ai + 1;
      }
      p.write ") ";
      print_function_body (p, &(m.body), &(m.ret_type));
      p.write "\n";
    }
    mi <- mi + 1;
  }
  close_namespace (p, ns_res.0);
  ()
}

fn print_module_top(p: &CppPrinter 'm 'o) -> () {
  let mod_ref = p.mod;
  match p.mode {
    mode_public_header _ => {
      p.write "#pragma once\n\n#include <array>\n#include <cstdlib>\n#include <cmath>\n#include <functional>\n#include <optional>\n#include <string>\n#include <tuple>\n#include <variant>\n#include <vector>\n\n#include \"bapel/core_variant.h\"\n\n";
    },
    mode_private_header _ => {
      p.write "#pragma once\n\n#include \"";
      let h_path = to_header_path (p.mod_reg, &(mod_ref.module_id));
      p.write h_path;
      p.write "\"\n\n";
    },
    mode_source _ => {
      p.write "\n#include \"";
      let h_path = to_header_path (p.mod_reg, &(mod_ref.module_id));
      let priv_prefix = if h_path.ends_with ".h" { h_path.substr (0, h_path.size () - 2) } else { h_path };
      p.write priv_prefix;
      p.write "_private.h";
      p.write "\"\n\n";
    }
  }
  ()
}

fn print_imports(p: &CppPrinter 'm 'o) -> () {
  let m = p.mode;
  if is_mode_public (&m) || is_mode_source (&m) {
    let mod_ref = p.mod;
    let imps = mod_ref.mod_imports;
    p.write "\n";
    let n = imps.size ();
    let i = 0;
    for i < n {
      let imp = imps.get i;
      p.write "#include \"";
      let hp = to_header_path (p.mod_reg, &(imp.module_id));
      p.write hp;
      p.write "\"\n";
      i <- i + 1;
    }
    p.write "\n";
  }
  ()
}

fn print_impls(p: &CppPrinter 'm 'o) -> () {
  let m = p.mode;
  if !is_mode_public (&m) { return (); }
  let mod_ref = p.mod;
  let mod_impls = mod_ref.mod_impls;
  p.write "\n";
  let n = mod_impls.size ();
  let i = 0;
  for i < n {
    let imp = mod_impls.get i;
    let fn_str = imp.relative_filename.value;
    if fn_str.ends_with ".h" {
      p.write "#include \"";
      p.write fn_str;
      p.write "\"\n";
    }
    i <- i + 1;
  }
  p.write "\n";
}

fn print_decls(p: &CppPrinter 'm 'o, decls: &Vec 'm (IrDecl 'm)) -> () {
  let n = decls.size ();
  let i = 0;
  for i < n {
    let d = decls.get i;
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
  let j = 0;
  for j < n {
    let d = decls.get j;
    match d.data {
      alias_decl _ => print_type_def (p, &d),
      _ => print_decl (p, &d)
    }
    j <- j + 1;
  }
  ()
}

}

fn has_non_region_type_params ['m: Region](tps: &Vec 'm (TypeParam 'm (IrType 'm))) -> bool {
  let n = tps.size ();
  let i = 0;
  for i < n {
    let tp = tps.get i;
    if !(tp.kind.is_region_kind ()) {
      return true;
    }
    i <- i + 1;
  }
  false
}

fn print_module_content ['m: Region, 'o: Region](p: &CppPrinter 'm 'o) -> () {
  let mod_ref = p.mod;
  print_module_top p;
  print_imports p;
  print_impls p;

  let decls = mod_ref.decls;
  print_decls (p, &decls);

  let m = p.mode;
  let fns = mod_ref.functions;
  let fn_len = fns.size ();
  let raw_tis = mod_ref.trait_impls;
  let tis = group_inherent_impls (p.mod_reg, &raw_tis);
  let tin = tis.size ();

  if is_mode_public (&m) || is_mode_private (&m) {
    let i = 0;
    for i < fn_len {
      let f = fns.get i;
      if should_emit_in_header (&m, f.export_flag) {
        print_function_signature (p, &f);
      }
      i <- i + 1;
    }
    let ti = 0;
    for ti < tin {
      let impl_item = tis.get ti;
      print_impl_struct_decl (p, &impl_item);
      ti <- ti + 1;
    }
    let j = 0;
    for j < fn_len {
      let f = fns.get j;
      let f_tps = f.type_params;
      let is_template = has_non_region_type_params (&f_tps);
      if is_template && should_emit_in_header (&m, f.export_flag) {
        print_function_full (p, &f);
      }
      j <- j + 1;
    }
    let ti2 = 0;
    for ti2 < tin {
      let impl_item = tis.get ti2;
      print_impl_method_defs (p, &impl_item, true);
      ti2 <- ti2 + 1;
    }
  } else if is_mode_source (&m) {
    let i = 0;
    for i < fn_len {
      let f = fns.get i;
      let f_tps = f.type_params;
      if !has_non_region_type_params (&f_tps) {
        print_function_full (p, &f);
      }
      i <- i + 1;
    }
    let ti = 0;
    for ti < tin {
      let impl_item = tis.get ti;
      print_impl_method_defs (p, &impl_item, false);
      ti <- ti + 1;
    }
  }
  ()
}

pub fn print_module_to_string_in ['m: Region, 'o: Region](mod_reg: RegionHandle 'm, out_reg: RegionHandle 'o, mod_in: &IrTypedModule 'm, mode: PrinterMode) -> String 'o {
  let p = CppPrinter::mk (mod_reg, out_reg, mode, mod_in);
  print_module_content (&p);
  let sb = p.out;
  sb.freeze ()
}

pub fn print_module_to_string ['m: Region](mod_reg: RegionHandle 'm, mod_in: &IrTypedModule 'm, mode: PrinterMode) -> String 'm {
  print_module_to_string_in (mod_reg, mod_reg, mod_in, mode)
}
