implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

fn emit_last_term_prefix ['m: Region](p: &CppPrinter 'm) -> bool {
  let was_last = p.last_term;
  if was_last {
    let dest = p.var_destination;
    if dest.empty () {
      p.write "return ";
    } else {
      p.write (dest.view ());
      p.write " = ";
    }
    p.last_term <- false;
  }
  was_last
}

fn restore_last_term ['m: Region](p: &CppPrinter 'm, was_last: bool) -> () {
  if was_last {
    p.last_term <- true;
  }
  ()
}

fn print_types_bind ['m: Region](p: &CppPrinter 'm, types: &Vec 'm (IrType 'm)) -> () {
  let old_pos = p.position;
  p.position <- variant { Position bind_position = () };
  let n = types.size ();
  let i = 0;
  for i < n {
    if i > 0 { p.write ", "; }
    let t = types.get i;
    print_type (p, &t);
    i <- i + 1;
  }
  p.position <- old_pos;
}

fn callee_expects_single_param ['m: Region](id: &IrTerm 'm) -> bool {
  if !(id.typ.has_value ()) {
    return false;
  }
  let t = id.typ.get_value ();
  let body = t.forall_body ();
  match body.data {
    fun_t fn_t => {
      let arg_t = fn_t.arg.as_raw ();
      match arg_t.data {
        tuple_t _ => false,
        _ => true
      }
    },
    _ => false
  }
}

fn print_arg_terms_for_callee ['m: Region](p: &CppPrinter 'm, id: &IrTerm 'm, arg: &IrTerm 'm) -> () {
  match arg.data {
    tuple_t elems => {
      if callee_expects_single_param id {
        if elems.size () == 0 {
          p.write "std::monostate()";
        } else {
          print_term (p, arg);
        }
        return ();
      }
      let n = elems.size ();
      let i = 0;
      for i < n {
        if i > 0 { p.write ", "; }
        let e = elems.get i;
        print_term (p, &e);
        i <- i + 1;
      }
      ()
    },
    _ => print_term (p, arg)
  }
}

fn decl_arity ['m: Region](d: &IrDecl 'm) -> i64 {
  match d.data {
    name_decl nd => count_type_vars (&(nd.kind)),
    alias_decl ad => ad.typ.count_alias_type_vars (),
    _ => 0
  }
}

fn is_type_abs_term ['m: Region](t: &IrTerm 'm) -> bool {
  match t.data {
    type_abs _ => true,
    _ => false
  }
}

fn filter_non_region_type_args ['m: Region](mod_reg: RegionHandle 'm, fun_term: &IrTerm 'm, types: &Vec 'm (IrType 'm)) -> Vec 'm (IrType 'm) {
  let out = Vec::mk ['m, IrType 'm] mod_reg;
  let n = types.size ();
  if !(fun_term.typ.has_value ()) {
    return *types;
  }
  let cur = fun_term.typ.get_value ();
  let i = 0;
  for i < n {
    let is_reg = match cur.data {
      forall_t fa => {
        let r = fa.param.kind.is_region_kind ();
        cur <- *(fa.body.as_raw ());
        r
      },
      _ => false
    };
    if !is_reg {
      out.push (types.get i);
      ()
    }
    i <- i + 1;
  }
  out
}

pub fn print_app_type_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  let app_res = term.app_types p.mod_reg;
  let arg = app_res.0;
  let types = app_res.1;
  match arg.data {
    const_t _ => {
      p.write "static_cast<";
      print_types_bind (p, &types);
      p.write ">(";
      print_term (p, &arg);
      p.write ")";
      return ();
    },
    _ => ()
  }
  print_term (p, &arg);
  let filtered = filter_non_region_type_args (p.mod_reg, &arg, &types);
  if filtered.size () > 0 {
    p.write "<";
    print_types_bind (p, &filtered);
    p.write ">";
  }
}

pub fn print_app_term_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  let app_res = term.app_args p.mod_reg;
  let id = app_res.0;
  let types = filter_non_region_type_args (p.mod_reg, &id, &(app_res.1));
  let arg = app_res.2;

  match id.data {
    var_t vname => {
      let vv = vname.view ();
      if vv == "ifthen" {
        match arg.data {
          tuple_t elems => {
            if elems.size () >= 2 {
              let cond = elems.get 0;
              let then_term = elems.get 1;
              p.write "if (";
              let old_last = p.last_term;
              p.last_term <- false;
              print_term (p, &cond);
              p.last_term <- old_last;
              p.write ") ";
              print_term (p, &then_term);
              return ();
            }
          },
          _ => ()
        }
      }
      if vv == "ifelse" {
        match arg.data {
          tuple_t elems => {
            if elems.size () >= 3 {
              let cond = elems.get 0;
              let then_term = elems.get 1;
              let else_term = elems.get 2;
              p.write "if (";
              let old_last = p.last_term;
              p.last_term <- false;
              print_term (p, &cond);
              p.last_term <- old_last;
              p.write ") ";
              print_term (p, &then_term);
              let is_empty_else = match else_term.data {
                block bterms => {
                  if bterms.size () == 1 {
                    let only = bterms.get 0;
                    match only.data {
                      tuple_t telems => telems.size () == 0,
                      _ => false
                    }
                  } else {
                    false
                  }
                },
                _ => false
              };
              let dest_s = p.var_destination;
              let is_value_if = p.last_term || !(dest_s.empty ());
              if !is_empty_else || is_value_if {
                p.write " else ";
                print_term (p, &else_term);
              }
              return ();
            }
          },
          _ => ()
        }
      }
      if is_operator vv {
        match arg.data {
          tuple_t elems => {
            let en = elems.size ();
            if en > 0 {
              p.write "(";
              let e0 = elems.get 0;
              print_term (p, &e0);
              p.write ")";
              print_term (p, &id);
              p.write "(";
              if en == 2 {
                let e1 = elems.get 1;
                print_term (p, &e1);
              } else {
                let rest = Vec::mk ['m, IrTerm 'm] p.mod_reg;
                let i = 1;
                for i < en {
                  rest.push (elems.get i);
                  i <- i + 1;
                }
                let rest_tuple = IrTerm::new_tuple rest;
                print_term (p, &rest_tuple);
              }
              p.write ")";
              return ();
            }
          },
          _ => ()
        }
        print_term (p, &id);
        p.write "(";
        print_term (p, &arg);
        p.write ")";
        return ();
      }

      let sep_pos = rfind_colon_colon vv;
      if sep_pos >= 0 {
        let trait_name = vv.substr (0, sep_pos);
        let method_name = vv.substr (sep_pos + 2, vv.size () - (sep_pos + 2));
        let opt_td = p.find_trait_decl trait_name;
        if opt_td.has_value () {
          p.write "::";
          let tc = trait_cpp_name (p.mod_reg, trait_name);
          p.write (tc.view ());
          p.write "<";
          print_types_bind (p, &types);
          p.write ">::";
          p.write method_name;
          p.write "(";
          print_arg_terms_for_callee (p, &id, &arg);
          p.write ")";
          return ();
        }

        let opt_d = p.find_decl trait_name;
        if opt_d.has_value () {
          let d = opt_d.get_value ();
          if is_type_decl (&d) {
            let arity = decl_arity (&d);
            let tn = types.size ();
            if tn >= arity {
              let type_args = Vec::mk ['m, IrType 'm] p.mod_reg;
              let method_args = Vec::mk ['m, IrType 'm] p.mod_reg;
              let ti = 0;
              for ti < arity {
                type_args.push (types.get ti);
                ti <- ti + 1;
              }
              for ti < tn {
                method_args.push (types.get ti);
                ti <- ti + 1;
              }
              let mapped_type = inherent_cpp_name (p.mod_reg, trait_name);
              p.write "::";
              p.write (mapped_type.view ());
              if arity > 0 {
                p.write "<";
                print_types_bind (p, &type_args);
                p.write ">";
              }
              p.write "::";
              p.write method_name;
              if method_args.size () > 0 {
                p.write "<";
                print_types_bind (p, &method_args);
                p.write ">";
              }
              p.write "(";
              print_arg_terms_for_callee (p, &id, &arg);
              p.write ")";
              return ();
            }
          }
        }
      }
    },
    _ => ()
  }

  print_term (p, &id);
  match id.data {
    var_t vname => {
      if !is_operator (vname.view ()) && types.size () > 0 {
        p.write "<";
        print_types_bind (p, &types);
        p.write ">";
      }
    },
    _ => ()
  }
  p.write "(";
  print_arg_terms_for_callee (p, &id, &arg);
  p.write ")";
}

pub fn print_let_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  match term.data {
    let_t c => {
      let val_term: &IrTerm 'm = c.value.as_raw ();
      if c.var.view () == "_" {
        if is_cpp_statement val_term {
          let old_dest = p.var_destination;
          let old_last = p.last_term;
          p.var_destination <- String::from_view (p.mod_reg, "");
          p.last_term <- false;
          print_term (p, val_term);
          p.var_destination <- old_dest;
          p.last_term <- old_last;
        } else {
          p.write "(void)(";
          print_term (p, val_term);
          p.write ")";
        }
        return ();
      }
      let auto_flag = is_type_abs_term val_term;
      let old_auto = p.auto_type;
      let old_pos = p.position;
      p.auto_type <- auto_flag;
      p.position <- variant { Position bind_position = () };
      if c.var_type.has_value () {
        let vt = c.var_type.get_value ();
        print_type (p, &vt);
        p.write " ";
      }
      p.write (c.var.view ());
      p.auto_type <- old_auto;
      p.position <- old_pos;

      if is_cpp_statement val_term {
        let old_dest = p.var_destination;
        let old_last = p.last_term;
        p.var_destination <- c.var;
        p.last_term <- true;
        p.write ";\n";
        print_term (p, val_term);
        p.var_destination <- old_dest;
        p.last_term <- old_last;
      } else {
        p.write " = ";
        print_term (p, val_term);
      }
    },
    _ => ()
  }
}

fn is_pure_lvalue_path ['m: Region](term: &IrTerm 'm) -> bool {
  match term.data {
    var_t _ => true,
    projection pr => is_pure_lvalue_path ['m] (pr.term.as_raw ()),
    app_term at => {
      let cur = *(at.fun.as_raw ());
      let peeling = true;
      for peeling {
        match cur.data {
          app_type ta => { cur <- *(ta.fun.as_raw ()); },
          _ => { peeling <- false; }
        }
      }
      match cur.data {
        var_t vname => {
          if vname.view () == "Ptr::get" {
            return is_pure_lvalue_path ['m] (at.arg.as_raw ());
          }
          false
        },
        _ => false
      }
    },
    _ => false
  }
}

pub fn print_match_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  match term.data {
    match_t c => {
      let by_ref = is_pure_lvalue_path ['m] (c.term.as_raw ());
      let variant_id = p.gen_id ();
      if by_ref {
        p.write "{\nconst auto &";
      } else {
        p.write "{\nauto ";
      }
      p.write (variant_id.view ());
      p.write " = ";
      let old_last = p.last_term;
      p.last_term <- false;
      print_term (p, c.term.as_raw ());
      p.last_term <- old_last;
      p.write ";\nswitch (";
      p.write (variant_id.view ());
      p.write ".index()) {\n";

      let dest_s = p.var_destination;
      let is_returning = p.last_term && dest_s.empty ();
      let non_returning = !is_returning;
      let arms = c.arms;
      let n = arms.size ();
      let i = 0;
      let has_default = false;
      for i < n {
        let arm = arms.get i;
        let arm_body: &IrTerm 'm = arm.body.as_raw ();
        let needs_break = non_returning || is_cpp_statement arm_body;
        if arm.tag.view () == "_" {
          has_default <- true;
          p.write "default: {\n";
          let arm_is_var = match arm_body.data {
            var_t _ => true,
            _ => false
          };
          if non_returning && dest_s.empty () && arm_is_var {
            p.write "(void)";
          }
          print_term (p, arm_body);
          p.write ";\n";
          if needs_break { p.write "break;\n"; }
          p.write "}\n";
        } else {
          let idx = if arm.index.has_value () { arm.index.get_value () } else { 0 };
          let idx_s = i64_to_string idx;
          p.write "case ";
          p.write_str (&idx_s);
          p.write ": {\n";
          if arm.arg.view () != "_" {
            if by_ref {
              p.write "auto ";
            } else {
              p.write "auto &";
            }
            p.write (arm.arg.view ());
            p.write " = std::get<";
            p.write_str (&idx_s);
            p.write ">(";
            p.write (variant_id.view ());
            p.write ");\n";
          }
          let arm_is_var = match arm_body.data {
            var_t _ => true,
            _ => false
          };
          if non_returning && dest_s.empty () && arm_is_var {
            p.write "(void)";
          }
          print_term (p, arm_body);
          p.write ";\n";
          if needs_break { p.write "break;\n"; }
          p.write "}\n";
        }
        i <- i + 1;
      }
      if !has_default && !non_returning {
        p.write "default: __builtin_unreachable();\n";
      }
      p.write "} }";
    },
    _ => ()
  }
}

fn find_field_name ['m: Region](fields: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> stl::string {
  let n = fields.size ();
  let i = 0;
  let found = stl::string::from_view "";
  for i < n && found.empty () {
    let f = fields.get i;
    if f.id.view () == label.view () {
      found <- stl::string::from_view (f.id.view ());
    }
    i <- i + 1;
  }
  if found.empty () {
    let opt_idx = parse_i64 (label.view ());
    if opt_idx.has_value () {
      let idx = opt_idx.get_value ();
      if idx >= 0 && idx < n {
        let f = fields.get idx;
        found <- stl::string::from_view (f.id.view ());
      }
    }
  }
  found
}

fn find_tag_index ['m: Region](tags: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> i64 {
  let n = tags.size ();
  let i = 0;
  let found = 0 - 1;
  for i < n && found < 0 {
    let tag = tags.get i;
    if tag.id.view () == label.view () {
      found <- i;
    }
    i <- i + 1;
  }
  found
}

pub fn print_projection_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  match term.data {
    projection c => {
      let obj_type = if c.reduced_type.has_value () {
        c.reduced_type.get_value ()
      } else if term.typ.has_value () {
        term.typ.get_value ()
      } else {
        IrType::new_name (String::from_view (p.mod_reg, ""))
      };
      match obj_type.data {
        mu_t m => {
          obj_type <- *(m.body.as_raw ());
        },
        _ => ()
      }

      match obj_type.data {
        struct_t fields => {
          let fname = find_field_name (&fields, &(c.label));
          if !(fname.empty ()) {
            print_term (p, c.term.as_raw ());
            p.write ".";
            p.write_str (&fname);
            return ();
          }
        },
        tuple_t elems => {
          let opt_idx = parse_i64 (c.label.view ());
          if opt_idx.has_value () {
            let idx = opt_idx.get_value ();
            if idx >= 0 && idx < elems.size () {
              p.write "std::get<";
              let idx_s = i64_to_string idx;
              p.write_str (&idx_s);
              p.write ">(";
              print_term (p, c.term.as_raw ());
              p.write ")";
              return ();
            }
          }
        },
        variant_t tags => {
          let idx = find_tag_index (&tags, &(c.label));
          if idx >= 0 {
            p.write "std::get<";
            let idx_s = i64_to_string idx;
            p.write_str (&idx_s);
            p.write ">(";
            print_term (p, c.term.as_raw ());
            p.write ")";
            return ();
          }
        },
        _ => ()
      }

      p.write "std::get<";
      p.write (c.label.view ());
      p.write ">(";
      print_term (p, c.term.as_raw ());
      p.write ")";
    },
    _ => ()
  }
}

pub fn print_lambda_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  let fn_res = term.to_function p.mod_reg;
  let tvars = fn_res.0;
  let args = fn_res.1;
  let body = fn_res.2;

  p.write "[&]";
  let tn = tvars.size ();
  if tn > 0 {
    p.write "<";
    let ti = 0;
    for ti < tn {
      if ti > 0 { p.write ", "; }
      let tp = tvars.get ti;
      p.write "typename ";
      p.write (tp.var.view ());
      ti <- ti + 1;
    }
    p.write ">";
  }

  let an = args.size ();
  let argless = false;
  if an == 1 {
    let a0 = args.get 0;
    match a0.typ.data {
      tuple_t elems => {
        if elems.size () == 0 {
          argless <- true;
        }
        ()
      },
      _ => ()
    }
  }

  p.write "(";
  if !argless {
    let ai = 0;
    for ai < an {
      if ai > 0 { p.write ", "; }
      let a = args.get ai;
      print_type (p, &(a.typ));
      p.write " ";
      let cid = p.to_id (a.id.view ());
      p.write (cid.view ());
      ai <- ai + 1;
    }
  }
  p.write ")";

  let old_last = p.last_term;
  p.last_term <- true;
  print_term (p, &body);
  p.last_term <- old_last;
}

pub fn print_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  match term.data {
    app_type _ => {
      let was_last = emit_last_term_prefix p;
      print_app_type_term (p, term);
      restore_last_term (p, was_last);
    },
    app_term _ => {
      if is_cpp_statement term {
        print_app_term_term (p, term);
      } else {
        let was_last = emit_last_term_prefix p;
        print_app_term_term (p, term);
        restore_last_term (p, was_last);
      }
    },
    assign a => {
      let old_last = p.last_term;
      let old_pos = p.position;
      p.last_term <- false;
      p.position <- variant { Position bind_position = () };
      print_term (p, a.ret.as_raw ());
      p.position <- old_pos;
      p.write " = ";
      print_term (p, a.arg.as_raw ());
      if old_last {
        p.write ";\n";
        let dest = p.var_destination;
        if dest.empty () {
          p.write "return std::monostate()";
        } else {
          p.write (dest.view ());
          p.write " = std::monostate()";
        }
      }
      p.last_term <- old_last;
    },
    block terms => {
      p.write "{\n";
      let n = terms.size ();
      let i = 0;
      for i < n {
        let t = terms.get i;
        if i + 1 == n {
          print_term (p, &t);
          p.write ";}\n";
        } else {
          let old_last = p.last_term;
          p.last_term <- false;
          print_term (p, &t);
          p.write ";\n";
          p.last_term <- old_last;
        }
        i <- i + 1;
      }
    },
    const_t lit => {
      let was_last = emit_last_term_prefix p;
      match lit {
        int_lit v => {
          let s = i64_to_string v;
          p.write_str (&s);
        },
        float_lit fl => {
          let is = i64_to_string fl.integer;
          let ds = i64_to_string fl.decimal;
          p.write_str (&is);
          p.write ".";
          p.write_str (&ds);
        },
        rune_lit r => {
          p.write "'";
          p.write_str (&r);
          p.write "'";
        },
        str_lit s => {
          p.write "\"";
          p.write_str (&s);
          p.write "\"";
        }
      }
      restore_last_term (p, was_last);
    },
    injection inj => {
      let was_last = emit_last_term_prefix p;
      print_type (p, &(inj.variant_type));
      p.write "(";
      if inj.tag_index.has_value () {
        p.write "std::in_place_index<";
        let idx_s = i64_to_string (inj.tag_index.get_value ());
        p.write_str (&idx_s);
        p.write ">, ";
      }
      let val_term = inj.value.as_raw ();
      match val_term.data {
        struct_t _ => {
          let tag_type = IrType::new_name (String::from_view (p.mod_reg, ""));
          let found_tag_type = false;
          if inj.tag_index.has_value () {
            let vname = inj.variant_type.base_name ();
            if vname != "" {
              let opt_vd = p.find_decl vname;
              if opt_vd.has_value () {
                let vd = opt_vd.get_value ();
                match vd.data {
                  alias_decl ad => {
                    let vparams = ad.typ.lambda_vars p.mod_reg;
                    let vbody = ad.typ.lambda_body ();
                    match vbody.data {
                      mu_t m => {
                        vbody <- *(m.body.as_raw ());
                      },
                      _ => ()
                    }
                    match vbody.data {
                      variant_t tags => {
                        let idx = inj.tag_index.get_value ();
                        if idx >= 0 && idx < tags.size () {
                          let tag = tags.get idx;
                          tag_type <- *(tag.typ.as_raw ());
                          let vargs = inj.variant_type.app_args p.mod_reg;
                          let pn = vparams.size ();
                          let an = vargs.size ();
                          let pi = 0;
                          for pi < pn && pi < an {
                            let vp = vparams.get pi;
                            let va = vargs.get pi;
                            tag_type <- tag_type.substitute_var (p.mod_reg, vp.view (), &va);
                            pi <- pi + 1;
                          }
                          found_tag_type <- true;
                        }
                        ()
                      },
                      _ => ()
                    }
                  },
                  _ => ()
                }
              }
            }
          }
          let old_pos = p.position;
          p.position <- variant { Position bind_position = () };
          if found_tag_type {
            print_type (p, &tag_type);
          } else if val_term.typ.has_value () {
            let vt = val_term.typ.get_value ();
            print_type (p, &vt);
          }
          p.position <- old_pos;
        },
        _ => ()
      }
      print_term (p, val_term);
      p.write ")";
      restore_last_term (p, was_last);
    },
    lambda _ => {
      let was_last = emit_last_term_prefix p;
      let old_last = p.last_term;
      p.last_term <- false;
      print_lambda_term (p, term);
      p.last_term <- old_last;
      restore_last_term (p, was_last);
    },
    type_abs _ => {
      let was_last = emit_last_term_prefix p;
      let old_last = p.last_term;
      p.last_term <- false;
      print_lambda_term (p, term);
      p.last_term <- old_last;
      restore_last_term (p, was_last);
    },
    let_t _ => {
      let old_last = p.last_term;
      p.last_term <- false;
      print_let_term (p, term);
      p.last_term <- old_last;
    },
    match_t _ => {
      print_match_term (p, term);
    },
    projection _ => {
      let was_last = emit_last_term_prefix p;
      print_projection_term (p, term);
      restore_last_term (p, was_last);
    },
    return_t r => {
      let old_last = p.last_term;
      p.last_term <- false;
      p.write "return ";
      print_term (p, r.as_raw ());
      p.write ";";
      p.last_term <- old_last;
    },
    loop_t body => {
      let old_last = p.last_term;
      p.last_term <- false;
      p.write "while (true) ";
      print_term (p, body.as_raw ());
      p.last_term <- old_last;
    },
    region_t r => {
      p.write "{\nstd::pmr::monotonic_buffer_resource __arena_";
      p.write (r.name.view ());
      p.write "(";
      if r.parent.view () == "Global" {
        p.write "bapel::global_region().alloc";
      } else {
        p.write "__reg_";
        p.write (r.parent.view ());
        p.write ".alloc";
      }
      p.write ");\nbapel::Region __reg_";
      p.write (r.name.view ());
      p.write "(&__arena_";
      p.write (r.name.view ());
      p.write ");\nbapel::Region* ";
      p.write (r.name.view ());
      p.write " = &__reg_";
      p.write (r.name.view ());
      p.write ";\n";
      print_term (p, r.body.as_raw ());
      p.write "\n}";
    },
    break_t _ => {
      p.write "break;";
    },
    continue_t _ => {
      p.write "continue;";
    },
    try_t _ => (),
    tuple_t elems => {
      let was_last = emit_last_term_prefix p;
      let n = elems.size ();
      match p.position {
        bind_position _ => p.write "std::tie(",
        type_position _ => {
          if n == 0 {
            p.write "std::monostate(";
          } else {
            p.write "std::make_tuple(";
          }
        }
      }
      let i = 0;
      for i < n {
        if i > 0 { p.write ", "; }
        let e = elems.get i;
        print_term (p, &e);
        i <- i + 1;
      }
      p.write ")";
      restore_last_term (p, was_last);
    },
    struct_t values => {
      let was_last = emit_last_term_prefix p;
      p.write "{";
      let n = values.size ();
      let i = 0;
      for i < n {
        if i > 0 { p.write ", "; }
        let lv = values.get i;
        p.write ".";
        p.write (lv.label.view ());
        p.write " = ";
        print_term (p, lv.value.as_raw ());
        i <- i + 1;
      }
      p.write "}";
      restore_last_term (p, was_last);
    },
    var_t v => {
      let was_last = emit_last_term_prefix p;
      let cid = p.to_id (v.view ());
      p.write (cid.view ());
      restore_last_term (p, was_last);
    }
  }
  ()
}
