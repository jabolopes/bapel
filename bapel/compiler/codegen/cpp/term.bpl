implements bapel.compiler.codegen.cpp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
  bapel.string
}

fn callee_expects_single_param(id: &IrTerm) -> bool {
  let t = match id.typ {
    some ty => ty,
    none _ => return false
  };
  let body = t.forall_body ();
  if body.data is fun_t fn_t {
    let arg_t = fn_t.arg.as_raw ();
    return !(arg_t.data is tuple_t);
  }
  false
}

fn count_non_region_alias_vars(t: &IrType) -> i64 {
  match t.data {
    lambda_t l => {
      let rest = count_non_region_alias_vars (l.body.as_raw ());
      if l.kind.is_region_kind () { rest } else { rest + 1 }
    },
    _ => 0
  }
}

fn decl_arity(d: &IrDecl) -> i64 {
  match d.data {
    name_decl nd => count_non_region_kind_args &nd.kind,
    alias_decl ad => count_non_region_alias_vars &ad.typ,
    _ => 0
  }
}

fn is_type_abs_term(t: &IrTerm) -> bool {
  t.data is type_abs
}

scope ['m: Region] {
fn count_non_region_kind_args(k: &IrKind 'm) -> i64 {
  match *k {
    arrow_kind ak => {
      let lk: IrKind 'm = ak.left.get ();
      let rk: IrKind 'm = ak.right.get ();
      let rest = count_non_region_kind_args &rk;
      if lk.is_region_kind () { rest } else { rest + 1 }
    },
    _ => 0
  }
}

fn filter_non_region_type_args(mod_reg: RegionHandle 'm, fun_term: &IrTerm 'm, types: &Vec 'm (IrType 'm)) -> Vec 'm (IrType 'm) {
  let out = Vec.mk mod_reg;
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
    }
  }
  out
}

fn find_field_name(fields: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> String 'm {
  for f in fields {
    if f.id == *label {
      return f.id;
    }
  }
  if parse_i64 (*label) is some idx && idx >= 0 && idx < fields.size () {
    let f = fields.get idx;
    return f.id;
  }
  let empty: String 'm = "";
  empty
}

fn find_tag_index(tags: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> i64 {
  let n = tags.size ();
  for i in Range.mk (0, n) {
    let tag = tags.get i;
    if tag.id == *label {
      return i;
    }
  }
  0 - 1
}
}

scope ['m: Region, 'o: Region] {
impl CppPrinter 'm 'o {
fn emit_last_term_prefix(self: &Self) -> bool {
  let was_last = self.last_term;
  if was_last {
    let dest = self.var_destination;
    if dest.empty () {
      self.write "return ";
    } else {
      self.write dest;
      self.write " = ";
    }
    self.last_term <- false;
  }
  was_last
}

fn restore_last_term(self: &Self, was_last: bool) -> () {
  if was_last {
    self.last_term <- true;
  }
  ()
}

fn print_types_bind(self: &Self, types: &Vec 'm (IrType 'm)) -> () {
  let old_pos = self.position;
  self.position <- variant { Position bind_position = () };
  let n = types.size ();
  for i in Range.mk (0, n) {
    if i > 0 { self.write ", "; }
    let t = types.get i;
    self.print_type &t;
  }
  self.position <- old_pos;
}

fn print_arg_terms_for_callee(self: &Self, id: &IrTerm 'm, arg: &IrTerm 'm) -> () {
  match arg.data {
    tuple_t elems => {
      if callee_expects_single_param id {
        if elems.size () == 0 {
          self.write "std::monostate()";
        } else {
          self.print_term arg;
        }
        return ();
      }
      let n = elems.size ();
      for i in Range.mk (0, n) {
        if i > 0 { self.write ", "; }
        let e = elems.get i;
        self.print_term &e;
      }
      ()
    },
    _ => self.print_term arg
  }
}

fn print_app_type_term(self: &Self, term: &IrTerm 'm) -> () {
  let (arg, types) = term.app_types self.mod_reg;
  if arg.data is const_t {
    self.write "static_cast<";
    self.print_types_bind &types;
    self.write ">(";
    self.print_term &arg;
    self.write ")";
    return ();
  }
  self.print_term &arg;
  let filtered = filter_non_region_type_args (self.mod_reg, &arg, &types);
  if filtered.size () > 0 {
    self.write "<";
    self.print_types_bind &filtered;
    self.write ">";
  }
}

fn print_app_term_term(self: &Self, term: &IrTerm 'm) -> () {
  let (id, raw_types, arg) = term.app_args self.mod_reg;
  let types = filter_non_region_type_args (self.mod_reg, &id, &raw_types);

  if id.data is var_t vname {
    let vv = vname.name;
    if is_operator vv {
      if arg.data is tuple_t elems {
        let en = elems.size ();
        if en > 0 {
          self.write "(";
          let e0 = elems.get 0;
          self.print_term &e0;
          self.write ")";
          self.print_term &id;
          self.write "(";
          if en == 2 {
            let e1 = elems.get 1;
            self.print_term &e1;
          } else {
            let rest = Vec.mk self.mod_reg;
            for i in Range.mk (1, en) {
              rest.push (elems.get i);
            }
            let rest_tuple = IrTerm.new_tuple (rest, term.pos);
            self.print_term &rest_tuple;
          }
          self.write ")";
          return ();
        }
      }
      self.print_term &id;
      self.write "(";
      self.print_term &arg;
      self.write ")";
      return ();
    }

    let sep_pos = rfind_colon_colon vv;
    if sep_pos >= 0 {
      let trait_name = vv.substr (0, sep_pos);
      let method_name = vv.substr (sep_pos + 2, vv.size () - (sep_pos + 2));
      if self.find_trait_decl trait_name is some td_ {
        let trait_arity = 1;
        if td_.data is trait_decl tr {
          for tp in tr.type_params {
            if !(tp.kind is region_kind) {
              trait_arity <- trait_arity + 1;
            }
          }
        }
        let tn = types.size ();
        let trait_args = Vec.mk self.mod_reg;
        let method_args = Vec.mk self.mod_reg;
        for ti in Range.mk (0, tn) {
          if ti < trait_arity {
            trait_args.push (types.get ti);
          } else {
            method_args.push (types.get ti);
          }
        }
        let tc = trait_cpp_name (self.mod_reg, td_.module_id, trait_name);
        format (self, "::{tc}<");
        self.print_types_bind &trait_args;
        self.write ">::";
        if method_args.size () > 0 {
          format (self, "template {method_name}<");
          self.print_types_bind &method_args;
          self.write ">";
        } else {
          self.write method_name;
        }
        self.write "(";
        self.print_arg_terms_for_callee (&id, &arg);
        self.write ")";
        return ();
      }

      if self.find_decl trait_name is some d && d.is_type_decl () {
        let arity = decl_arity &d;
        let tn = types.size ();
        if tn >= arity {
          let type_args = Vec.mk self.mod_reg;
          let method_args = Vec.mk self.mod_reg;
          for ti in Range.mk (0, arity) {
            type_args.push (types.get ti);
          }
          for ti in Range.mk (arity, tn) {
            method_args.push (types.get ti);
          }
          let mapped_type = inherent_cpp_name (self.mod_reg, d.module_id, trait_name);
          self.write "::";
          self.write mapped_type;
          if arity > 0 {
            self.write "<";
            self.print_types_bind &type_args;
            self.write ">";
          }
          self.write "::";
          self.write method_name;
          if method_args.size () > 0 {
            self.write "<";
            self.print_types_bind &method_args;
            self.write ">";
          }
          self.write "(";
          self.print_arg_terms_for_callee (&id, &arg);
          self.write ")";
          return ();
        }
      }
    }
  }

  self.print_term &id;
  if id.data is var_t vname && !is_operator vname.name && types.size () > 0 {
    self.write "<";
    self.print_types_bind &types;
    self.write ">";
  }
  self.write "(";
  self.print_arg_terms_for_callee (&id, &arg);
  self.write ")";
}

fn print_let_term(self: &Self, term: &IrTerm 'm) -> () {
  if term.data is let_t c {
    let val_term: &IrTerm 'm = c.value.as_raw ();
    if c.var == "_" {
      if is_cpp_statement val_term {
        let old_dest = self.var_destination;
        let old_last = self.last_term;
        let empty_dest: String 'm = "";
        self.var_destination <- empty_dest;
        self.last_term <- false;
        self.print_term val_term;
        self.var_destination <- old_dest;
        self.last_term <- old_last;
      } else {
        self.write "(void)(";
        self.print_term val_term;
        self.write ")";
      }
      return ();
    }
    let auto_flag = is_type_abs_term val_term;
    let old_auto = self.auto_type;
    let old_pos = self.position;
    self.auto_type <- auto_flag;
    self.position <- variant { Position bind_position = () };
    if c.var_type is some vt {
      self.print_type &vt;
      self.write " ";
    }
    let cname = self.to_id c.var;
    self.write cname;
    self.auto_type <- old_auto;
    self.position <- old_pos;

    if is_cpp_statement val_term {
      let old_dest = self.var_destination;
      let old_last = self.last_term;
      self.var_destination <- cname;
      self.last_term <- true;
      self.write ";\n";
      self.print_term val_term;
      self.var_destination <- old_dest;
      self.last_term <- old_last;
    } else {
      self.write " = ";
      self.print_term val_term;
    }
  }
}

fn print_match_term(self: &Self, term: &IrTerm 'm) -> () {
  if term.data is match_t c {
    let scrut = c.term.as_raw ();
    if scrut.typ is some st && st.data is name_t sn && sn.name == "bool" {
      let arms = c.arms;
      let n = arms.size ();
      if n == 2 {
        let a0 = arms.get 0;
        let a1 = arms.get 1;
        if a0.tag == "true_t" && (a1.tag == "false_t" || a1.tag == "_") {
          let then_term: &IrTerm 'm = a0.body.as_raw ();
          let else_term: &IrTerm 'm = a1.body.as_raw ();
          self.write "if (";
          let old_last = self.last_term;
          self.last_term <- false;
          self.print_term scrut;
          self.last_term <- old_last;
          self.write ") ";
          self.print_term then_term;
          let is_empty_else = false;
          if else_term.data is block bterms && bterms.size () == 1 {
            let only = bterms.get 0;
            if only.data is tuple_t telems && telems.size () == 0 {
              is_empty_else <- true;
            }
          }
          if else_term.data is tuple_t telems && telems.size () == 0 {
            is_empty_else <- true;
          }
          let dest_s = self.var_destination;
          let is_value_if = self.last_term || !(dest_s.empty ());
          if !is_empty_else || is_value_if {
            self.write " else ";
            self.print_term else_term;
          }
          return ();
        }
      }
      // General bool match (e.g. false_t first, or single _ arm)
      let dest_s = self.var_destination;
      let is_returning = self.last_term && dest_s.empty ();
      let non_returning = !is_returning;
      let has_default = false;
      for i in Range.mk (0, n) {
        let arm = arms.get i;
        let arm_body: &IrTerm 'm = arm.body.as_raw ();
        if arm.tag == "_" {
          has_default <- true;
          if i == 0 { self.write "{\n"; } else { self.write "else {\n"; }
        } else {
          if i == 0 { self.write "if ("; } else { self.write "else if ("; }
          if arm.tag == "false_t" { self.write "!("; }
          let old_last = self.last_term;
          self.last_term <- false;
          self.print_term scrut;
          self.last_term <- old_last;
          if arm.tag == "false_t" { self.write ")"; }
          self.write ") {\n";
        }
        if non_returning && dest_s.empty () && arm_body.data is var_t {
          self.write "(void)";
        }
        self.print_term arm_body;
        self.write ";\n}\n";
      }
      if !has_default && !non_returning {
        if n > 0 { self.write "else { __builtin_unreachable(); }\n"; }
        else { self.write "__builtin_unreachable();\n"; }
      }
      return ();
    }
    let variant_id = self.gen_id "v";
    format (self, "{{\nauto &{variant_id} = ");
    let old_last = self.last_term;
    self.last_term <- false;
    self.print_term (c.term.as_raw ());
    self.last_term <- old_last;
    self.write ";\n";

    let dest_s = self.var_destination;
    let is_returning = self.last_term && dest_s.empty ();
    let non_returning = !is_returning;
    let arms = c.arms;
    let n = arms.size ();
    let has_default = false;
    for i in Range.mk (0, n) {
      let arm = arms.get i;
      let arm_body: &IrTerm 'm = arm.body.as_raw ();
      if arm.tag == "_" {
        has_default <- true;
        if i == 0 {
          self.write "{\n";
        } else {
          self.write "else {\n";
        }
      } else {
        let idx = match arm.index {
          some i => i,
          none _ => 0
        };
        if i == 0 {
          format (self, "if ({variant_id}.index() == {idx}) {{\n");
        } else {
          format (self, "else if ({variant_id}.index() == {idx}) {{\n");
        }
        if arm.arg != "_" {
          let carg = self.to_id arm.arg;
          if arm.by_ref {
            format (self, "[[maybe_unused]] auto {carg} = &std::get<{idx}>({variant_id});\n");
          } else {
            format (self, "[[maybe_unused]] auto {carg} = std::get<{idx}>({variant_id});\n");
          }
        }
      }
      let arm_is_var = arm_body.data is var_t;
      if non_returning && dest_s.empty () && arm_is_var {
        self.write "(void)";
      }
      self.print_term arm_body;
      self.write ";\n}\n";
    }
    if !has_default && !non_returning {
      if n > 0 {
        self.write "else { __builtin_unreachable(); }\n";
      } else {
        self.write "__builtin_unreachable();\n";
      }
    }
    self.write "}";
  }
}

fn print_projection_term(p: &Self, term: &IrTerm 'm) -> () {
  if term.data is projection c {
    let obj_type = match c.reduced_type {
      some rt => rt,
      none _ => match term.typ {
        some tt => tt,
        none _ => IrType.new_name ""
      }
    };
    if obj_type.data is mu_t m {
      obj_type <- m.body.get ();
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
        if parse_i64 c.label is some idx && idx >= 0 && idx < elems.size () {
          format (p, "std::get<{idx}>(");
          p.print_term (c.term.as_raw ());
          p.write ")";
          return ();
        }
      },
      variant_t tags => {
        let idx = find_tag_index (&tags, &(c.label));
        if idx >= 0 {
          format (p, "std::get<{idx}>(");
          p.print_term (c.term.as_raw ());
          p.write ")";
          return ();
        }
      },
      _ => ()
    }

    format (p, "std::get<{c.label}>(");
    p.print_term (c.term.as_raw ());
    p.write ")";
  }
}

fn print_lambda_term(p: &Self, term: &IrTerm 'm) -> () {
  let by_ref = false;
  let caps = Vec.mk p.mod_reg;
  let cur = term;
  for cur.data is type_abs ta {
    cur <- ta.body.as_raw ();
  }
  if cur.data is lambda l {
    by_ref <- l.capture_by_ref;
    caps <- l.captures;
  }
  let (tvars, args, body) = term.to_function p.mod_reg;

  let has_val_cap = false;
  if by_ref {
    p.write "[&]";
  } else {
    p.write "[";
    let cn = caps.size ();
    for ci in Range.mk (0, cn) {
      if ci > 0 { p.write ", "; }
      let cap = caps.get ci;
      if cap.by_ref {
        p.write "&";
      } else {
        has_val_cap <- true;
      }
      p.write (p.to_id cap.var);
    }
    p.write "]";
  }
  let non_reg_tvars = Vec.mk p.mod_reg;
  for tp in tvars {
    if !(tp.kind.is_region_kind ()) {
      non_reg_tvars.push tp;
    }
  }
  let tn = non_reg_tvars.size ();
  if tn > 0 {
    p.write "<";
    for ti in Range.mk (0, tn) {
      if ti > 0 { p.write ", "; }
      let tp = non_reg_tvars.get ti;
      format (p, "typename __bpl_T_{tp.var}");
    }
    p.write ">";
  }

  let an = args.size ();
  let argless = false;
  if an == 1 {
    let a0 = args.get 0;
    if a0.typ.data is tuple_t elems && elems.size () == 0 {
      argless <- true;
    }
  }

  p.write "(";
  if !argless {
    for ai in Range.mk (0, an) {
      if ai > 0 { p.write ", "; }
      let a = args.get ai;
      p.print_type (&(a.typ));
      p.write " ";
      let cid = p.to_id a.id;
      p.write cid;
    }
  }
  p.write ")";
  if !by_ref && has_val_cap {
    p.write " mutable";
  }

  let old_last = p.last_term;
  let old_dest = p.var_destination;
  p.last_term <- true;
  p.var_destination <- "";
  p.print_term &body;
  p.last_term <- old_last;
  p.var_destination <- old_dest;
}

fn resolve_injection_tag_type(
  p: &Self,
  variant_type: &IrType 'm,
  tag_index: Optional i64
) -> Optional (IrType 'm) {
  let idx = match tag_index {
    some i => i,
    none _ => return Optional.none ()
  };
  let vname = variant_type.base_name ();
  if vname == "" {
    return Optional.none ();
  }
  let vd = match p.find_decl vname {
    some d => d,
    none _ => return Optional.none ()
  };
  if vd.data is alias_decl ad {
    let vparams = ad.typ.lambda_vars p.mod_reg;
    let vbody = ad.typ.lambda_body ();
    let mu_var: Optional (String 'm) = Optional.none ();
    if vbody.data is mu_t m {
      mu_var <- Optional.some m.var;
      vbody <- m.body.get ();
    }
    if vbody.data is variant_t tags && idx >= 0 && idx < tags.size () {
      let tag = tags.get idx;
      let tag_type: IrType 'm = tag.typ.get ();
      if mu_var is some mv {
        tag_type <- tag_type.substitute_var (p.mod_reg, mv, variant_type);
      }
      let vargs = variant_type.app_args p.mod_reg;
      let pn = vparams.size ();
      let an = vargs.size ();
      let limit = if pn < an { pn } else { an };
      for pi in Range.mk (0, limit) {
        let vp = vparams.get pi;
        let va = vargs.get pi;
        tag_type <- tag_type.substitute_var (p.mod_reg, vp, &va);
      }
      return Optional.some tag_type;
    }
  }
  Optional.none ()
}

fn print_term(p: &Self, term: &IrTerm 'm) -> () {
  match term.data {
    app_type _ => {
      let was_last = p.emit_last_term_prefix ();
      p.print_app_type_term term;
      p.restore_last_term was_last;
    },
    app_term _ => {
      if is_cpp_statement term {
        p.print_app_term_term term;
      } else {
        let was_last = p.emit_last_term_prefix ();
        p.print_app_term_term term;
        p.restore_last_term was_last;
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
      for i in Range.mk (0, n) {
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
      let was_last = p.emit_last_term_prefix ();
      match lit {
        int_lit v => {
          p.out.append_i64 v;
        },
        float_lit fl => {
          format (p, "{fl.integer}.{fl.decimal}");
        },
        rune_lit r => {
          format (p, "'{r}'");
        },
        str_lit s => {
          format (p, "\"{s}\"");
        }
      }
      p.restore_last_term was_last;
    },
    injection inj => {
      let was_last = p.emit_last_term_prefix ();
      p.print_type (&(inj.variant_type));
      p.write "(";
      if inj.tag_index is some idx {
        format (p, "std::in_place_index<{idx}>, ");
      }
      let val_term = inj.value.as_raw ();
      if val_term.data is struct_t st_data && st_data.type_name is none {
        let old_pos = p.position;
        p.position <- variant { Position bind_position = () };
        match {
          p.resolve_injection_tag_type (&(inj.variant_type), inj.tag_index) is some tag_type => p.print_type &tag_type,
          val_term.typ is some vt => p.print_type &vt,
          _ => ()
        }
        p.position <- old_pos;
      }
      p.print_term val_term;
      p.write ")";
      p.restore_last_term was_last;
    },
    lambda _ => {
      let was_last = p.emit_last_term_prefix ();
      p.print_lambda_term term;
      p.restore_last_term was_last;
    },
    type_abs _ => {
      let was_last = p.emit_last_term_prefix ();
      p.print_lambda_term term;
      p.restore_last_term was_last;
    },
    let_t _ => {
      let old_last = p.last_term;
      p.last_term <- false;
      p.print_let_term term;
      p.last_term <- old_last;
    },
    match_t _ => {
      p.print_match_term term;
    },
    projection _ => {
      let was_last = p.emit_last_term_prefix ();
      p.print_projection_term term;
      p.restore_last_term was_last;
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
      format (p, "{{\nbapel::ArenaRegion __arena_{r.name}(\"{r.name}\", ");
      if r.parent == "Global" {
        p.write "&bapel::global_region()";
      } else {
        p.write r.parent;
      }
      format (p, ");\nbapel::Region* {r.name} = &__arena_{r.name}.region;\n");
      p.print_term (r.body.as_raw ());
      p.write "\n}";
    },
    break_t _ => {
      p.write "break;";
    },
    continue_t _ => {
      p.write "continue;";
    },
    tuple_t elems => {
      let was_last = p.emit_last_term_prefix ();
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
      for i in Range.mk (0, n) {
        if i > 0 { p.write ", "; }
        let e = elems.get i;
        p.print_term &e;
      }
      p.write ")";
      p.restore_last_term was_last;
    },
    struct_t s => {
      let was_last = p.emit_last_term_prefix ();
      if s.type_name is some _ && term.typ is some st {
        p.print_type &st;
      }
      p.write "{";
      let n = s.values.size ();
      for i in Range.mk (0, n) {
        if i > 0 { p.write ", "; }
        let lv = s.values.get i;
        format (p, ".{lv.label} = ");
        p.print_term (lv.value.as_raw ());
      }
      p.write "}";
      p.restore_last_term was_last;
    },
    var_t v => {
      let was_last = p.emit_last_term_prefix ();
      let cid = p.to_id v.name;
      let is_root_ns = cid.starts_with "::modules::";
      if !is_root_ns && !(v.module_id.empty ()) && v.module_id != "__unresolved" && v.name != "main" {
        p.write_module_qualified (v.module_id, v.is_internal, cid);
      } else {
        p.write cid;
      }
      p.restore_last_term was_last;
    }
  }
  ()
}
}
}
