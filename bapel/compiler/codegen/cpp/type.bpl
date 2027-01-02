implements bapel.compiler.codegen.cpp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}

scope ['m: Region, 'o: Region] {
impl CppPrinter 'm 'o {
fn write_decl_name(p: &Self, d: &IrDecl 'm) -> () {
  let did = d.id p.mod_reg;
  let cid = p.to_id did;
  if !(d.module_id.empty ()) {
    p.write_module_qualified (d.module_id, !(d.export_flag), cid);
  } else {
    p.write "::";
    p.write cid;
  }
}

fn filter_non_region_type_app_args(
  p: &Self,
  fun_bn: String,
  args: &Vec 'm (IrType 'm)
) -> Vec 'm (IrType 'm) {
  let n = args.size ();
  if fun_bn == "" || n == 0 {
    return *args;
  }
  let d = match p.find_decl fun_bn {
    some found => found,
    none _ => return *args
  };
  let cur_t: Optional (IrType 'm) = match d.data {
    alias_decl ad => Optional.some ad.typ,
    _ => Optional.none ()
  };
  let cur_k: Optional (IrKind 'm) = match d.data {
    name_decl nd => Optional.some nd.kind,
    _ => Optional.none ()
  };
  if !(d.data is alias_decl || d.data is name_decl) {
    return *args;
  }
  let out = Vec.mk p.mod_reg;
  for a in args {
    let is_reg = match cur_t {
      some ct => match ct.data {
        lambda_t l => {
          let r = l.kind.is_region_kind ();
          cur_t <- Optional.some (l.body.get ());
          r
        },
        _ => false
      },
      none _ => match cur_k {
        some ck => match ck {
          arrow_kind ak => {
            let lk: IrKind 'm = ak.left.get ();
            let r = lk.is_region_kind ();
            cur_k <- Optional.some (ak.right.get ());
            r
          },
          _ => false
        },
        none _ => false
      }
    };
    if !is_reg {
      out.push a;
    }
  }
  out
}

fn print_type(p: &Self, typ: &IrType 'm) -> () {
  if p.auto_type {
    p.write "auto";
    return ();
  }

  match typ.data {
    app_t _ => {
      let fun = typ.app_fun ();
      let args = typ.app_args p.mod_reg;
      let fun_bn = fun.base_name ();
      if fun_bn == "RegionHandle" && args.size () == 1 {
        p.write "bapel::Region*";
        return ();
      }
      if fun_bn == "String" && args.size () == 1 {
        p.write "::modules::bapel_core::String";
        return ();
      }
      if (fun_bn == "RegionPtr" || fun_bn == "RegionMutPtr") && args.size () == 2 {
        let elem = args.get 1;
        let old_pos = p.position;
        p.position <- variant { Position bind_position = () };
        if fun_bn == "RegionPtr" {
          p.write "const ";
        }
        p.print_type &elem;
        p.write "*";
        p.position <- old_pos;
        return ();
      }
      p.print_type &fun;
      let filtered = p.filter_non_region_type_app_args (fun_bn, &args);
      let n = filtered.size ();
      if n > 0 {
        let old_pos = p.position;
        p.position <- variant { Position bind_position = () };
        p.write "<";
        for i in Range.mk (0, n) {
          if i > 0 { p.write ", "; }
          let a = filtered.get i;
          p.print_type &a;
        }
        p.write ">";
        p.position <- old_pos;
      }
    },
    array_t arr => {
      p.write "std::array<";
      p.print_type (arr.elem.as_raw ());
      format (p, ", {arr.size}>");
    },
    exist_var_t _ => {
      typ.write_str &p.out;
    },
    forall_t _ => {
      let non_reg_vars = Vec.mk p.mod_reg;
      let cur = *typ;
      for cur.data is forall_t fa {
        if !(fa.param.kind.is_region_kind ()) {
          non_reg_vars.push fa.param.var;
        }
        cur <- fa.body.get ();
      }
      let n = non_reg_vars.size ();
      if n > 0 {
        p.write "template <";
        for i in Range.mk (0, n) {
          if i > 0 { p.write ", "; }
          let tv = non_reg_vars.get i;
          format (p, "typename __bpl_T_{tv}");
        }
        p.write "> ";
      }
      p.print_type &cur;
    },
    fun_t fn_t => {
      p.write "std::function<";
      let old_pos = p.position;
      p.position <- variant { Position bind_position = () };
      p.print_type (fn_t.ret.as_raw ());
      p.write "(";
      let arg_t = fn_t.arg.as_raw ();
      match arg_t.data {
        tuple_t elems => {
          let n = elems.size ();
          for i in Range.mk (0, n) {
            if i > 0 { p.write ", "; }
            let e = elems.get i;
            p.print_type &e;
          }
        },
        _ => p.print_type arg_t
      }
      p.position <- old_pos;
      p.write ")>";
    },
    name_t n => {
      let nv = n.name;
      if nv == "bool" {
        p.write "bool";
      } else if nv == "i8" {
        p.write "int8_t";
      } else if nv == "i16" {
        p.write "int16_t";
      } else if nv == "i32" {
        p.write "int32_t";
      } else if nv == "i64" {
        p.write "int64_t";
      } else if nv == "u8" {
        p.write "uint8_t";
      } else if nv == "u16" {
        p.write "uint16_t";
      } else if nv == "u32" {
        p.write "uint32_t";
      } else if nv == "u64" {
        p.write "uint64_t";
      } else if nv == "f32" {
        p.write "float";
      } else if nv == "f64" {
        p.write "double";
      } else if !(n.module_id.empty ()) && n.module_id != "__unresolved" {
        let cid = p.to_id nv;
        p.write_module_qualified (n.module_id, n.is_internal, cid);
      } else {
        let cid = p.to_id nv;
        if nv.find ("::", 0) < 0 && p.find_decl nv is some fd {
          if !(fd.module_id.empty ()) {
            p.write_module_qualified (fd.module_id, !(fd.export_flag), cid);
            return ();
          } else {
            p.write "::";
          }
        }
        p.write cid;
      }
    },
    struct_t fields => {
      if p.find_decl_for_type typ is some d {
        p.write_decl_name &d;
        return ();
      }
      p.write "struct {";
      let fn_len = fields.size ();
      for fi in Range.mk (0, fn_len) {
        if fi > 0 { p.write " "; }
        let f = fields.get fi;
        p.print_type (f.typ.as_raw ());
        format (p, " {f.id};");
      }
      p.write "}";
    },
    tuple_t elems => {
      let en = elems.size ();
      match p.position {
        type_position _ => {
          for i in Range.mk (0, en) {
            if i > 0 { p.write ", "; }
            let e = elems.get i;
            p.print_type &e;
          }
        },
        bind_position _ => {
          if en == 0 {
            p.write "std::monostate";
          } else if en == 1 {
            let e0 = elems.get 0;
            p.print_type &e0;
          } else {
            p.write "std::tuple<";
            for i in Range.mk (0, en) {
              if i > 0 { p.write ", "; }
              let e = elems.get i;
              p.print_type &e;
            }
            p.write ">";
          }
        }
      }
    },
    variant_t tags => {
      if !(p.in_variant_base) && p.find_decl_for_type typ is some d {
        p.write_decl_name &d;
        return ();
      }
      let saved = p.in_variant_base;
      p.in_variant_base <- false;
      p.write "std::variant<";
      let tn = tags.size ();
      for ti in Range.mk (0, tn) {
        if ti > 0 { p.write ", "; }
        let tag = tags.get ti;
        let old_pos = p.position;
        p.position <- variant { Position bind_position = () };
        p.print_type (tag.typ.as_raw ());
        p.position <- old_pos;
        let cid = p.to_id tag.id;
        format (p, "/* {cid} */");
      }
      p.write ">";
      p.in_variant_base <- saved;
    },
    mu_t m => {
      if p.find_decl_for_type typ is some d {
        p.write_decl_name &d;
        return ();
      }
      p.print_type (m.body.as_raw ());
    },
    var_t v => {
      let self_names = p.mu_self_names;
      match self_names.get &v {
        some s => p.write s,
        none _ => if v == "Self" {
          p.write v;
        } else {
          format (p, "__bpl_T_{v}");
        }
      }
    },
    _ => ()
  }
  ()
}

fn sfinae_constraint(p: &Self, vk_var: String 'm, bound: &IrType 'm) -> String 'm {
  let trait_name = bound.base_name ();
  let args = bound.app_args p.mod_reg;
  let tmod = match p.find_trait_decl trait_name {
    some td_ => td_.module_id,
    none _ => ""
  };
  let tname = trait_cpp_name (p.mod_reg, tmod, trait_name);

  let out = StringBuilder.mk p.mod_reg;
  format (&out, "(sizeof(::{tname}<__bpl_T_{vk_var}");
  for a in args {
    out.append ", ";
    let temp = CppPrinter.mk (p.mod_reg, p.out_reg, p.mode, p.mod);
    temp.print_type &a;
    let sb = temp.out;
    let ts = sb.freeze ();
    out.append ts;
  }
  out.append ">) > 0)";
  out.freeze ()
}

fn print_template_params(
  p: &Self,
  tvars: &Vec 'm (TypeParam 'm (IrType 'm)),
  is_definition: bool
) -> () {
  let non_reg = Vec.mk p.mod_reg;
  for tp in tvars {
    if !(tp.kind.is_region_kind ()) {
      non_reg.push tp;
    }
  }
  let n = non_reg.size ();
  if n == 0 { return (); }
  p.write "template <";
  for i in Range.mk (0, n) {
    if i > 0 { p.write ", "; }
    let tp = non_reg.get i;
    format (p, "typename __bpl_T_{tp.var}");
  }

  let constraints = Vec.mk p.mod_reg;
  for tp in non_reg {
    let bounds = tp.bounds;
    for b in bounds {
      constraints.push (p.sfinae_constraint (tp.var, &b));
    }
  }

  let cn = constraints.size ();
  if cn > 0 {
    if is_definition {
      p.write ", typename";
    } else {
      p.write ", typename = std::enable_if_t<";
      for ci in Range.mk (0, cn) {
        if ci > 0 { p.write " && "; }
        let c = constraints.get ci;
        p.write c;
      }
      p.write ">";
    }
  }
  p.write "> ";
}
}
}
