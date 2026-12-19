implements bapel.compiler.codegen.cpp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}

fn emit_last_term_prefix ['m: Region, 'o: Region](p: &CppPrinter 'm 'o) -> bool {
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

fn restore_last_term ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, was_last: bool) -> () {
  if was_last {
    p.last_term <- true;
  }
  ()
}

fn print_types_bind ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, types: &Vec 'm (IrType 'm)) -> () {
  let old_pos = p.position;
  p.position <- variant { Position bind_position = () };
  let n = types.size ();
  for i in Range::mk (0, n) {
    if i > 0 { p.write ", "; }
    let t = types.get i;
    p.print_type &t;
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

fn print_arg_terms_for_callee ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, id: &IrTerm 'm, arg: &IrTerm 'm) -> () {
  match arg.data {
    tuple_t elems => {
      if callee_expects_single_param id {
        if elems.size () == 0 {
          p.write "std::monostate()";
        } else {
          p.print_term (arg);
        }
        return ();
      }
      let n = elems.size ();
      for i in Range::mk (0, n) {
        if i > 0 { p.write ", "; }
        let e = elems.get i;
        p.print_term &e;
      }
      ()
    },
    _ => p.print_term (arg)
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
  let cur = match fun_term.typ {
    some ty => ty,
    none _ => return *types
  };
  for t in types {
    let is_reg = match cur.data {
      forall_t fa => {
        let r = fa.param.kind.is_region_kind ();
        cur <- fa.body.get ();
        r
      },
      _ => false
    };
    if !is_reg {
      out.push t;
      ()
    }
  }
  out
}

fn print_app_type_term ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, term: &IrTerm 'm) -> () {
  let app_res = term.app_types p.mod_reg;
  let arg = app_res.0;
  let types = app_res.1;
  match arg.data {
    const_t _ => {
      p.write "static_cast<";
      print_types_bind (p, &types);
      p.write ">(";
      p.print_term &arg;
      p.write ")";
      return ();
    },
    _ => ()
  }
  p.print_term &arg;
  let filtered = filter_non_region_type_args (p.mod_reg, &arg, &types);
  if filtered.size () > 0 {
    p.write "<";
    print_types_bind (p, &filtered);
    p.write ">";
  }
}

fn print_app_term_term ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, term: &IrTerm 'm) -> () {
  let app_res = term.app_args p.mod_reg;
  let id = app_res.0;
  let types = filter_non_region_type_args (p.mod_reg, &id, &(app_res.1));
  let arg = app_res.2;

  match id.data {
    var_t vname => {
      let vv = vname.name;
      if vv == "ifthen" || vv == "ifelse" {
        let is_ifelse = vv == "ifelse";
        let min_args = if is_ifelse { 3 } else { 2 };
        match arg.data {
          tuple_t elems => {
            if elems.size () >= min_args {
              let cond = elems.get 0;
              let then_term = elems.get 1;
              p.write "if (";
              let old_last = p.last_term;
              p.last_term <- false;
              p.print_term &cond;
              p.last_term <- old_last;
              p.write ") ";
              p.print_term &then_term;
              if is_ifelse {
                let else_term = elems.get 2;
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
                  p.print_term &else_term;
                }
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
              p.print_term &e0;
              p.write ")";
              p.print_term &id;
              p.write "(";
              if en == 2 {
                let e1 = elems.get 1;
                p.print_term &e1;
              } else {
                let rest = Vec::mk p.mod_reg;
                for i in Range::mk (1, en) {
                  rest.push (elems.get i);
                }
                let rest_tuple = IrTerm::new_tuple rest;
                p.print_term &rest_tuple;
              }
              p.write ")";
              return ();
            }
          },
          _ => ()
        }
        p.print_term &id;
        p.write "(";
        p.print_term &arg;
        p.write ")";
        return ();
      }

      let sep_pos = rfind_colon_colon vv;
      if sep_pos >= 0 {
        let trait_name = vv.substr (0, sep_pos);
        let method_name = vv.substr (sep_pos + 2, vv.size () - (sep_pos + 2));
        match p.find_trait_decl trait_name {
          some td_ => {
            let trait_arity = 1;
            match td_.data {
              trait_decl tr => {
                for tp in tr.type_params {
                  match tp.kind {
                    region_kind _ => (),
                    _ => { trait_arity <- trait_arity + 1; }
                  }
                }
              },
              _ => ()
            }
            let tn = types.size ();
            let trait_args = Vec::mk p.mod_reg;
            let method_args = Vec::mk p.mod_reg;
            for ti in Range::mk (0, tn) {
              if ti < trait_arity {
                trait_args.push (types.get ti);
              } else {
                method_args.push (types.get ti);
              }
            }
            p.write "::";
            let tc = trait_cpp_name (p.mod_reg, td_.module_id, trait_name);
            p.write tc;
            p.write "<";
            print_types_bind (p, &trait_args);
            p.write ">::";
            if method_args.size () > 0 {
              p.write "template ";
              p.write method_name;
              p.write "<";
              print_types_bind (p, &method_args);
              p.write ">";
            } else {
              p.write method_name;
            }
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
                for ti in Range::mk (0, arity) {
                  type_args.push (types.get ti);
                }
                for ti in Range::mk (arity, tn) {
                  method_args.push (types.get ti);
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

  p.print_term &id;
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

fn print_let_term ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, term: &IrTerm 'm) -> () {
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
          p.print_term (val_term);
          p.var_destination <- old_dest;
          p.last_term <- old_last;
        } else {
          p.write "(void)(";
          p.print_term (val_term);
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
          p.print_type &vt;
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
        p.print_term (val_term);
        p.var_destination <- old_dest;
        p.last_term <- old_last;
      } else {
        p.write " = ";
        p.print_term (val_term);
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

fn print_match_term ['m: Region, 'o: Region](p: &CppPrinter 'm 'o, term: &IrTerm 'm) -> () {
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
      p.print_term (c.term.as_raw ());
      p.last_term <- old_last;
      p.write ";\n";

      let dest_s = p.var_destination;
      let is_returning = p.last_term && dest_s.empty ();
      let non_returning = !is_returning;
      let arms = c.arms;
      let n = arms.size ();
      let has_default = false;
      for i in Range::mk (0, n) {
        let arm = arms.get i;
        let arm_body: &IrTerm 'm = arm.body.as_raw ();
        if arm.tag == "_" {
          has_default <- true;
          if i == 0 {
            p.write "{\n";
          } else {
            p.write "else {\n";
          }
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
              p.write "[[maybe_unused]] auto ";
            } else {
              p.write "[[maybe_unused]] auto &";
            }
            p.write arm.arg;
            p.write " = std::get<";
            p.out.append_i64 idx;
            p.write ">(";
            p.write variant_id;
            p.write ");\n";
          }
        }
        let arm_is_var = match arm_body.data {
          var_t _ => true,
          _ => false
        };
        if non_returning && dest_s.empty () && arm_is_var {
          p.write "(void)";
        }
        p.print_term (arm_body);
        p.write ";\n}\n";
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

impl ['m: Region, 'o: Region] CppPrinter 'm 'o {
fn print_projection_term(p: &Self, term: &IrTerm 'm) -> () {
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
            p.print_term (c.term.as_raw ());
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
                p.print_term (c.term.as_raw ());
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
            p.print_term (c.term.as_raw ());
            p.write ")";
            return ();
          }
        },
        _ => ()
      }

      p.write "std::get<";
      p.write c.label;
      p.write ">(";
      p.print_term (c.term.as_raw ());
      p.write ")";
    },
    _ => ()
  }
}

fn print_lambda_term(p: &Self, term: &IrTerm 'm) -> () {
  let fn_res = term.to_function p.mod_reg;
  let tvars = fn_res.0;
  let args = fn_res.1;
  let body = fn_res.2;

  p.write "[&]";
  let tn = tvars.size ();
  if tn > 0 {
    p.write "<";
    for ti in Range::mk (0, tn) {
      if ti > 0 { p.write ", "; }
      let tp = tvars.get ti;
      p.write "typename ";
      p.write tp.var;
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
    for ai in Range::mk (0, an) {
      if ai > 0 { p.write ", "; }
      let a = args.get ai;
      p.print_type (&(a.typ));
      p.write " ";
      let cid = p.to_id a.id;
      p.write cid;
    }
  }
  p.write ")";

  let old_last = p.last_term;
  p.last_term <- true;
  p.print_term &body;
  p.last_term <- old_last;
}

fn resolve_injection_tag_type(
  p: &Self,
  variant_type: &IrType 'm,
  tag_index: Optional i64
) -> Optional (IrType 'm) {
  let idx = match tag_index {
    some i => i,
    none _ => return Optional::none ()
  };
  let vname = variant_type.base_name ();
  if vname == "" {
    return Optional::none ();
  }
  let vd = match p.find_decl vname {
    some d => d,
    none _ => return Optional::none ()
  };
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
            let tag_type: IrType 'm = tag.typ.get ();
            let vargs = variant_type.app_args p.mod_reg;
            let pn = vparams.size ();
            let an = vargs.size ();
            let pi = 0;
            for pi < pn && pi < an {
              let vp = vparams.get pi;
              let va = vargs.get pi;
              tag_type <- tag_type.substitute_var (p.mod_reg, vp, &va);
              pi <- pi + 1;
            }
            return Optional::some tag_type;
          }
          ()
        },
        _ => ()
      }
    },
    _ => ()
  }
  Optional::none ()
}

fn print_term(p: &Self, term: &IrTerm 'm) -> () {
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
      p.print_term (a.ret.as_raw ());
      p.position <- old_pos;
      p.write " = ";
      p.print_term (a.arg.as_raw ());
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
      for i in Range::mk (0, n) {
        let t = terms.get i;
        if i + 1 == n {
          p.print_term &t;
          p.write ";}\n";
        } else {
          let old_last = p.last_term;
          p.last_term <- false;
          p.print_term &t;
          p.write ";\n";
          p.last_term <- old_last;
        }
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
      p.print_type (&(inj.variant_type));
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
          let old_pos = p.position;
          p.position <- variant { Position bind_position = () };
          match p.resolve_injection_tag_type (&(inj.variant_type), inj.tag_index) {
            some tag_type => p.print_type &tag_type,
            none _ => match val_term.typ {
              some vt => p.print_type &vt,
              none _ => ()
            }
          }
          p.position <- old_pos;
        },
        _ => ()
      }
      p.print_term (val_term);
      p.write ")";
      restore_last_term (p, was_last);
    },
    lambda _ => {
      let was_last = emit_last_term_prefix p;
      p.print_lambda_term (term);
      restore_last_term (p, was_last);
    },
    type_abs _ => {
      let was_last = emit_last_term_prefix p;
      p.print_lambda_term (term);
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
      p.print_projection_term (term);
      restore_last_term (p, was_last);
    },
    return_t r => {
      let old_last = p.last_term;
      p.last_term <- false;
      p.write "return ";
      p.print_term (r.as_raw ());
      p.write ";";
      p.last_term <- old_last;
    },
    loop_t body => {
      let old_last = p.last_term;
      p.last_term <- false;
      p.write "while (true) ";
      p.print_term (body.as_raw ());
      p.last_term <- old_last;
    },
    region_t r => {
      p.write "{\nbapel::ArenaRegion __arena_";
      p.write r.name;
      p.write "(\"";
      p.write r.name;
      p.write "\", ";
      if r.parent == "Global" {
        p.write "&bapel::global_region()";
      } else {
        p.write r.parent;
      }
      p.write ");\nbapel::Region* ";
      p.write r.name;
      p.write " = &__arena_";
      p.write r.name;
      p.write ".region;\n";
      p.print_term (r.body.as_raw ());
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
      for i in Range::mk (0, n) {
        if i > 0 { p.write ", "; }
        let e = elems.get i;
        p.print_term &e;
      }
      p.write ")";
      restore_last_term (p, was_last);
    },
    struct_t values => {
      let was_last = emit_last_term_prefix p;
      p.write "{";
      let n = values.size ();
      for i in Range::mk (0, n) {
        if i > 0 { p.write ", "; }
        let lv = values.get i;
        p.write ".";
        p.write lv.label;
        p.write " = ";
        p.print_term (lv.value.as_raw ());
      }
      p.write "}";
      restore_last_term (p, was_last);
    },
    var_t v => {
      let was_last = emit_last_term_prefix p;
      let cid = p.to_id v.name;
      let is_root_ns = cid.starts_with "::modules::";
      if !is_root_ns && !(v.module_id.empty ()) && v.module_id != "__unresolved" && v.name != "main" {
        write_module_qualified (p, v.module_id, v.is_internal, cid);
      } else {
        p.write cid;
      }
      restore_last_term (p, was_last);
    }
  }
  ()
}
}
