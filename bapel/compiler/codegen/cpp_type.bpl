implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.compiler.ir
}

fn match_type ['m: Region](
  pat: &IrType 'm,
  target: &IrType 'm,
  vars: &Set 'm (String 'm),
  subs: &Map 'm (String 'm) (IrType 'm)
) -> bool {
  match pat.data {
    var_t v => {
      if vars.contains (&v) {
        match subs.get (&v) {
          some ex => return ir_type_equals (&ex, target),
          none _ => ()
        }
        subs.insert (v, *target);
        return true;
      }
      ir_type_equals (pat, target)
    },
    app_t pa => {
      match target.data {
        app_t ta =>
          match_type (pa.fun.as_raw (), ta.fun.as_raw (), vars, subs) &&
          match_type (pa.arg.as_raw (), ta.arg.as_raw (), vars, subs),
        _ => false
      }
    },
    array_t pa => {
      match target.data {
        array_t ta =>
          pa.size == ta.size &&
          match_type (pa.elem.as_raw (), ta.elem.as_raw (), vars, subs),
        _ => false
      }
    },
    fun_t pf => {
      match target.data {
        fun_t tf =>
          match_type (pf.arg.as_raw (), tf.arg.as_raw (), vars, subs) &&
          match_type (pf.ret.as_raw (), tf.ret.as_raw (), vars, subs),
        _ => false
      }
    },
    struct_t pfields => {
      match target.data {
        struct_t tfields => {
          let np = pfields.size ();
          let nt = tfields.size ();
          if np != nt { return false; }
          let i = 0;
          let ok = true;
          for i < np && ok {
            let pf = pfields.get i;
            let tf = tfields.get i;
            if pf.id != tf.id || !match_type (pf.typ.as_raw (), tf.typ.as_raw (), vars, subs) {
              ok <- false;
            }
            i <- i + 1;
          }
          ok
        },
        _ => false
      }
    },
    tuple_t pelems => {
      match target.data {
        tuple_t telems => {
          let np = pelems.size ();
          let nt = telems.size ();
          if np != nt { return false; }
          let i = 0;
          let ok = true;
          for i < np && ok {
            let pe = pelems.get i;
            let te = telems.get i;
            if !match_type (&pe, &te, vars, subs) {
              ok <- false;
            }
            i <- i + 1;
          }
          ok
        },
        _ => false
      }
    },
    variant_t ptags => {
      match target.data {
        variant_t ttags => {
          let np = ptags.size ();
          let nt = ttags.size ();
          if np != nt { return false; }
          let i = 0;
          let ok = true;
          for i < np && ok {
            let pt = ptags.get i;
            let tt = ttags.get i;
            if pt.id != tt.id || !match_type (pt.typ.as_raw (), tt.typ.as_raw (), vars, subs) {
              ok <- false;
            }
            i <- i + 1;
          }
          ok
        },
        _ => false
      }
    },
    _ => ir_type_equals (pat, target)
  }
}

fn write_decl_name ['m: Region](p: &CppPrinter 'm, d: &IrDecl 'm) -> () {
  let did = IrDecl::id (d, p.mod_reg);
  if did.starts_with "anonymous::__anonym_" {
    p.write "::";
    p.write did;
    return ();
  }
  let cid = p.to_id did;
  if !(d.module_id.empty ()) {
    p.write "::modules::";
    p.write (mod_cpp_ns (p.mod_reg, d.module_id));
    if !(d.export_flag) {
      p.write "::internal::";
    } else {
      p.write "::";
    }
    if cid.starts_with "::" {
      p.write (cid.substr (2, cid.size () - 2));
    } else {
      p.write cid;
    }
  } else {
    p.write "::";
    p.write cid;
  }
}

fn try_print_generic_struct_in_list ['m: Region](
  p: &CppPrinter 'm,
  list: &Vec 'm (IrDecl 'm),
  typ: &IrType 'm
) -> bool {
  let n = list.size ();
  let i = 0;
  let matched = false;
  for i < n && !matched {
    let d = list.get i;
    match d.data {
      alias_decl ad => {
        match ad.typ.data {
          lambda_t _ => {
            let body = ad.typ.lambda_body ();
            match body.data {
              struct_t _ => {
                let lvars = ad.typ.lambda_vars p.mod_reg;
                let var_set = Set::mk p.mod_reg;
                let vn = lvars.size ();
                let vi = 0;
                for vi < vn {
                  var_set.insert (lvars.get vi);
                  vi <- vi + 1;
                }
                let subs = Map::mk p.mod_reg;
                if match_type (&body, typ, &var_set, &subs) && subs.size () == vn {
                  let did = IrDecl::id (&d, p.mod_reg);
                  write_decl_name (p, &d);
                  let raw_args = Vec::mk p.mod_reg;
                  let j = 0;
                  for j < vn {
                    let v = lvars.get j;
                    match subs.get (&v) {
                      some sub => {
                        raw_args.push sub;
                        ()
                      },
                      none _ => ()
                    }
                    j <- j + 1;
                  }
                  let filtered = filter_non_region_type_app_args (p, did, &raw_args);
                  let fn_n = filtered.size ();
                  if fn_n > 0 {
                    p.write "<";
                    let k = 0;
                    for k < fn_n {
                      if k > 0 { p.write ", "; }
                      let st = filtered.get k;
                      print_type (p, &st);
                      k <- k + 1;
                    }
                    p.write ">";
                  }
                  matched <- true;
                }
                ()
              },
              _ => ()
            }
          },
          _ => ()
        }
      },
      _ => ()
    }
    i <- i + 1;
  }
  matched
}

fn filter_non_region_type_app_args ['m: Region, 's: Region](
  p: &CppPrinter 'm,
  fun_bn: String 's,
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
  let out = Vec::mk p.mod_reg;
  match d.data {
    alias_decl ad => {
      let cur = ad.typ;
      let i = 0;
      for i < n {
        let is_reg = match cur.data {
          lambda_t l => {
            let r = l.kind.is_region_kind ();
            cur <- l.body.get ();
            r
          },
          _ => false
        };
        if !is_reg {
          out.push (args.get i);
          ()
        }
        i <- i + 1;
      }
      return out;
    },
    name_decl nd => {
      let cur_k = nd.kind;
      let i = 0;
      for i < n {
        let is_reg = match cur_k {
          arrow_kind ak => {
            let lk: IrKind 'm = ak.left.get ();
            let r = lk.is_region_kind ();
            cur_k <- ak.right.get ();
            r
          },
          _ => false
        };
        if !is_reg {
          out.push (args.get i);
          ()
        }
        i <- i + 1;
      }
      return out;
    },
    _ => *args
  }
}

fn print_type ['m: Region](p: &CppPrinter 'm, typ: &IrType 'm) -> () {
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
        p.write "::String";
        return ();
      }
      if (fun_bn == "RegionPtr" || fun_bn == "RegionMutPtr") && args.size () == 2 {
        let elem = args.get 1;
        let old_pos = p.position;
        p.position <- variant { Position bind_position = () };
        if fun_bn == "RegionPtr" {
          p.write "const ";
        }
        print_type (p, &elem);
        p.write "*";
        p.position <- old_pos;
        return ();
      }
      print_type (p, &fun);
      let filtered = filter_non_region_type_app_args (p, fun_bn, &args);
      let n = filtered.size ();
      if n > 0 {
        let old_pos = p.position;
        p.position <- variant { Position bind_position = () };
        p.write "<";
        let i = 0;
        for i < n {
          if i > 0 { p.write ", "; }
          let a = filtered.get i;
          print_type (p, &a);
          i <- i + 1;
        }
        p.write ">";
        p.position <- old_pos;
      }
    },
    array_t arr => {
      p.write "std::array<";
      print_type (p, arr.elem.as_raw ());
      p.write ", ";
      p.out.append_i64 arr.size;
      p.write ">";
    },
    exist_var_t _ => {
      typ.write_str (&(p.out));
    },
    forall_t _ => {
      let non_reg_vars = Vec::mk p.mod_reg;
      let cur = *typ;
      for {
        match cur.data {
          forall_t fa => {
            if !(fa.param.kind.is_region_kind ()) {
              non_reg_vars.push fa.param.var;
              ()
            }
            cur <- fa.body.get ();
          },
          _ => { break; }
        }
      }
      let n = non_reg_vars.size ();
      if n > 0 {
        p.write "template <";
        let i = 0;
        for i < n {
          if i > 0 { p.write ", "; }
          p.write "typename ";
          let tv = non_reg_vars.get i;
          p.write tv;
          i <- i + 1;
        }
        p.write "> ";
      }
      print_type (p, &cur);
    },
    fun_t fn_t => {
      p.write "std::function<";
      let old_pos = p.position;
      p.position <- variant { Position bind_position = () };
      print_type (p, fn_t.ret.as_raw ());
      p.position <- old_pos;
      p.write "(";
      print_type (p, fn_t.arg.as_raw ());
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
      } else if nv == "f32" {
        p.write "float";
      } else if nv == "f64" {
        p.write "double";
      } else if nv.starts_with "anonymous::__anonym_" {
        p.write "::";
        p.write nv;
      } else if !(n.module_id.empty ()) && n.module_id != "__unresolved" {
        p.write "::modules::";
        p.write (mod_cpp_ns (p.mod_reg, n.module_id));
        if n.is_internal {
          p.write "::internal::";
        } else {
          p.write "::";
        }
        let cid = p.to_id nv;
        if cid.starts_with "::" {
          p.write (cid.substr (2, cid.size () - 2));
        } else {
          p.write cid;
        }
      } else {
        let cid = p.to_id nv;
        if nv.find ("::", 0) < 0 {
          match p.find_decl nv {
            some fd => {
              if !(fd.module_id.empty ()) {
                p.write "::modules::";
                p.write (mod_cpp_ns (p.mod_reg, fd.module_id));
                if !(fd.export_flag) {
                  p.write "::internal::";
                } else {
                  p.write "::";
                }
              } else {
                p.write "::";
              }
            },
            none _ => ()
          }
        }
        p.write cid;
      }
    },
    struct_t fields => {
      match p.find_decl_for_type typ {
        some d => {
          write_decl_name (p, &d);
          return ();
        },
        none _ => ()
      }
      let m = p.mod;
      let decls = m.decls;
      if try_print_generic_struct_in_list (p, &decls, typ) { return (); }
      let import_decls = m.import_decls;
      if try_print_generic_struct_in_list (p, &import_decls, typ) { return (); }
      let ffi_decls = m.ffi_decls;
      if try_print_generic_struct_in_list (p, &ffi_decls, typ) { return (); }

      p.write "struct {";
      let fn_len = fields.size ();
      let fi = 0;
      for fi < fn_len {
        if fi > 0 { p.write " "; }
        let f = fields.get fi;
        print_type (p, f.typ.as_raw ());
        p.write " ";
        p.write f.id;
        p.write ";";
        fi <- fi + 1;
      }
      p.write "}";
    },
    tuple_t elems => {
      let en = elems.size ();
      match p.position {
        type_position _ => {
          let i = 0;
          for i < en {
            if i > 0 { p.write ", "; }
            let e = elems.get i;
            print_type (p, &e);
            i <- i + 1;
          }
        },
        bind_position _ => {
          if en == 0 {
            p.write "std::monostate";
          } else if en == 1 {
            let e0 = elems.get 0;
            print_type (p, &e0);
          } else {
            p.write "std::tuple<";
            let i = 0;
            for i < en {
              if i > 0 { p.write ", "; }
              let e = elems.get i;
              print_type (p, &e);
              i <- i + 1;
            }
            p.write ">";
          }
        }
      }
    },
    variant_t tags => {
      if !(p.in_variant_base) {
        match p.find_decl_for_type typ {
          some d => {
            write_decl_name (p, &d);
            return ();
          },
          none _ => ()
        }
      }
      let saved = p.in_variant_base;
      p.in_variant_base <- false;
      p.write "std::variant<";
      let tn = tags.size ();
      let ti = 0;
      for ti < tn {
        if ti > 0 { p.write ", "; }
        let tag = tags.get ti;
        let old_pos = p.position;
        p.position <- variant { Position bind_position = () };
        print_type (p, tag.typ.as_raw ());
        p.position <- old_pos;
        p.write "/* ";
        let cid = p.to_id tag.id;
        p.write cid;
        p.write " */";
        ti <- ti + 1;
      }
      p.write ">";
      p.in_variant_base <- saved;
    },
    mu_t m => {
      match p.find_decl_for_type typ {
        some d => {
          write_decl_name (p, &d);
          return ();
        },
        none _ => ()
      }
      print_type (p, m.body.as_raw ());
    },
    var_t v => {
      let self_names = p.mu_self_names;
      match self_names.get (&v) {
        some s => p.write s,
        none _ => p.write v
      }
    },
    _ => ()
  }
  ()
}

fn sfinae_constraint ['m: Region](p: &CppPrinter 'm, vk_var: String 'm, bound: &IrType 'm) -> String 'm {
  let trait_name = bound.base_name ();
  let args = bound.app_args p.mod_reg;
  let tmod = match p.find_trait_decl trait_name {
    some td_ => td_.module_id,
    none _ => ""
  };
  let tname = trait_cpp_name (p.mod_reg, tmod, trait_name);

  let out = StringBuilder::mk p.mod_reg;
  out.append "(sizeof(::";
  out.append tname;
  out.append "<";
  out.append vk_var;
  let an = args.size ();
  let ai = 0;
  for ai < an {
    out.append ", ";
    let temp = CppPrinter::mk (p.mod_reg, p.mode, p.mod);
    let a = args.get ai;
    print_type (&temp, &a);
    let sb = temp.out;
    let ts = sb.freeze ();
    out.append ts;
    ai <- ai + 1;
  }
  out.append ">) > 0)";
  out.freeze ()
}

fn print_template_params ['m: Region](
  p: &CppPrinter 'm,
  tvars: &Vec 'm (TypeParam 'm (IrType 'm)),
  is_definition: bool
) -> () {
  let non_reg = Vec::mk p.mod_reg;
  let raw_n = tvars.size ();
  let ri = 0;
  for ri < raw_n {
    let tp = tvars.get ri;
    if !(tp.kind.is_region_kind ()) {
      non_reg.push tp;
      ()
    }
    ri <- ri + 1;
  }
  let n = non_reg.size ();
  if n == 0 { return (); }
  p.write "template <";
  let i = 0;
  for i < n {
    if i > 0 { p.write ", "; }
    let tp = non_reg.get i;
    p.write "typename ";
    p.write tp.var;
    i <- i + 1;
  }

  let constraints = Vec::mk p.mod_reg;
  let j = 0;
  for j < n {
    let tp = non_reg.get j;
    let bounds = tp.bounds;
    let bn = bounds.size ();
    let bi = 0;
    for bi < bn {
      let b = bounds.get bi;
      constraints.push (sfinae_constraint (p, tp.var, &b));
      bi <- bi + 1;
    }
    j <- j + 1;
  }

  let cn = constraints.size ();
  if cn > 0 {
    if is_definition {
      p.write ", typename";
    } else {
      p.write ", typename = std::enable_if_t<";
      let ci = 0;
      for ci < cn {
        if ci > 0 { p.write " && "; }
        let c = constraints.get ci;
        p.write c;
        ci <- ci + 1;
      }
      p.write ">";
    }
  }
  p.write "> ";
}
