implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
  bapel.stl
}

pub type MatchArm ['m: Region, 'e] = struct {
  tag: String 'm,
  arg: String 'm,
  body: 'm.MutPtr 'e,
  index: Optional i64
}

pub type LabelValue ['m: Region, 'e] = struct {
  label: String 'm,
  value: 'm.MutPtr 'e
}

pub type IrTermData ['m: Region, 'e] = variant {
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
  const_t IrLiteral,
  injection struct {
    variant_type: IrType 'm,
    tag: String 'm,
    value: 'm.MutPtr 'e,
    tag_index: Optional i64
  },
  lambda struct {
    arg: FunctionArg 'm,
    body: 'm.MutPtr 'e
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
  try_t 'm.MutPtr 'e,
  region_t struct {
    name: String 'm,
    parent: String 'm,
    body: 'm.MutPtr 'e
  },
  struct_t Vec 'm (LabelValue 'm 'e),
  tuple_t Vec 'm 'e,
  type_abs struct {
    param: TypeParam 'm (IrType 'm),
    body: 'm.MutPtr 'e
  },
  var_t String 'm
}

pub type IrTerm ['m: Region] = struct {
  data: IrTermData 'm (IrTerm 'm),
  typ: Optional (IrType 'm),
  pos: Pos
}

impl ['m: Region] IrTerm 'm {
  fn mk(data: IrTermData 'm (IrTerm 'm), typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    struct { data = data, typ = typ, pos = pos }
  }

  fn new_var(id: String 'm) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) var_t = id },
      Optional::none (),
      Pos::empty ()
    )
  }

  fn new_const(lit: IrLiteral) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) const_t = lit },
      Optional::none (),
      Pos::empty ()
    )
  }

  fn new_tuple(elems: Vec 'm (IrTerm 'm)) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) tuple_t = elems },
      Optional::none (),
      Pos::empty ()
    )
  }

  fn new_unit() -> IrTerm 'm {
    IrTerm::new_tuple (Vec::empty ())
  }

  fn new_app_term(reg: RegionHandle 'm, fun: IrTerm 'm, arg: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) app_term = struct {
        fun = reg.alloc fun,
        arg = reg.alloc arg
      } },
      typ,
      pos
    )
  }

  fn new_app_type(reg: RegionHandle 'm, fun: IrTerm 'm, arg: IrType 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) app_type = struct {
        fun = reg.alloc fun,
        arg = arg
      } },
      typ,
      pos
    )
  }

  fn new_assign(reg: RegionHandle 'm, arg: IrTerm 'm, ret: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) assign = struct {
        arg = reg.alloc arg,
        ret = reg.alloc ret
      } },
      typ,
      pos
    )
  }

  fn new_block(terms: Vec 'm (IrTerm 'm), typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (variant { (IrTermData 'm (IrTerm 'm)) block = terms }, typ, pos)
  }

  fn new_injection(reg: RegionHandle 'm, 
    variant_type: IrType 'm,
    tag: String 'm,
    value: IrTerm 'm,
    tag_index: Optional i64,
    typ: Optional (IrType 'm),
    pos: Pos
  ) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) injection = struct {
        variant_type = variant_type,
        tag = tag,
        value = reg.alloc value,
        tag_index = tag_index
      } },
      typ,
      pos
    )
  }

  fn new_lambda(reg: RegionHandle 'm, arg: FunctionArg 'm, body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) lambda = struct {
        arg = arg,
        body = reg.alloc body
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
    pos: Pos
  ) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) let_t = struct {
        var = var,
        var_type = var_type,
        value = reg.alloc value
      } },
      typ,
      pos
    )
  }

  fn new_match(reg: RegionHandle 'm, term: IrTerm 'm, arms: Vec 'm (MatchArm 'm (IrTerm 'm)), typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) match_t = struct {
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
    pos: Pos
  ) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) projection = struct {
        term = reg.alloc term,
        label = label,
        reduced_type = reduced_type
      } },
      typ,
      pos
    )
  }

  fn new_return(reg: RegionHandle 'm, expr: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) return_t = reg.alloc expr },
      typ,
      pos
    )
  }

  fn new_struct(values: Vec 'm (LabelValue 'm (IrTerm 'm)), typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (variant { (IrTermData 'm (IrTerm 'm)) struct_t = values }, typ, pos)
  }

  fn new_type_abs(reg: RegionHandle 'm, param: TypeParam 'm (IrType 'm), body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) type_abs = struct {
        param = param,
        body = reg.alloc body
      } },
      typ,
      pos
    )
  }

  fn new_loop(reg: RegionHandle 'm, body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    struct {
      data = variant {
        (IrTermData 'm (IrTerm 'm)) loop_t = reg.alloc body
      },
      typ = typ,
      pos = pos
    }
  }

  fn new_region(reg: RegionHandle 'm, name: String 'm, parent: String 'm, body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    struct {
      data = variant {
        (IrTermData 'm (IrTerm 'm)) region_t = struct {
          name = name,
          parent = parent,
          body = reg.alloc body
        }
      },
      typ = typ,
      pos = pos
    }
  }

  fn new_break(typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    struct {
      data = variant {
        (IrTermData 'm (IrTerm 'm)) break_t = ()
      },
      typ = typ,
      pos = pos
    }
  }

  fn new_continue(typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    struct {
      data = variant {
        (IrTermData 'm (IrTerm 'm)) continue_t = ()
      },
      typ = typ,
      pos = pos
    }
  }

  fn new_try(reg: RegionHandle 'm, expr: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    struct {
      data = variant {
        (IrTermData 'm (IrTerm 'm)) try_t = reg.alloc expr
      },
      typ = typ,
      pos = pos
    }
  }

  fn app_types(self: &Self, reg: RegionHandle 'm) -> (IrTerm 'm, Vec 'm (IrType 'm)) {
    match self.data {
      app_type at => {
        let res = IrTerm::app_types ['m] (at.fun.as_raw (), reg);
        let types = res.1;
        types.push at.arg;
        (res.0, types)
      },
      _ => (*self, Vec::mk reg)
    }
  }

  fn app_args(self: &Self, reg: RegionHandle 'm) -> (IrTerm 'm, Vec 'm (IrType 'm), IrTerm 'm) {
    match self.data {
      app_term at => {
        let app_t = IrTerm::app_types ['m] (at.fun.as_raw (), reg);
        (app_t.0, app_t.1, *(at.arg.as_raw ()))
      },
      _ => (*self, Vec::empty (), IrTerm::new_tuple (Vec::empty ()))
    }
  }

  fn to_function(self: &Self, reg: RegionHandle 'm) -> (Vec 'm (TypeParam 'm (IrType 'm)), Vec 'm (FunctionArg 'm), IrTerm 'm) {
    let tvars = Vec::mk reg;
    let args = Vec::mk reg;
    let cur = *self;
    let peeling_t = true;
    for peeling_t {
      match cur.data {
        type_abs ta => {
          tvars.push ta.param;
          let next = *(ta.body.as_raw ());
          cur <- next;
        },
        _ => {
          peeling_t <- false;
        }
      }
    }
    let peeling_l = true;
    for peeling_l {
      match cur.data {
        lambda l => {
          args.push l.arg;
          let next = *(l.body.as_raw ());
          cur <- next;
        },
        _ => {
          peeling_l <- false;
        }
      }
    }
    (tvars, args, cur)
  }

  fn write_compact ['r: Region](self: &Self, sb: &StringBuilder 'r) -> () {
    let has_t = self.typ.has_value ();
    if has_t { sb.append "("; () }
    match self.data {
      app_term c => {
        IrTerm::write_compact ['m, 'r] (c.fun.as_raw (), sb);
        sb.append " ";
        IrTerm::write_compact ['m, 'r] (c.arg.as_raw (), sb);
      },
      app_type c => {
        IrTerm::write_compact ['m, 'r] (c.fun.as_raw (), sb);
        sb.append " [";
        ir_type_write ['m, 'r] (sb, &(c.arg));
        sb.append "]";
        ()
      },
      assign c => {
        IrTerm::write_compact ['m, 'r] (c.ret.as_raw (), sb);
        sb.append " <- ";
        IrTerm::write_compact ['m, 'r] (c.arg.as_raw (), sb);
      },
      block terms => {
        sb.append "{\n";
        let n = terms.size ();
        let i = 0;
        for i < n {
          let t: IrTerm 'm = terms.get i;
          sb.append "  ";
          t.write_compact sb;
          sb.append "\n";
          i <- i + 1;
        }
        sb.append "}";
        ()
      },
      const_t lit => match lit {
        int_lit v => {
          let vs = i64_to_string v;
          sb.append (vs.view ());
          ()
        },
        float_lit _ => { sb.append "<float>"; () },
        rune_lit v => { sb.append (v.view ()); () },
        str_lit v => { sb.append (v.view ()); () }
      },
      injection c => {
        sb.append "variant{";
        ir_type_write ['m, 'r] (sb, &(c.variant_type));
        sb.append " ";
        sb.append (c.tag.view ());
        sb.append " = ";
        IrTerm::write_compact ['m, 'r] (c.value.as_raw (), sb);
        sb.append "}";
        ()
      },
      lambda c => {
        sb.append "\\(";
        sb.append (c.arg.id.view ());
        sb.append ": ";
        ir_type_write ['m, 'r] (sb, &(c.arg.typ));
        sb.append ") -> ";
        IrTerm::write_compact ['m, 'r] (c.body.as_raw (), sb);
      },
      let_t c => {
        sb.append "let ";
        sb.append (c.var.view ());
        if c.var_type.has_value () {
          sb.append ": ";
          let vt = c.var_type.get_value ();
          ir_type_write ['m, 'r] (sb, &vt);
        }
        sb.append " = ";
        IrTerm::write_compact ['m, 'r] (c.value.as_raw (), sb);
      },
      match_t c => {
        sb.append "case ";
        IrTerm::write_compact ['m, 'r] (c.term.as_raw (), sb);
        sb.append " {";
        let n = c.arms.size ();
        let i = 0;
        for i < n {
          let arm = c.arms.get i;
          sb.append "\n  ";
          sb.append (arm.tag.view ());
          sb.append " ";
          sb.append (arm.arg.view ());
          sb.append " -> ";
          IrTerm::write_compact ['m, 'r] (arm.body.as_raw (), sb);
          i <- i + 1;
        }
        sb.append "}";
        ()
      },
      projection c => {
        IrTerm::write_compact ['m, 'r] (c.term.as_raw (), sb);
        sb.append ".";
        sb.append (c.label.view ());
        ()
      },
      return_t expr => {
        sb.append "return ";
        IrTerm::write_compact ['m, 'r] (expr.as_raw (), sb);
      },
      struct_t values => {
        sb.append "struct{";
        let n = values.size ();
        let i = 0;
        for i < n {
          if i > 0 { sb.append ", "; () }
          let lv = values.get i;
          sb.append (lv.label.view ());
          sb.append " = ";
          IrTerm::write_compact ['m, 'r] (lv.value.as_raw (), sb);
          i <- i + 1;
        }
        sb.append "}";
        ()
      },
      tuple_t elems => {
        sb.append "(";
        let n = elems.size ();
        let i = 0;
        for i < n {
          if i > 0 { sb.append ", "; () }
          let e: IrTerm 'm = elems.get i;
          e.write_compact sb;
          i <- i + 1;
        }
        sb.append ")";
        ()
      },
      type_abs c => {
        sb.append "/\\'";
        sb.append (c.param.var.view ());
        sb.append ". ";
        IrTerm::write_compact ['m, 'r] (c.body.as_raw (), sb);
      },
      var_t id => { sb.append (id.view ()); () },
      loop_t b => {
        sb.append "loop ";
        IrTerm::write_compact ['m, 'r] (b.as_raw (), sb);
      },
      break_t _ => { sb.append "break"; () },
      continue_t _ => { sb.append "continue"; () },
      try_t e => {
        sb.append "(";
        IrTerm::write_compact ['m, 'r] (e.as_raw (), sb);
        sb.append ")?";
        ()
      },
      region_t r => {
        sb.append "region ";
        sb.append (r.name.view ());
        sb.append " : ";
        sb.append (r.parent.view ());
        sb.append " ";
        IrTerm::write_compact ['m, 'r] (r.body.as_raw (), sb);
      }
    }
    if has_t {
      sb.append ":";
      let t = self.typ.get_value ();
      ir_type_write ['m, 'r] (sb, &t);
      sb.append ")";
      ()
    }
  }

  fn to_string(self: &Self) -> stl::string {
    region tmp : Global {
      let sb = StringBuilder::mk tmp;
      self.write_compact &sb;
      sb.to_string ()
    }
  }

  fn to_bpl_string(self: &Self) -> stl::string {
    region tmp : Global {
      let sb = StringBuilder::mk tmp;
      self.write_bpl (tmp, &sb);
      sb.to_string ()
    }
  }

  fn write_bpl ['r: Region](self: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r) -> () {
    let has_typ = self.typ.has_value ();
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
    ()
  }

  match self.data {
    app_term at => {
      let fun_is_lam = if !(at.fun.is_set ()) {
        false
      } else {
        match (*(at.fun.as_raw ())).data {
          lambda _ => true,
          _ => false
        }
      };
      let arg_needs_p = if !(at.arg.is_set ()) {
        false
      } else {
        match (*(at.arg.as_raw ())).data {
          app_term _ => true,
          lambda _ => true,
          _ => false
        }
      };
      if fun_is_lam { sb.append "("; () }
      if at.fun.is_set () {
        IrTerm::write_bpl ['m, 'r] (at.fun.as_raw (), reg, sb);
      }
      if fun_is_lam { sb.append ")"; () }
      sb.append " ";
      if arg_needs_p { sb.append "("; () }
      if at.arg.is_set () {
        IrTerm::write_bpl ['m, 'r] (at.arg.as_raw (), reg, sb);
      }
      if arg_needs_p { sb.append ")"; () }
      ()
    },
    app_type at => {
      if at.fun.is_set () {
        IrTerm::write_bpl ['m, 'r] (at.fun.as_raw (), reg, sb);
      }
      sb.append " [";
      ir_type_write ['m, 'r] (sb, &at.arg);
      sb.append "]";
      ()
    },
    assign a => {
      if a.ret.is_set () {
        IrTerm::write_bpl ['m, 'r] (a.ret.as_raw (), reg, sb);
      }
      sb.append " <- ";
      if a.arg.is_set () {
        IrTerm::write_bpl ['m, 'r] (a.arg.as_raw (), reg, sb);
      }
      ()
    },
    block terms => {
      sb.append "{\n";
      let n = terms.size ();
      let i = 0;
      for i < n {
        let t: IrTerm 'm = terms.get i;
        let tsb = StringBuilder::mk reg;
        t.write_bpl (reg, &tsb);
        let ts = tsb.freeze ();
        let tlen = ts.size ();
        let start = 0;
        for start < tlen {
          let pos = ts.find ("\n", start);
          sb.append "  ";
          if pos < 0 {
            let rem = ts.substr (start, tlen - start);
            sb.append (rem.view ());
            sb.append "\n";
            start <- tlen;
          } else {
            let line = ts.substr (start, pos - start + 1);
            sb.append (line.view ());
            start <- pos + 1;
          }
        }
        i <- i + 1;
      }
      sb.append "}";
      ()
    },
    const_t lit => {
      let ls = lit.to_string ();
      sb.append (ls.view ());
      ()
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
      ir_type_write ['m, 'r] (sb, &inj.variant_type);
      if type_needs_p { sb.append ")"; () }
      sb.append " ";
      sb.append (inj.tag.view ());
      sb.append " = ";
      if inj.value.is_set () {
        IrTerm::write_bpl ['m, 'r] (inj.value.as_raw (), reg, sb);
      }
      sb.append "}";
      ()
    },
    lambda l => {
      sb.append "\\(";
      sb.append (l.arg.id.view ());
      sb.append ": ";
      ir_type_write ['m, 'r] (sb, &l.arg.typ);
      sb.append ") -> ";
      if l.body.is_set () {
        IrTerm::write_bpl ['m, 'r] (l.body.as_raw (), reg, sb);
      }
      ()
    },
    let_t lt => {
      sb.append "let ";
      sb.append (lt.var.view ());
      if lt.var_type.has_value () {
        sb.append ": ";
        let vt = lt.var_type.get_value ();
        ir_type_write ['m, 'r] (sb, &vt);
      }
      sb.append " = ";
      if lt.value.is_set () {
        IrTerm::write_bpl ['m, 'r] (lt.value.as_raw (), reg, sb);
      }
      ()
    },
    match_t m => {
      sb.append "case ";
      if m.term.is_set () {
        IrTerm::write_bpl ['m, 'r] (m.term.as_raw (), reg, sb);
      }
      sb.append " {";
      let n = m.arms.size ();
      if n == 1 {
        let arm = m.arms.get 0;
        sb.append " ";
        if arm.tag.view () == "_" {
          sb.append "_ -> ";
          ()
        } else {
          sb.append (arm.tag.view ());
          sb.append " ";
          sb.append (arm.arg.view ());
          sb.append " -> ";
          ()
        }
        if arm.body.is_set () {
          IrTerm::write_bpl ['m, 'r] (arm.body.as_raw (), reg, sb);
        }
        sb.append " }";
        ()
      } else if n > 1 {
        sb.append "\n";
        let i = 0;
        for i < n {
          if i > 0 { sb.append "\n"; () }
          sb.append "    ";
          let arm = m.arms.get i;
          if arm.tag.view () == "_" {
            sb.append "_ -> ";
            ()
          } else {
            sb.append (arm.tag.view ());
            sb.append " ";
            sb.append (arm.arg.view ());
            sb.append " -> ";
            ()
          }
          if arm.body.is_set () {
            IrTerm::write_bpl ['m, 'r] (arm.body.as_raw (), reg, sb);
          }
          i <- i + 1;
        }
        sb.append "}";
        ()
      } else {
        sb.append "}";
        ()
      }
      ()
    },
    projection p => {
      if p.term.is_set () {
        IrTerm::write_bpl ['m, 'r] (p.term.as_raw (), reg, sb);
      }
      sb.append ".";
      sb.append (p.label.view ());
      ()
    },
    return_t r => {
      sb.append "return ";
      if r.is_set () {
        IrTerm::write_bpl ['m, 'r] (r.as_raw (), reg, sb);
      }
      ()
    },
    loop_t b => {
      sb.append "for ";
      if b.is_set () {
        IrTerm::write_bpl ['m, 'r] (b.as_raw (), reg, sb);
      }
      ()
    },
    break_t _ => { sb.append "break"; () },
    continue_t _ => { sb.append "continue"; () },
    try_t e => {
      sb.append "(";
      if e.is_set () {
        IrTerm::write_bpl ['m, 'r] (e.as_raw (), reg, sb);
      }
      sb.append ")?";
      ()
    },
    region_t r => {
      sb.append "region ";
      sb.append (r.name.view ());
      sb.append " : ";
      sb.append (r.parent.view ());
      sb.append " ";
      if r.body.is_set () {
        IrTerm::write_bpl ['m, 'r] (r.body.as_raw (), reg, sb);
      }
      ()
    },
    struct_t vals => {
      sb.append "struct{";
      let n = vals.size ();
      let i = 0;
      for i < n {
        if i > 0 { sb.append ", "; () }
        let lv = vals.get i;
        sb.append (lv.label.view ());
        sb.append " = ";
        if lv.value.is_set () {
          IrTerm::write_bpl ['m, 'r] (lv.value.as_raw (), reg, sb);
        }
        i <- i + 1;
      }
      sb.append "}";
      ()
    },
    tuple_t elems => {
      sb.append "(";
      let n = elems.size ();
      let i = 0;
      for i < n {
        if i > 0 { sb.append ", "; () }
        let e: IrTerm 'm = elems.get i;
        e.write_bpl (reg, sb);
        i <- i + 1;
      }
      sb.append ")";
      ()
    },
    type_abs ta => {
      sb.append "Λ";
      ir_type_param_write ['m, 'r] (sb, &ta.param);
      sb.append ". ";
      if ta.body.is_set () {
        IrTerm::write_bpl ['m, 'r] (ta.body.as_raw (), reg, sb);
      }
      ()
    },
    var_t v => { sb.append (v.view ()); () }
  }

  if has_typ {
    if term_needs_p { sb.append ")"; () }
    sb.append ":";
    let t = self.typ.get_value ();
    let type_needs_p = match t.data {
      app_t _ => true,
      forall_t _ => true,
      fun_t _ => true,
      lambda_t _ => true,
      _ => false
    };
    if type_needs_p { sb.append "("; () }
    ir_type_write ['m, 'r] (sb, &t);
    if type_needs_p { sb.append ")"; () }
  }
  ()
}

  fn substitute_type(self: &Self, reg: RegionHandle 'm, source: &IrType 'm, target: &IrType 'm) -> IrTerm 'm {
    ir_substitute_type_in_term (reg, self, source, target)
  }

  fn collect_last_terms ['r: Region](self: &Self, out: &Vec 'r (IrTerm 'm)) -> () {
    match self.data {
      block terms => {
        let n = terms.size ();
        if n > 0 {
          let last: IrTerm 'm = terms.get (n - 1);
          last.collect_last_terms out;
        }
      },
      _ => {
        out.push (*self); ()
      }
    }
  }
}

fn sub_term_ptr ['m: Region](reg: RegionHandle 'm, p: &'m.MutPtr (IrTerm 'm), source: &IrType 'm, target: &IrType 'm) -> 'm.MutPtr (IrTerm 'm) {
  if !(p.is_set ()) {
    *p
  } else {
    reg.alloc (ir_substitute_type_in_term (reg, p.as_raw (), source, target))
  }
}

pub fn ir_substitute_type_in_term ['m: Region](reg: RegionHandle 'm, term: &IrTerm 'm, source: &IrType 'm, target: &IrType 'm) -> IrTerm 'm {
  let new_typ = if term.typ.has_value () {
    let t = term.typ.get_value ();
    Optional::make_optional (ir_substitute_type (reg, &t, source, target))
  } else {
    Optional::none ()
  };
  let new_data = match term.data {
    app_term at => variant {
      (IrTermData 'm (IrTerm 'm)) app_term = struct {
        fun = sub_term_ptr (reg, &at.fun, source, target),
        arg = sub_term_ptr (reg, &at.arg, source, target)
      }
    },
    app_type at => variant {
      (IrTermData 'm (IrTerm 'm)) app_type = struct {
        fun = sub_term_ptr (reg, &at.fun, source, target),
        arg = ir_substitute_type (reg, &at.arg, source, target)
      }
    },
    assign a => variant {
      (IrTermData 'm (IrTerm 'm)) assign = struct {
        arg = sub_term_ptr (reg, &a.arg, source, target),
        ret = sub_term_ptr (reg, &a.ret, source, target)
      }
    },
    block terms => {
      let out = Vec::mk reg;
      let n = terms.size ();
      let i = 0;
      for i < n {
        let t = terms.get i;
        out.push (ir_substitute_type_in_term (reg, &t, source, target));
        i <- i + 1;
      }
      variant { (IrTermData 'm (IrTerm 'm)) block = out }
    },
    injection inj => variant {
      (IrTermData 'm (IrTerm 'm)) injection = struct {
        variant_type = ir_substitute_type (reg, &inj.variant_type, source, target),
        tag = inj.tag,
        value = sub_term_ptr (reg, &inj.value, source, target),
        tag_index = inj.tag_index
      }
    },
    lambda l => variant {
      (IrTermData 'm (IrTerm 'm)) lambda = struct {
        arg = struct {
          id = l.arg.id,
          typ = ir_substitute_type (reg, &l.arg.typ, source, target)
        },
        body = sub_term_ptr (reg, &l.body, source, target)
      }
    },
    let_t lt => {
      let new_vt = if lt.var_type.has_value () {
        let vt = lt.var_type.get_value ();
        Optional::make_optional (ir_substitute_type (reg, &vt, source, target))
      } else {
        Optional::none ()
      };
      variant {
        (IrTermData 'm (IrTerm 'm)) let_t = struct {
          var = lt.var,
          var_type = new_vt,
          value = sub_term_ptr (reg, &lt.value, source, target)
        }
      }
    },
    match_t m => {
      let new_arms = Vec::mk reg;
      let n = m.arms.size ();
      let i = 0;
      for i < n {
        let arm = m.arms.get i;
        new_arms.push (struct {
          tag = arm.tag,
          arg = arm.arg,
          body = sub_term_ptr (reg, &arm.body, source, target),
          index = arm.index
        });
        i <- i + 1;
      }
      variant {
        (IrTermData 'm (IrTerm 'm)) match_t = struct {
          term = sub_term_ptr (reg, &m.term, source, target),
          arms = new_arms
        }
      }
    },
    projection p => {
      let new_rt = if p.reduced_type.has_value () {
        let rt = p.reduced_type.get_value ();
        Optional::make_optional (ir_substitute_type (reg, &rt, source, target))
      } else {
        Optional::none ()
      };
      variant {
        (IrTermData 'm (IrTerm 'm)) projection = struct {
          term = sub_term_ptr (reg, &p.term, source, target),
          label = p.label,
          reduced_type = new_rt
        }
      }
    },
    return_t r => variant {
      (IrTermData 'm (IrTerm 'm)) return_t = sub_term_ptr (reg, &r, source, target)
    },
    try_t e => variant {
      (IrTermData 'm (IrTerm 'm)) try_t = sub_term_ptr (reg, &e, source, target)
    },
    loop_t b => variant {
      (IrTermData 'm (IrTerm 'm)) loop_t = sub_term_ptr (reg, &b, source, target)
    },
    region_t r => variant {
      (IrTermData 'm (IrTerm 'm)) region_t = struct {
        name = r.name,
        parent = r.parent,
        body = sub_term_ptr (reg, &r.body, source, target)
      }
    },
    struct_t vals => {
      let new_vals = Vec::mk reg;
      let n = vals.size ();
      let i = 0;
      for i < n {
        let lv = vals.get i;
        new_vals.push (struct {
          label = lv.label,
          value = sub_term_ptr (reg, &lv.value, source, target)
        });
        i <- i + 1;
      }
      variant { (IrTermData 'm (IrTerm 'm)) struct_t = new_vals }
    },
    tuple_t elems => {
      let out = Vec::mk reg;
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        out.push (ir_substitute_type_in_term (reg, &e, source, target));
        i <- i + 1;
      }
      variant { (IrTermData 'm (IrTerm 'm)) tuple_t = out }
    },
    type_abs ta => {
      let new_bounds = Vec::mk reg;
      let n = ta.param.bounds.size ();
      let i = 0;
      for i < n {
        let b = ta.param.bounds.get i;
        new_bounds.push (ir_substitute_type (reg, &b, source, target));
        i <- i + 1;
      }
      variant {
        (IrTermData 'm (IrTerm 'm)) type_abs = struct {
          param = struct {
            var = ta.param.var,
            kind = ta.param.kind,
            bounds = new_bounds
          },
          body = sub_term_ptr (reg, &ta.body, source, target)
        }
      }
    },
    _ => term.data
  };
  struct {
    data = new_data,
    typ = new_typ,
    pos = term.pos
  }
}
