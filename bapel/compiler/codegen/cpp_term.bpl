implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.compiler.ir
}

fn emit_last_term_prefix ['m: Region](p: &CppPrinter 'm) -> bool {
  let was_last = p.last_term;
  if was_last {
    let dest = p.var_destination;
    if dest.empty () {
      p.write "return ";
    } else {
      p.write dest;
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
  let t = match id.typ {
    some ty => ty,
    none _ => return false
  };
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
    name_decl nd => nd.kind.count_type_vars (),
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
  let out = Vec::mk mod_reg;
  let n = types.size ();
  let cur = match fun_term.typ {
    some ty => ty,
    none _ => return *types
  };
  let i = 0;
  for i < n {
    let is_reg = match cur.data {
      forall_t fa => {
        let r = fa.param.kind.is_region_kind ();
        cur <- fa.body.get ();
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

fn print_app_type_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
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

fn print_app_term_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  let app_res = term.app_args p.mod_reg;
  let id = app_res.0;
  let types = filter_non_region_type_args (p.mod_reg, &id, &(app_res.1));
  let arg = app_res.2;

  match id.data {
    var_t vname => {
      let vv = vname.name;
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
                let rest = Vec::mk p.mod_reg;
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
        match p.find_trait_decl trait_name {
          some td_ => {
            p.write "::";
            let tc = trait_cpp_name (p.mod_reg, td_.module_id, trait_name);
            p.write tc;
            p.write "<";
            print_types_bind (p, &types);
            p.write ">::";
            p.write method_name;
            p.write "(";
            print_arg_terms_for_callee (p, &id, &arg);
            p.write ")";
            return ();
          },
          none _ => ()
        }

        match p.find_decl trait_name {
          some d => {
            if is_type_decl (&d) {
              let arity = decl_arity (&d);
              let tn = types.size ();
              if tn >= arity {
                let type_args = Vec::mk p.mod_reg;
                let method_args = Vec::mk p.mod_reg;
                let ti = 0;
                for ti < arity {
                  type_args.push (types.get ti);
                  ti <- ti + 1;
                }
                for ti < tn {
                  method_args.push (types.get ti);
                  ti <- ti + 1;
                }
                let mapped_type = inherent_cpp_name (p.mod_reg, d.module_id, trait_name);
                p.write "::";
                p.write mapped_type;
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
          },
          none _ => ()
        }
      }
    },
    _ => ()
  }

  print_term (p, &id);
  match id.data {
    var_t vname => {
      if !is_operator vname.name && types.size () > 0 {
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

fn print_let_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  match term.data {
    let_t c => {
      let val_term: &IrTerm 'm = c.value.as_raw ();
      if c.var == "_" {
        if is_cpp_statement val_term {
          let old_dest = p.var_destination;
          let old_last = p.last_term;
          let empty_dest: String 'm = "";
          p.var_destination <- empty_dest;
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
      match c.var_type {
        some vt => {
          print_type (p, &vt);
          p.write " ";
        },
        none _ => ()
      }
      p.write c.var;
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
      let cur = at.fun.get ();
      let peeling = true;
      for peeling {
        match cur.data {
          app_type ta => { cur <- ta.fun.get (); },
          _ => { peeling <- false; }
        }
      }
      match cur.data {
        var_t vname => {
          if vname.name == "Ptr::get" {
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

fn print_match_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  match term.data {
    match_t c => {
      let by_ref = is_pure_lvalue_path ['m] (c.term.as_raw ());
      let variant_id = p.gen_id ();
      if by_ref {
        p.write "{\nconst auto &";
      } else {
        p.write "{\nauto ";
      }
      p.write variant_id;
      p.write " = ";
      let old_last = p.last_term;
      p.last_term <- false;
      print_term (p, c.term.as_raw ());
      p.last_term <- old_last;
      p.write ";\n";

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
        if arm.tag == "_" {
          has_default <- true;
          if i == 0 {
            p.write "{\n";
          } else {
            p.write "else {\n";
          }
          let arm_is_var = match arm_body.data {
            var_t _ => true,
            _ => false
          };
          if non_returning && dest_s.empty () && arm_is_var {
            p.write "(void)";
          }
          print_term (p, arm_body);
          p.write ";\n}\n";
        } else {
          let idx = match arm.index {
            some i => i,
            none _ => 0
          };
          if i == 0 {
            p.write "if (";
          } else {
            p.write "else if (";
          }
          p.write variant_id;
          p.write ".index() == ";
          p.out.append_i64 idx;
          p.write ") {\n";
          if arm.arg != "_" {
            if by_ref {
              p.write "auto ";
            } else {
              p.write "auto &";
            }
            p.write arm.arg;
            p.write " = std::get<";
            p.out.append_i64 idx;
            p.write ">(";
            p.write variant_id;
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
          p.write ";\n}\n";
        }
        i <- i + 1;
      }
      if !has_default && !non_returning {
        if n > 0 {
          p.write "else { __builtin_unreachable(); }\n";
        } else {
          p.write "__builtin_unreachable();\n";
        }
      }
      p.write "}";
    },
    _ => ()
  }
}

fn find_field_name ['m: Region](fields: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> String 'm {
  let n = fields.size ();
  let i = 0;
  let found: String 'm = "";
  for i < n && found.empty () {
    let f = fields.get i;
    if f.id == *label {
      found <- f.id;
    }
    i <- i + 1;
  }
  if found.empty () {
    match parse_i64 (*label) {
      some idx => {
        if idx >= 0 && idx < n {
          let f = fields.get idx;
          found <- f.id;
        }
      },
      none _ => ()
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
    if tag.id == *label {
      found <- i;
    }
    i <- i + 1;
  }
  found
}

fn print_projection_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
  match term.data {
    projection c => {
      let obj_type = match c.reduced_type {
        some rt => rt,
        none _ => match term.typ {
          some tt => tt,
          none _ => IrType::new_name ""
        }
      };
      match obj_type.data {
        mu_t m => {
          obj_type <- m.body.get ();
        },
        _ => ()
      }

      match obj_type.data {
        struct_t fields => {
          let fname = find_field_name (&fields, &(c.label));
          if !(fname.empty ()) {
            print_term (p, c.term.as_raw ());
            p.write ".";
            p.write fname;
            return ();
          }
        },
        tuple_t elems => {
          match parse_i64 c.label {
            some idx => {
              if idx >= 0 && idx < elems.size () {
                p.write "std::get<";
                p.out.append_i64 idx;
                p.write ">(";
                print_term (p, c.term.as_raw ());
                p.write ")";
                return ();
              }
            },
            none _ => ()
          }
        },
        variant_t tags => {
          let idx = find_tag_index (&tags, &(c.label));
          if idx >= 0 {
            p.write "std::get<";
            p.out.append_i64 idx;
            p.write ">(";
            print_term (p, c.term.as_raw ());
            p.write ")";
            return ();
          }
        },
        _ => ()
      }

      p.write "std::get<";
      p.write c.label;
      p.write ">(";
      print_term (p, c.term.as_raw ());
      p.write ")";
    },
    _ => ()
  }
}

fn print_lambda_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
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
      p.write tp.var;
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
      let cid = p.to_id a.id;
      p.write cid;
      ai <- ai + 1;
    }
  }
  p.write ")";

  let old_last = p.last_term;
  p.last_term <- true;
  print_term (p, &body);
  p.last_term <- old_last;
}

fn print_term ['m: Region](p: &CppPrinter 'm, term: &IrTerm 'm) -> () {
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
          p.write dest;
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
          p.out.append_i64 v;
          ()
        },
        float_lit fl => {
          p.out.append_i64 fl.integer;
          p.write ".";
          p.out.append_i64 fl.decimal;
          ()
        },
        rune_lit r => {
          p.write "'";
          p.write r;
          p.write "'";
        },
        str_lit s => {
          p.write "\"";
          p.write s;
          p.write "\"";
        }
      }
      restore_last_term (p, was_last);
    },
    injection inj => {
      let was_last = emit_last_term_prefix p;
      print_type (p, &(inj.variant_type));
      p.write "(";
      match inj.tag_index {
        some idx => {
          p.write "std::in_place_index<";
          p.out.append_i64 idx;
          p.write ">, ";
        },
        none _ => ()
      }
      let val_term = inj.value.as_raw ();
      match val_term.data {
        struct_t _ => {
          let tag_type: IrType 'm = IrType::new_name "";
          let found_tag_type = false;
          match inj.tag_index {
            some idx => {
              let vname = inj.variant_type.base_name ();
              if vname != "" {
                match p.find_decl vname {
                  some vd => {
                    match vd.data {
                      alias_decl ad => {
                        let vparams = ad.typ.lambda_vars p.mod_reg;
                        let vbody = ad.typ.lambda_body ();
                        match vbody.data {
                          mu_t m => {
                            vbody <- m.body.get ();
                          },
                          _ => ()
                        }
                        match vbody.data {
                          variant_t tags => {
                            if idx >= 0 && idx < tags.size () {
                              let tag = tags.get idx;
                              tag_type <- tag.typ.get ();
                              let vargs = inj.variant_type.app_args p.mod_reg;
                              let pn = vparams.size ();
                              let an = vargs.size ();
                              let pi = 0;
                              for pi < pn && pi < an {
                                let vp = vparams.get pi;
                                let va = vargs.get pi;
                                tag_type <- tag_type.substitute_var (p.mod_reg, vp, &va);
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
                  },
                  none _ => ()
                }
              }
            },
            none _ => ()
          }
          let old_pos = p.position;
          p.position <- variant { Position bind_position = () };
          if found_tag_type {
            print_type (p, &tag_type);
          } else {
            match val_term.typ {
              some vt => print_type (p, &vt),
              none _ => ()
            }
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
      p.write r.name;
      p.write "(";
      if r.parent == "Global" {
        p.write "bapel::global_region().alloc";
      } else {
        p.write "__reg_";
        p.write r.parent;
        p.write ".alloc";
      }
      p.write ");\nbapel::Region __reg_";
      p.write r.name;
      p.write "(&__arena_";
      p.write r.name;
      p.write ");\nbapel::Region* ";
      p.write r.name;
      p.write " = &__reg_";
      p.write r.name;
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
        p.write lv.label;
        p.write " = ";
        print_term (p, lv.value.as_raw ());
        i <- i + 1;
      }
      p.write "}";
      restore_last_term (p, was_last);
    },
    var_t v => {
      let was_last = emit_last_term_prefix p;
      let cid = p.to_id v.name;
      let is_root_ns = cid.starts_with "::modules::" || cid.starts_with "::inherents::" || cid.starts_with "::traits::" || is_inherent_ffi_name v.name;
      if !is_root_ns && !(v.module_id.empty ()) && v.module_id != "__unresolved" && v.name != "main" {
        p.write "::modules::";
        p.write (mod_cpp_ns (p.mod_reg, v.module_id));
        if v.is_internal {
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
        p.write cid;
      }
      restore_last_term (p, was_last);
    }
  }
  ()
}
