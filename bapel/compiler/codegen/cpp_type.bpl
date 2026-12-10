implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

pub fn match_type ['m: Region](
  pat: &IrType 'm,
  target: &IrType 'm,
  vars: &stl::set stl::string,
  subs: &Map 'm stl::string (IrType 'm)
) -> bool {
  match pat.data {
    var_t v => {
      if vars.contains (&v) {
        let opt_existing: Optional (IrType 'm) = subs.get (&v);
        if opt_existing.has_value () {
          let ex: IrType 'm = opt_existing.get_value ();
          return ir_type_equals (&ex, target);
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
          let np: i64 = pfields.size ();
          let nt: i64 = tfields.size ();
          if np != nt { return false; }
          let i: i64 = 0;
          let ok: bool = true;
          for i < np && ok {
            let pf: NamedType 'm (IrType 'm) = pfields.get i;
            let tf: NamedType 'm (IrType 'm) = tfields.get i;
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
          let np: i64 = pelems.size ();
          let nt: i64 = telems.size ();
          if np != nt { return false; }
          let i: i64 = 0;
          let ok: bool = true;
          for i < np && ok {
            let pe: IrType 'm = pelems.get i;
            let te: IrType 'm = telems.get i;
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
          let np: i64 = ptags.size ();
          let nt: i64 = ttags.size ();
          if np != nt { return false; }
          let i: i64 = 0;
          let ok: bool = true;
          for i < np && ok {
            let pt: NamedType 'm (IrType 'm) = ptags.get i;
            let tt: NamedType 'm (IrType 'm) = ttags.get i;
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

fn try_print_generic_struct_in_list ['m: Region](
  p: &CppPrinter 'm,
  list: &stl::vector (IrDecl 'm),
  typ: &IrType 'm
) -> bool {
  let n: i64 = list.size ();
  let i: i64 = 0;
  let matched: bool = false;
  for i < n && !matched {
    let d: IrDecl 'm = list.get i;
    match d.data {
      alias_decl ad => {
        match ad.typ.data {
          lambda_t _ => {
            let body: IrType 'm = ad.typ.lambda_body ();
            match body.data {
              struct_t _ => {
                let lvars: stl::vector stl::string = ad.typ.lambda_vars ();
                let var_set: stl::set stl::string = stl::set::mk [stl::string] ();
                let vn: i64 = lvars.size ();
                let vi: i64 = 0;
                for vi < vn {
                  var_set.insert (lvars.get vi);
                  vi <- vi + 1;
                }
                let subs: Map 'm stl::string (IrType 'm) = Map::mk ['m, stl::string, IrType 'm] p.mod_reg;
                if match_type (&body, typ, &var_set, &subs) && subs.size () == vn {
                  p.write "::";
                  let did: stl::string = IrDecl::id (&d);
                  let cid: stl::string = p.to_id (&did);
                  p.write_str (&cid);
                  p.write "<";
                  let j: i64 = 0;
                  for j < vn {
                    if j > 0 { p.write ", "; }
                    let v: stl::string = lvars.get j;
                    let opt_sub: Optional (IrType 'm) = subs.get (&v);
                    if opt_sub.has_value () {
                      let st: IrType 'm = opt_sub.get_value ();
                      print_type (p, &st);
                    }
                    j <- j + 1;
                  }
                  p.write ">";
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

fn filter_non_region_type_app_args ['m: Region](
  p: &CppPrinter 'm,
  fun_bn: &stl::string,
  args: &stl::vector (IrType 'm)
) -> stl::vector (IrType 'm) {
  let n: i64 = args.size ();
  if fun_bn.empty () || n == 0 {
    return *args;
  }
  let opt_d: Optional (IrDecl 'm) = p.find_decl fun_bn;
  if !(opt_d.has_value ()) {
    return *args;
  }
  let d: IrDecl 'm = opt_d.get_value ();
  let out: stl::vector (IrType 'm) = stl::vector::mk [IrType 'm] ();
  match d.data {
    alias_decl ad => {
      let cur: IrType 'm = ad.typ;
      let i: i64 = 0;
      for i < n {
        let is_reg: bool = match cur.data {
          lambda_t l => {
            let r: bool = l.kind.is_region_kind ();
            cur <- *(l.body.as_raw ());
            r
          },
          _ => false
        };
        if !is_reg {
          out.push_back (args.get i);
        }
        i <- i + 1;
      }
      return out;
    },
    name_decl nd => {
      let cur_k: IrKind 'm = nd.kind;
      let i: i64 = 0;
      for i < n {
        let is_reg: bool = match cur_k {
          arrow_kind ak => {
            let lk: IrKind 'm = ak.left.get ();
            let r: bool = lk.is_region_kind ();
            cur_k <- ak.right.get ();
            r
          },
          _ => false
        };
        if !is_reg {
          out.push_back (args.get i);
        }
        i <- i + 1;
      }
      return out;
    },
    _ => *args
  }
}

pub fn print_type ['m: Region](p: &CppPrinter 'm, typ: &IrType 'm) -> () {
  if p.auto_type {
    p.write "auto";
    return ();
  }

  match typ.data {
    app_t _ => {
      let fun: IrType 'm = typ.app_fun ();
      let args: stl::vector (IrType 'm) = typ.app_args ();
      let fun_bn: stl::string = fun.base_name ();
      if fun_bn.view () == "RegionHandle" && args.size () == 1 {
        p.write "bapel::Region*";
        return ();
      }
      if (fun_bn.view () == "RegionPtr" || fun_bn.view () == "RegionMutPtr") && args.size () == 2 {
        let elem: IrType 'm = args.get 1;
        let old_pos: Position = p.position;
        p.position <- variant { Position bind_position = () };
        if fun_bn.view () == "RegionPtr" {
          p.write "const ";
        }
        print_type (p, &elem);
        p.write "*";
        p.position <- old_pos;
        return ();
      }
      print_type (p, &fun);
      let filtered: stl::vector (IrType 'm) = filter_non_region_type_app_args (p, &fun_bn, &args);
      let n: i64 = filtered.size ();
      if n > 0 {
        let old_pos: Position = p.position;
        p.position <- variant { Position bind_position = () };
        p.write "<";
        let i: i64 = 0;
        for i < n {
          if i > 0 { p.write ", "; }
          let a: IrType 'm = filtered.get i;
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
      let sz: stl::string = i64_to_string arr.size;
      p.write_str (&sz);
      p.write ">";
    },
    exist_var_t _ => {
      let s: stl::string = ir_type_to_string typ;
      p.write_str (&s);
    },
    forall_t _ => {
      let non_reg_vars: stl::vector stl::string = stl::vector::mk [stl::string] ();
      let cur: IrType 'm = *typ;
      for {
        match cur.data {
          forall_t fa => {
            if !(fa.param.kind.is_region_kind ()) {
              non_reg_vars.push_back fa.param.var;
            }
            cur <- *(fa.body.as_raw ());
          },
          _ => { break; }
        }
      }
      let n: i64 = non_reg_vars.size ();
      if n > 0 {
        p.write "template <";
        let i: i64 = 0;
        for i < n {
          if i > 0 { p.write ", "; }
          p.write "typename ";
          let tv: stl::string = non_reg_vars.get i;
          p.write_str (&tv);
          i <- i + 1;
        }
        p.write "> ";
      }
      print_type (p, &cur);
    },
    fun_t fn_t => {
      p.write "std::function<";
      let old_pos: Position = p.position;
      p.position <- variant { Position bind_position = () };
      print_type (p, fn_t.ret.as_raw ());
      p.position <- old_pos;
      p.write "(";
      print_type (p, fn_t.arg.as_raw ());
      p.write ")>";
    },
    name_t n => {
      let nv: StringView = n.view ();
      let anonym_pfx: stl::string = stl::string::from_view "__anonym_";
      let sep: stl::string = stl::string::from_view "::";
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
      } else if n.starts_with (&anonym_pfx) {
        p.write_str (&n);
      } else {
        let opt_d: Optional (IrDecl 'm) = p.find_decl (&n);
        if n.find (&sep, 0) < 0 && opt_d.has_value () {
          p.write "::";
        }
        let cid: stl::string = p.to_id (&n);
        p.write_str (&cid);
      }
    },
    struct_t fields => {
      let opt_d: Optional (IrDecl 'm) = p.find_decl_for_type typ;
      if opt_d.has_value () {
        let d: IrDecl 'm = opt_d.get_value ();
        let did: stl::string = IrDecl::id (&d);
        let anonym_pfx: stl::string = stl::string::from_view "__anonym_";
        if did.starts_with (&anonym_pfx) {
          p.write_str (&did);
        } else {
          p.write "::";
          let cid: stl::string = p.to_id (&did);
          p.write_str (&cid);
        }
        return ();
      }
      let m: &IrTypedModule 'm = p.mod;
      let decls: stl::vector (IrDecl 'm) = m.decls;
      if try_print_generic_struct_in_list (p, &decls, typ) { return (); }
      let import_decls: stl::vector (IrDecl 'm) = m.import_decls;
      if try_print_generic_struct_in_list (p, &import_decls, typ) { return (); }
      let ffi_decls: stl::vector (IrDecl 'm) = m.ffi_decls;
      if try_print_generic_struct_in_list (p, &ffi_decls, typ) { return (); }

      p.write "struct {";
      let fn_len: i64 = fields.size ();
      let fi: i64 = 0;
      for fi < fn_len {
        if fi > 0 { p.write " "; }
        let f: NamedType 'm (IrType 'm) = fields.get fi;
        print_type (p, f.typ.as_raw ());
        p.write " ";
        p.write_str (&(f.id));
        p.write ";";
        fi <- fi + 1;
      }
      p.write "}";
    },
    tuple_t elems => {
      let en: i64 = elems.size ();
      match p.position {
        type_position _ => {
          let i: i64 = 0;
          for i < en {
            if i > 0 { p.write ", "; }
            let e: IrType 'm = elems.get i;
            print_type (p, &e);
            i <- i + 1;
          }
        },
        bind_position _ => {
          if en == 0 {
            p.write "std::monostate";
          } else if en == 1 {
            let e0: IrType 'm = elems.get 0;
            print_type (p, &e0);
          } else {
            p.write "std::tuple<";
            let i: i64 = 0;
            for i < en {
              if i > 0 { p.write ", "; }
              let e: IrType 'm = elems.get i;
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
        let opt_d: Optional (IrDecl 'm) = p.find_decl_for_type typ;
        if opt_d.has_value () {
          let d: IrDecl 'm = opt_d.get_value ();
          let did: stl::string = IrDecl::id (&d);
          p.write "::";
          let cid: stl::string = p.to_id (&did);
          p.write_str (&cid);
          return ();
        }
      }
      let saved: bool = p.in_variant_base;
      p.in_variant_base <- false;
      p.write "std::variant<";
      let tn: i64 = tags.size ();
      let ti: i64 = 0;
      for ti < tn {
        if ti > 0 { p.write ", "; }
        let tag: NamedType 'm (IrType 'm) = tags.get ti;
        let old_pos: Position = p.position;
        p.position <- variant { Position bind_position = () };
        print_type (p, tag.typ.as_raw ());
        p.position <- old_pos;
        p.write "/* ";
        let cid: stl::string = p.to_id (&(tag.id));
        p.write_str (&cid);
        p.write " */";
        ti <- ti + 1;
      }
      p.write ">";
      p.in_variant_base <- saved;
    },
    mu_t m => {
      let opt_d: Optional (IrDecl 'm) = p.find_decl_for_type typ;
      if opt_d.has_value () {
        let d: IrDecl 'm = opt_d.get_value ();
        let did: stl::string = IrDecl::id (&d);
        p.write "::";
        let cid: stl::string = p.to_id (&did);
        p.write_str (&cid);
        return ();
      }
      print_type (p, m.body.as_raw ());
    },
    var_t v => {
      let self_names: &Map 'm stl::string stl::string = p.mu_self_names.as_raw ();
      let opt_s: Optional stl::string = self_names.get (&v);
      if opt_s.has_value () {
        let s: stl::string = opt_s.get_value ();
        p.write_str (&s);
      } else {
        p.write_str (&v);
      }
    },
    _ => ()
  }
  ()
}

pub fn sfinae_constraint ['m: Region](p: &CppPrinter 'm, vk_var: &stl::string, bound: &IrType 'm) -> stl::string {
  let trait_name: stl::string = bound.base_name ();
  let args: stl::vector (IrType 'm) = bound.app_args ();
  let cpp_name: stl::string = stl::string::from_view "::";
  let tname: stl::string = trait_cpp_name (&trait_name);
  cpp_name.append (tname.view ());

  let out: stl::string = stl::string::from_view "(sizeof(";
  out.append (cpp_name.view ());
  out.append "<";
  out.append (vk_var.view ());
  let an: i64 = args.size ();
  let ai: i64 = 0;
  for ai < an {
    out.append ", ";
    let temp: CppPrinter 'm = CppPrinter::mk (p.mod_reg, p.mode, p.mod);
    let a: IrType 'm = args.get ai;
    print_type (&temp, &a);
    let sb: &StringBuilder 'm = temp.out.as_raw ();
    let ts: stl::string = sb.to_string ();
    out.append (ts.view ());
    ai <- ai + 1;
  }
  out.append ">) > 0)";
  out
}

pub fn print_template_params_stl ['m: Region](
  p: &CppPrinter 'm,
  tvars: &stl::vector (TypeParam 'm (IrType 'm)),
  is_definition: bool
) -> () {
  let v: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] p.mod_reg;
  let n: i64 = tvars.size ();
  let i: i64 = 0;
  for i < n {
    v.push (tvars.get i);
    i <- i + 1;
  }
  print_template_params (p, &v, is_definition)
}

pub fn print_template_params ['m: Region](
  p: &CppPrinter 'm,
  tvars: &Vec 'm (TypeParam 'm (IrType 'm)),
  is_definition: bool
) -> () {
  let non_reg: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] p.mod_reg;
  let raw_n: i64 = tvars.size ();
  let ri: i64 = 0;
  for ri < raw_n {
    let tp: TypeParam 'm (IrType 'm) = tvars.get ri;
    if !(tp.kind.is_region_kind ()) {
      non_reg.push tp;
      ()
    }
    ri <- ri + 1;
  }
  let n: i64 = non_reg.size ();
  if n == 0 { return (); }
  p.write "template <";
  let i: i64 = 0;
  for i < n {
    if i > 0 { p.write ", "; }
    let tp: TypeParam 'm (IrType 'm) = non_reg.get i;
    p.write "typename ";
    p.write_str (&(tp.var));
    i <- i + 1;
  }

  let constraints: stl::vector stl::string = stl::vector::mk [stl::string] ();
  let j: i64 = 0;
  for j < n {
    let tp: TypeParam 'm (IrType 'm) = non_reg.get j;
    let bounds: Vec 'm (IrType 'm) = tp.bounds;
    let bn: i64 = bounds.size ();
    let bi: i64 = 0;
    for bi < bn {
      let b: IrType 'm = bounds.get bi;
      constraints.push_back (sfinae_constraint (p, &(tp.var), &b));
      bi <- bi + 1;
    }
    j <- j + 1;
  }

  let cn: i64 = constraints.size ();
  if cn > 0 {
    if is_definition {
      p.write ", typename";
    } else {
      p.write ", typename = std::enable_if_t<";
      let ci: i64 = 0;
      for ci < cn {
        if ci > 0 { p.write " && "; }
        let c: stl::string = constraints.get ci;
        p.write_str (&c);
        ci <- ci + 1;
      }
      p.write ">";
    }
  }
  p.write "> ";
}
