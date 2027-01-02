implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
}

scope ['m: Region] {
  pub type MatchArm ['e] = struct {
    tag: String 'm,
    arg: String 'm,
    body: 'm.MutPtr 'e,
    index: Optional i64,
    by_ref: bool
  }

  pub type Capture = struct {
    var: String 'm,
    by_ref: bool
  }

  pub type LabelValue ['e] = struct {
    label: String 'm,
    value: 'm.MutPtr 'e
  }

  pub type IrTermData ['e] = variant {
    app_term struct {
      fun: 'm.MutPtr 'e,
      arg: 'm.MutPtr 'e
    },
    app_type struct {
      fun: 'm.MutPtr 'e,
      arg: IrType 'm
    },
    assign struct {
      arg: 'm.MutPtr 'e,
      ret: 'm.MutPtr 'e
    },
    block Vec 'm 'e,
    const_t (IrLiteral 'm),
    injection struct {
      variant_type: IrType 'm,
      tag: String 'm,
      value: 'm.MutPtr 'e,
      tag_index: Optional i64
    },
    lambda struct {
      arg: FunctionArg 'm,
      arg_type: Optional (IrType 'm),
      body: 'm.MutPtr 'e,
      capture_by_ref: bool,
      captures: Vec 'm (Capture 'm),
      is_curried_arg: bool
    },
    let_t struct {
      var: String 'm,
      var_type: Optional (IrType 'm),
      value: 'm.MutPtr 'e
    },
    match_t struct {
      term: 'm.MutPtr 'e,
      arms: Vec 'm (MatchArm 'm 'e)
    },
    projection struct {
      term: 'm.MutPtr 'e,
      label: String 'm,
      reduced_type: Optional (IrType 'm)
    },
    return_t 'm.MutPtr 'e,
    loop_t 'm.MutPtr 'e,
    break_t (),
    continue_t (),
    region_t struct {
      name: String 'm,
      parent: String 'm,
      body: 'm.MutPtr 'e
    },
    struct_t struct { type_name: Optional (IrType 'm), values: Vec 'm (LabelValue 'm 'e) },
    tuple_t Vec 'm 'e,
    type_abs struct {
      param: TypeParam 'm (IrType 'm),
      body: 'm.MutPtr 'e
    },
    var_t (IrSymbol 'm)
  }

  pub type IrTerm = struct {
    data: IrTermData 'm (IrTerm 'm),
    typ: Optional (IrType 'm),
    pos: Pos 'm
  }

  impl IrTerm 'm {
    fn mk(data: IrTermData 'm (IrTerm 'm), typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      struct IrTerm { data = data, typ = typ, pos = pos }
    }

    fn new_var(id: String 'm, pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) var_t = IrSymbol.mk id },
        Optional.none (),
        pos
      )
    }

    fn new_const(lit: IrLiteral 'm, pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) const_t = lit },
        Optional.none (),
        pos
      )
    }

    fn new_tuple(elems: Vec 'm (IrTerm 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) tuple_t = elems },
        Optional.none (),
        pos
      )
    }

    fn new_unit(pos: Pos 'm) -> IrTerm 'm {
      IrTerm.new_tuple (Vec.empty (), pos)
    }

    fn new_app_term(reg: RegionHandle 'm, fun: IrTerm 'm, arg: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) app_term = struct IrTermData.app_term {
          fun = reg.alloc fun,
          arg = reg.alloc arg
        } },
        typ,
        pos
      )
    }

    fn new_app_type(reg: RegionHandle 'm, fun: IrTerm 'm, arg: IrType 'm, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) app_type = struct IrTermData.app_type {
          fun = reg.alloc fun,
          arg = arg
        } },
        typ,
        pos
      )
    }

    fn new_assign(reg: RegionHandle 'm, arg: IrTerm 'm, ret: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) assign = struct IrTermData.assign {
          arg = reg.alloc arg,
          ret = reg.alloc ret
        } },
        typ,
        pos
      )
    }

    fn new_block(terms: Vec 'm (IrTerm 'm), typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (variant { (IrTermData 'm (IrTerm 'm)) block = terms }, typ, pos)
    }

    fn new_injection(reg: RegionHandle 'm, 
      variant_type: IrType 'm,
      tag: String 'm,
      value: IrTerm 'm,
      tag_index: Optional i64,
      typ: Optional (IrType 'm),
      pos: Pos 'm
    ) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) injection = struct IrTermData.injection {
          variant_type = variant_type,
          tag = tag,
          value = reg.alloc value,
          tag_index = tag_index
        } },
        typ,
        pos
      )
    }

    fn new_lambda(reg: RegionHandle 'm, arg: FunctionArg 'm, body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.new_lambda_ex (reg, arg, body, false, typ, pos)
    }

    fn new_lambda_ex(reg: RegionHandle 'm, arg: FunctionArg 'm, body: IrTerm 'm, capture_by_ref: bool, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.new_lambda_full (reg, arg, body, capture_by_ref, Vec.mk reg, typ, pos)
    }

    fn new_lambda_full(reg: RegionHandle 'm, arg: FunctionArg 'm, body: IrTerm 'm, capture_by_ref: bool, captures: Vec 'm (Capture 'm), typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.new_lambda_all (reg, arg, body, capture_by_ref, captures, false, typ, pos)
    }

    fn new_lambda_all(reg: RegionHandle 'm, arg: FunctionArg 'm, body: IrTerm 'm, capture_by_ref: bool, captures: Vec 'm (Capture 'm), is_curried_arg: bool, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.new_lambda_opt (reg, arg.id, Optional.some arg.typ, body, capture_by_ref, captures, is_curried_arg, typ, pos)
    }

    fn new_lambda_opt(reg: RegionHandle 'm, arg_id: String 'm, arg_type: Optional (IrType 'm), body: IrTerm 'm, capture_by_ref: bool, captures: Vec 'm (Capture 'm), is_curried_arg: bool, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      let arg_typ_val = match arg_type {
        some t => t,
        none _ => IrType.new_unit ()
      };
      let arg = struct FunctionArg { id = arg_id, typ = arg_typ_val };
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) lambda = struct IrTermData.lambda {
          arg = arg,
          arg_type = arg_type,
          body = reg.alloc body,
          capture_by_ref = capture_by_ref,
          captures = captures,
          is_curried_arg = is_curried_arg
        } },
        typ,
        pos
      )
    }

    fn new_let(reg: RegionHandle 'm, 
      var: String 'm,
      var_type: Optional (IrType 'm),
      value: IrTerm 'm,
      typ: Optional (IrType 'm),
      pos: Pos 'm
    ) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) let_t = struct IrTermData.let_t {
          var = var,
          var_type = var_type,
          value = reg.alloc value
        } },
        typ,
        pos
      )
    }

    fn new_match(reg: RegionHandle 'm, term: IrTerm 'm, arms: Vec 'm (MatchArm 'm (IrTerm 'm)), typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) match_t = struct IrTermData.match_t {
          term = reg.alloc term,
          arms = arms
        } },
        typ,
        pos
      )
    }

    fn new_projection(reg: RegionHandle 'm, 
      term: IrTerm 'm,
      label: String 'm,
      reduced_type: Optional (IrType 'm),
      typ: Optional (IrType 'm),
      pos: Pos 'm
    ) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) projection = struct IrTermData.projection {
          term = reg.alloc term,
          label = label,
          reduced_type = reduced_type
        } },
        typ,
        pos
      )
    }

    fn new_return(reg: RegionHandle 'm, expr: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) return_t = reg.alloc expr },
        typ,
        pos
      )
    }

    fn new_struct(values: Vec 'm (LabelValue 'm (IrTerm 'm)), typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.new_named_struct (Optional.none (), values, typ, pos)
    }

    fn new_named_struct(type_name: Optional (IrType 'm), values: Vec 'm (LabelValue 'm (IrTerm 'm)), typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (variant { (IrTermData 'm (IrTerm 'm)) struct_t = struct IrTermData.struct_t { type_name = type_name, values = values } }, typ, pos)
    }

    fn new_type_abs(reg: RegionHandle 'm, param: TypeParam 'm (IrType 'm), body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) type_abs = struct IrTermData.type_abs {
          param = param,
          body = reg.alloc body
        } },
        typ,
        pos
      )
    }

    fn new_loop(reg: RegionHandle 'm, body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (variant { (IrTermData 'm (IrTerm 'm)) loop_t = reg.alloc body }, typ, pos)
    }

    fn new_region(reg: RegionHandle 'm, name: String 'm, parent: String 'm, body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (
        variant { (IrTermData 'm (IrTerm 'm)) region_t = struct IrTermData.region_t {
          name = name,
          parent = parent,
          body = reg.alloc body
        } },
        typ,
        pos
      )
    }

    fn new_break(typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (variant { (IrTermData 'm (IrTerm 'm)) break_t = () }, typ, pos)
    }

    fn new_continue(typ: Optional (IrType 'm), pos: Pos 'm) -> IrTerm 'm {
      IrTerm.mk (variant { (IrTermData 'm (IrTerm 'm)) continue_t = () }, typ, pos)
    }

    fn app_types(self: &Self, reg: RegionHandle 'm) -> (IrTerm 'm, Vec 'm (IrType 'm)) {
      match self.data {
        app_type at => {
          let (fun, types) = IrTerm.app_types ['m] (at.fun.as_raw (), reg);
          types.push at.arg;
          (fun, types)
        },
        _ => (*self, Vec.mk reg)
      }
    }

    fn app_args(self: &Self, reg: RegionHandle 'm) -> (IrTerm 'm, Vec 'm (IrType 'm), IrTerm 'm) {
      match self.data {
        app_term at => {
          let (fun, types) = IrTerm.app_types ['m] (at.fun.as_raw (), reg);
          (fun, types, at.arg.get ())
        },
        _ => (*self, Vec.empty (), IrTerm.new_tuple (Vec.empty (), self.pos))
      }
    }

    fn to_function(self: &Self, reg: RegionHandle 'm) -> (Vec 'm (TypeParam 'm (IrType 'm)), Vec 'm (FunctionArg 'm), IrTerm 'm) {
      let tvars = Vec.mk reg;
      let args = Vec.mk reg;
      let cur = *self;
      for cur.data is type_abs ta {
        tvars.push ta.param;
        cur <- ta.body.get ();
      }
      for cur.data is lambda l {
        args.push l.arg;
        cur <- l.body.get ();
      }
      (tvars, args, cur)
    }

    fn write_compact(self: &Self, sb: &StringBuilder) -> () {
      let has_t = self.typ is some;
      if has_t { sb.append "("; () }
      match self.data {
        app_term c => {
          IrTerm.write_compact (c.fun.as_raw (), sb);
          sb.append " ";
          IrTerm.write_compact (c.arg.as_raw (), sb);
        },
        app_type c => {
          IrTerm.write_compact (c.fun.as_raw (), sb);
          sb.append " [";
          c.arg.format (sb, "");
          sb.append "]";
        },
        assign c => {
          IrTerm.write_compact (c.ret.as_raw (), sb);
          sb.append " <- ";
          IrTerm.write_compact (c.arg.as_raw (), sb);
        },
        block terms => {
          sb.append "{\n";
          for t in terms {
            sb.append "  ";
            t.write_compact sb;
            sb.append "\n";
          }
          sb.append "}";
        },
        const_t lit => match lit {
          int_lit v => {
            sb.append_i64 v;
          },
          float_lit _ => { sb.append "<float>"; () },
          rune_lit v => { sb.append v; () },
          str_lit v => { sb.append v; () }
        },
        injection c => {
          sb.append "variant{";
          c.variant_type.format (sb, "");
          sb.append " ";
          sb.append c.tag;
          sb.append " = ";
          IrTerm.write_compact (c.value.as_raw (), sb);
          sb.append "}";
        },
        lambda c => {
          sb.append "\\(";
          sb.append c.arg.id;
          sb.append ": ";
          c.arg.typ.format (sb, "");
          sb.append ") -> ";
          IrTerm.write_compact (c.body.as_raw (), sb);
        },
        let_t c => {
          sb.append "let ";
          sb.append c.var;
          if c.var_type is some vt {
            sb.append ": ";
            vt.format (sb, "");
          }
          sb.append " = ";
          IrTerm.write_compact (c.value.as_raw (), sb);
        },
        match_t c => {
          sb.append "case ";
          IrTerm.write_compact (c.term.as_raw (), sb);
          sb.append " {";
          for arm in c.arms {
            sb.append "\n  ";
            sb.append arm.tag;
            sb.append " ";
            if arm.by_ref { sb.append "&"; }
            sb.append arm.arg;
            sb.append " -> ";
            IrTerm.write_compact (arm.body.as_raw (), sb);
          }
          sb.append "}";
        },
        projection c => {
          IrTerm.write_compact (c.term.as_raw (), sb);
          sb.append ".";
          sb.append c.label;
        },
        return_t expr => {
          sb.append "return ";
          IrTerm.write_compact (expr.as_raw (), sb);
        },
        struct_t s => {
          sb.append "struct{";
          let n = s.values.size ();
          for i in Range.mk (0, n) {
            if i > 0 { sb.append ", "; () }
            let lv = s.values.get i;
            sb.append lv.label;
            sb.append " = ";
            IrTerm.write_compact (lv.value.as_raw (), sb);
          }
          sb.append "}";
        },
        tuple_t elems => {
          sb.append "(";
          let n = elems.size ();
          for i in Range.mk (0, n) {
            if i > 0 { sb.append ", "; () }
            let e: IrTerm 'm = elems.get i;
            e.write_compact sb;
          }
          sb.append ")";
        },
        type_abs c => {
          sb.append "/\\'";
          sb.append c.param.var;
          sb.append ". ";
          IrTerm.write_compact (c.body.as_raw (), sb);
        },
        var_t id => { sb.append id.name; () },
        loop_t b => {
          sb.append "loop ";
          IrTerm.write_compact (b.as_raw (), sb);
        },
        break_t _ => { sb.append "break"; () },
        continue_t _ => { sb.append "continue"; () },
        region_t r => {
          sb.append "region ";
          sb.append r.name;
          sb.append " : ";
          sb.append r.parent;
          sb.append " ";
          IrTerm.write_compact (r.body.as_raw (), sb);
        }
      }
      if self.typ is some t {
        sb.append ":";
        t.format (sb, "");
        sb.append ")";
      }
    }

    fn write_bpl ['r: Region](self: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r) -> () {
      let has_typ = self.typ is some;
      let term_needs_p = if !has_typ {
        false
      } else {
        match self.data {
        app_term _ => true,
        app_type _ => true,
        assign _ => true,
        injection _ => true,
        lambda _ => true,
        let_t _ => true,
        match_t _ => true,
        projection _ => true,
        return_t _ => true,
        type_abs _ => true,
        _ => false
      }
    };
    if term_needs_p {
      sb.append "(";
    }

    match self.data {
      app_term at => {
        let fun_is_lam = at.fun.is_set () && (at.fun.get ()).data is lambda;
        let arg_needs_p = if !(at.arg.is_set ()) {
          false
        } else {
          match (at.arg.get ()).data {
            app_term _ => true,
            lambda _ => true,
            _ => false
          }
        };
        if fun_is_lam { sb.append "("; () }
        if at.fun.is_set () {
          IrTerm.write_bpl ['m, 'r] (at.fun.as_raw (), reg, sb);
        }
        if fun_is_lam { sb.append ")"; () }
        sb.append " ";
        if arg_needs_p { sb.append "("; () }
        if at.arg.is_set () {
          IrTerm.write_bpl ['m, 'r] (at.arg.as_raw (), reg, sb);
        }
        if arg_needs_p { sb.append ")"; () }
        ()
      },
      app_type at => {
        if at.fun.is_set () {
          IrTerm.write_bpl ['m, 'r] (at.fun.as_raw (), reg, sb);
        }
        sb.append " [";
        at.arg.format (sb, "");
        sb.append "]";
      },
      assign a => {
        if a.ret.is_set () {
          IrTerm.write_bpl ['m, 'r] (a.ret.as_raw (), reg, sb);
        }
        sb.append " <- ";
        if a.arg.is_set () {
          IrTerm.write_bpl ['m, 'r] (a.arg.as_raw (), reg, sb);
        }
        ()
      },
      block terms => {
        sb.append "{\n";
        for t in terms {
          let tsb = StringBuilder.mk reg;
          t.write_bpl (reg, &tsb);
          let ts = tsb.freeze ();
          let tlen = ts.size ();
          let start = 0;
          for start < tlen {
            let pos = ts.find ("\n", start);
            sb.append "  ";
            if pos < 0 {
              let rem = ts.substr (start, tlen - start);
              sb.append rem;
              sb.append "\n";
              start <- tlen;
            } else {
              let line = ts.substr (start, pos - start + 1);
              sb.append line;
              start <- pos + 1;
            }
          }
        }
        sb.append "}";
      },
      const_t lit => {
        lit.format (sb, "");
      },
      injection inj => {
        let type_needs_p = match inj.variant_type.data {
          app_t _ => true,
          forall_t _ => true,
          fun_t _ => true,
          lambda_t _ => true,
          _ => false
        };
        sb.append "variant{";
        if type_needs_p { sb.append "("; () }
        inj.variant_type.format (sb, "");
        if type_needs_p { sb.append ")"; () }
        sb.append " ";
        sb.append inj.tag;
        sb.append " = ";
        if inj.value.is_set () {
          IrTerm.write_bpl ['m, 'r] (inj.value.as_raw (), reg, sb);
        }
        sb.append "}";
      },
      lambda l => {
        sb.append "\\(";
        sb.append l.arg.id;
        sb.append ": ";
        l.arg.typ.format (sb, "");
        sb.append ") -> ";
        if l.body.is_set () {
          IrTerm.write_bpl ['m, 'r] (l.body.as_raw (), reg, sb);
        }
        ()
      },
      let_t lt => {
        sb.append "let ";
        sb.append lt.var;
        if lt.var_type is some vt {
          sb.append ": ";
          vt.format (sb, "");
        }
        sb.append " = ";
        if lt.value.is_set () {
          IrTerm.write_bpl ['m, 'r] (lt.value.as_raw (), reg, sb);
        }
        ()
      },
      match_t m => {
        sb.append "case ";
        if m.term.is_set () {
          IrTerm.write_bpl ['m, 'r] (m.term.as_raw (), reg, sb);
        }
        sb.append " {";
        let n = m.arms.size ();
        if n == 1 {
          let arm = m.arms.get 0;
          sb.append " ";
          if arm.tag == "_" {
            sb.append "_ -> ";
          } else {
            sb.append arm.tag;
            sb.append " ";
            if arm.by_ref { sb.append "&"; }
            sb.append arm.arg;
            sb.append " -> ";
          }
          if arm.body.is_set () {
            IrTerm.write_bpl ['m, 'r] (arm.body.as_raw (), reg, sb);
          }
          sb.append " }";
        } else if n > 1 {
          sb.append "\n";
          for i in Range.mk (0, n) {
            if i > 0 { sb.append "\n"; () }
            sb.append "    ";
            let arm = m.arms.get i;
            if arm.tag == "_" {
              sb.append "_ -> ";
            } else {
              sb.append arm.tag;
              sb.append " ";
              if arm.by_ref { sb.append "&"; }
              sb.append arm.arg;
              sb.append " -> ";
            }
            if arm.body.is_set () {
              IrTerm.write_bpl ['m, 'r] (arm.body.as_raw (), reg, sb);
            }
          }
          sb.append "}";
        } else {
          sb.append "}";
        }
        ()
      },
      projection p => {
        if p.term.is_set () {
          IrTerm.write_bpl ['m, 'r] (p.term.as_raw (), reg, sb);
        }
        sb.append ".";
        sb.append p.label;
      },
      return_t r => {
        sb.append "return ";
        if r.is_set () {
          IrTerm.write_bpl ['m, 'r] (r.as_raw (), reg, sb);
        }
        ()
      },
      loop_t b => {
        sb.append "for ";
        if b.is_set () {
          IrTerm.write_bpl ['m, 'r] (b.as_raw (), reg, sb);
        }
        ()
      },
      break_t _ => { sb.append "break"; () },
      continue_t _ => { sb.append "continue"; () },
      region_t r => {
        sb.append "region ";
        sb.append r.name;
        sb.append " : ";
        sb.append r.parent;
        sb.append " ";
        if r.body.is_set () {
          IrTerm.write_bpl ['m, 'r] (r.body.as_raw (), reg, sb);
        }
        ()
      },
      struct_t s => {
        sb.append "struct{";
        let n = s.values.size ();
        for i in Range.mk (0, n) {
          if i > 0 { sb.append ", "; () }
          let lv = s.values.get i;
          sb.append lv.label;
          sb.append " = ";
          if lv.value.is_set () {
            IrTerm.write_bpl ['m, 'r] (lv.value.as_raw (), reg, sb);
          }
        }
        sb.append "}";
      },
      tuple_t elems => {
        sb.append "(";
        let n = elems.size ();
        for i in Range.mk (0, n) {
          if i > 0 { sb.append ", "; () }
          let e: IrTerm 'm = elems.get i;
          e.write_bpl (reg, sb);
        }
        sb.append ")";
      },
      type_abs ta => {
        sb.append "Λ";
        ir_type_param_write ['m, 'r] (sb, &ta.param);
        sb.append ". ";
        if ta.body.is_set () {
          IrTerm.write_bpl ['m, 'r] (ta.body.as_raw (), reg, sb);
        }
        ()
      },
      var_t v => { sb.append v.name; () }
    }

    if self.typ is some t {
      if term_needs_p { sb.append ")"; () }
      sb.append ":";
      let type_needs_p = match t.data {
        app_t _ => true,
        forall_t _ => true,
        fun_t _ => true,
        lambda_t _ => true,
        _ => false
      };
      if type_needs_p { sb.append "("; () }
      t.format (sb, "");
      if type_needs_p { sb.append ")"; () }
    }
    ()
  }

    fn substitute_type(self: &Self, reg: RegionHandle 'm, source: &IrType 'm, target: &IrType 'm) -> IrTerm 'm {
      let new_typ = match self.typ {
        some t => Optional.some (t.substitute (reg, source, target)),
        none _ => Optional.none ()
      };
      let new_data = match self.data {
        app_term at => variant {
          (IrTermData 'm (IrTerm 'm)) app_term = struct IrTermData.app_term {
            fun = sub_term_ptr (reg, &at.fun, source, target),
            arg = sub_term_ptr (reg, &at.arg, source, target)
          }
        },
        app_type at => variant {
          (IrTermData 'm (IrTerm 'm)) app_type = struct IrTermData.app_type {
            fun = sub_term_ptr (reg, &at.fun, source, target),
            arg = at.arg.substitute (reg, source, target)
          }
        },
        assign a => variant {
          (IrTermData 'm (IrTerm 'm)) assign = struct IrTermData.assign {
            arg = sub_term_ptr (reg, &a.arg, source, target),
            ret = sub_term_ptr (reg, &a.ret, source, target)
          }
        },
        block terms => {
          let out = Vec.mk reg;
          for t in terms {
            out.push (t.substitute_type (reg, source, target));
          }
          variant { (IrTermData 'm (IrTerm 'm)) block = out }
        },
        injection inj => variant {
          (IrTermData 'm (IrTerm 'm)) injection = struct IrTermData.injection {
            variant_type = inj.variant_type.substitute (reg, source, target),
            tag = inj.tag,
            value = sub_term_ptr (reg, &inj.value, source, target),
            tag_index = inj.tag_index
          }
        },
        lambda l => {
          let new_at = match l.arg_type {
            some at => Optional.some (at.substitute (reg, source, target)),
            none _ => Optional.none ()
          };
          variant {
            (IrTermData 'm (IrTerm 'm)) lambda = struct IrTermData.lambda {
              arg = struct FunctionArg {
                id = l.arg.id,
                typ = l.arg.typ.substitute (reg, source, target)
              },
              arg_type = new_at,
              body = sub_term_ptr (reg, &l.body, source, target),
              capture_by_ref = l.capture_by_ref,
              captures = l.captures,
              is_curried_arg = l.is_curried_arg
            }
          }
        },
        let_t lt => {
          let new_vt = match lt.var_type {
            some vt => Optional.some (vt.substitute (reg, source, target)),
            none _ => Optional.none ()
          };
          variant {
            (IrTermData 'm (IrTerm 'm)) let_t = struct IrTermData.let_t {
              var = lt.var,
              var_type = new_vt,
              value = sub_term_ptr (reg, &lt.value, source, target)
            }
          }
        },
        match_t m => {
          let new_arms = Vec.mk reg;
          for arm in m.arms {
            new_arms.push (struct MatchArm {
              tag = arm.tag,
              arg = arm.arg,
              body = sub_term_ptr (reg, &arm.body, source, target),
              index = arm.index,
              by_ref = arm.by_ref
            });
          }
          variant {
            (IrTermData 'm (IrTerm 'm)) match_t = struct IrTermData.match_t {
              term = sub_term_ptr (reg, &m.term, source, target),
              arms = new_arms
            }
          }
        },
        projection p => {
          let new_rt = match p.reduced_type {
            some rt => Optional.some (rt.substitute (reg, source, target)),
            none _ => Optional.none ()
          };
          variant {
            (IrTermData 'm (IrTerm 'm)) projection = struct IrTermData.projection {
              term = sub_term_ptr (reg, &p.term, source, target),
              label = p.label,
              reduced_type = new_rt
            }
          }
        },
        return_t r => variant {
          (IrTermData 'm (IrTerm 'm)) return_t = sub_term_ptr (reg, &r, source, target)
        },
        loop_t b => variant {
          (IrTermData 'm (IrTerm 'm)) loop_t = sub_term_ptr (reg, &b, source, target)
        },
        region_t r => variant {
          (IrTermData 'm (IrTerm 'm)) region_t = struct IrTermData.region_t {
            name = r.name,
            parent = r.parent,
            body = sub_term_ptr (reg, &r.body, source, target)
          }
        },
        struct_t s => {
          let new_tn = match s.type_name {
            some tn => Optional.some (tn.substitute (reg, source, target)),
            none _ => Optional.none ()
          };
          let new_vals = Vec.mk reg;
          for lv in s.values {
            new_vals.push (struct LabelValue {
              label = lv.label,
              value = sub_term_ptr (reg, &lv.value, source, target)
            });
          }
          variant { (IrTermData 'm (IrTerm 'm)) struct_t = struct IrTermData.struct_t { type_name = new_tn, values = new_vals } }
        },
        tuple_t elems => {
          let out = Vec.mk reg;
          for e in elems {
            out.push (e.substitute_type (reg, source, target));
          }
          variant { (IrTermData 'm (IrTerm 'm)) tuple_t = out }
        },
        type_abs ta => {
          let new_bounds = Vec.mk reg;
          for b in ta.param.bounds {
            new_bounds.push (b.substitute (reg, source, target));
          }
          variant {
            (IrTermData 'm (IrTerm 'm)) type_abs = struct IrTermData.type_abs {
              param = struct TypeParam {
                var = ta.param.var,
                kind = ta.param.kind,
                bounds = new_bounds
              },
              body = sub_term_ptr (reg, &ta.body, source, target)
            }
          }
        },
        _ => self.data
      };
      struct IrTerm {
        data = new_data,
        typ = new_typ,
        pos = self.pos
      }
    }

    fn collect_last_terms(self: &Self, out: &Vec (IrTerm 'm)) -> () {
      match self.data {
        block terms => {
          let n = terms.size ();
          if n > 0 {
            let last: IrTerm 'm = terms.get (n - 1);
            last.collect_last_terms out;
          }
        },
        _ => {
          out.push (*self);
        }
      }
    }
  }

  fn sub_term_ptr(reg: RegionHandle 'm, p: &'m.MutPtr (IrTerm 'm), source: &IrType 'm, target: &IrType 'm) -> 'm.MutPtr (IrTerm 'm) {
    if !(p.is_set ()) {
      *p
    } else {
      reg.alloc (IrTerm.substitute_type (p.as_raw (), reg, source, target))
    }
  }

  impl Formatter for (IrTerm 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      region tmp : Global {
        let sb = StringBuilder.mk tmp;
        self.write_bpl (tmp, &sb);
        w.write_str (sb.freeze ());
      }
    }
  }
}
