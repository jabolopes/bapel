implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
  bapel.stl
}

pub type MatchArm ['m: Region, 'e] = struct {
  tag: stl::string,
  arg: stl::string,
  body: 'm.MutPtr 'e,
  index: Optional i64
}

pub type LabelValue ['m: Region, 'e] = struct {
  label: stl::string,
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
  block stl::vector 'e,
  const_t IrLiteral,
  injection struct {
    variant_type: IrType 'm,
    tag: stl::string,
    value: 'm.MutPtr 'e,
    tag_index: Optional i64
  },
  lambda struct {
    arg: FunctionArg 'm,
    body: 'm.MutPtr 'e
  },
  let_t struct {
    var: stl::string,
    var_type: Optional (IrType 'm),
    value: 'm.MutPtr 'e
  },
  match_t struct {
    term: 'm.MutPtr 'e,
    arms: stl::vector (MatchArm 'm 'e)
  },
  projection struct {
    term: 'm.MutPtr 'e,
    label: stl::string,
    reduced_type: Optional (IrType 'm)
  },
  return_t 'm.MutPtr 'e,
  loop_t 'm.MutPtr 'e,
  break_t (),
  continue_t (),
  try_t 'm.MutPtr 'e,
  region_t struct {
    name: stl::string,
    parent: stl::string,
    body: 'm.MutPtr 'e
  },
  struct_t stl::vector (LabelValue 'm 'e),
  tuple_t stl::vector 'e,
  type_abs struct {
    param: TypeParam 'm (IrType 'm),
    body: 'm.MutPtr 'e
  },
  var_t stl::string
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

  fn new_var(id: stl::string) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) var_t = id },
      Optional::none [IrType 'm] (),
      Pos::empty ()
    )
  }

  fn new_const(lit: IrLiteral) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) const_t = lit },
      Optional::none [IrType 'm] (),
      Pos::empty ()
    )
  }

  fn new_tuple(elems: stl::vector (IrTerm 'm)) -> IrTerm 'm {
    IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) tuple_t = elems },
      Optional::none [IrType 'm] (),
      Pos::empty ()
    )
  }

  fn new_unit() -> IrTerm 'm {
    IrTerm::new_tuple (stl::vector::mk [IrTerm 'm] ())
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

  fn new_block(terms: stl::vector (IrTerm 'm), typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
    IrTerm::mk (variant { (IrTermData 'm (IrTerm 'm)) block = terms }, typ, pos)
  }

  fn new_injection(reg: RegionHandle 'm, 
    variant_type: IrType 'm,
    tag: stl::string,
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
    var: stl::string,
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

  fn new_match(reg: RegionHandle 'm, term: IrTerm 'm, arms: stl::vector (MatchArm 'm (IrTerm 'm)), typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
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
    label: stl::string,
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

  fn new_struct(values: stl::vector (LabelValue 'm (IrTerm 'm)), typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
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

  fn app_types(self: &Self) -> (IrTerm 'm, stl::vector (IrType 'm)) {
    match self.data {
      app_type at => {
        let res: (IrTerm 'm, stl::vector (IrType 'm)) = IrTerm::app_types ['m] (at.fun.as_raw ());
        let types: stl::vector (IrType 'm) = res.1;
        types.push_back at.arg;
        (res.0, types)
      },
      _ => (*self, stl::vector::mk [IrType 'm] ())
    }
  }

  fn app_args(self: &Self) -> (IrTerm 'm, stl::vector (IrType 'm), IrTerm 'm) {
    match self.data {
      app_term at => {
        let app_t: (IrTerm 'm, stl::vector (IrType 'm)) = IrTerm::app_types ['m] (at.fun.as_raw ());
        (app_t.0, app_t.1, *(at.arg.as_raw ()))
      },
      _ => (*self, stl::vector::mk [IrType 'm] (), IrTerm::new_tuple (stl::vector::mk [IrTerm 'm] ()))
    }
  }

  fn to_function(self: &Self) -> (stl::vector (TypeParam 'm (IrType 'm)), stl::vector (FunctionArg 'm), IrTerm 'm) {
    let tvars: stl::vector (TypeParam 'm (IrType 'm)) = stl::vector::mk [TypeParam 'm (IrType 'm)] ();
    let args: stl::vector (FunctionArg 'm) = stl::vector::mk [FunctionArg 'm] ();
    let cur: IrTerm 'm = *self;
    let peeling_t: bool = true;
    for peeling_t {
      match cur.data {
        type_abs ta => {
          tvars.push_back ta.param;
          let next: IrTerm 'm = *(ta.body.as_raw ());
          cur <- next;
        },
        _ => {
          peeling_t <- false;
        }
      }
    }
    let peeling_l: bool = true;
    for peeling_l {
      match cur.data {
        lambda l => {
          args.push_back l.arg;
          let next: IrTerm 'm = *(l.body.as_raw ());
          cur <- next;
        },
        _ => {
          peeling_l <- false;
        }
      }
    }
    (tvars, args, cur)
  }

  fn to_string(self: &Self) -> stl::string {
    let s: stl::string = match self.data {
      app_term c => {
        let out: stl::string = IrTerm::to_string ['m] (c.fun.as_raw ());
        out.append " ";
        let a: stl::string = IrTerm::to_string ['m] (c.arg.as_raw ());
        out.append (a.view ());
        out
      },
      app_type c => {
        let out: stl::string = IrTerm::to_string ['m] (c.fun.as_raw ());
        out.append " [";
        let a: stl::string = c.arg.to_string ();
        out.append (a.view ());
        out.append "]";
        out
      },
      assign c => {
        let out: stl::string = IrTerm::to_string ['m] (c.ret.as_raw ());
        out.append " <- ";
        let a: stl::string = IrTerm::to_string ['m] (c.arg.as_raw ());
        out.append (a.view ());
        out
      },
      block terms => {
        let out: stl::string = stl::string::from_view "{\n";
        let n: i64 = terms.size ();
        let i: i64 = 0;
        for i < n {
          let t: IrTerm 'm = terms.get i;
          out.append "  ";
          let ts: stl::string = t.to_string ();
          out.append (ts.view ());
          out.append "\n";
          i <- i + 1;
        }
        out.append "}";
        out
      },
      const_t lit => match lit {
        int_lit v => i64_to_string v,
        float_lit _ => stl::string::from_view "<float>",
        rune_lit v => v,
        str_lit v => v
      },
      injection c => {
        let out: stl::string = stl::string::from_view "variant{";
        let vt: stl::string = c.variant_type.to_string ();
        out.append (vt.view ());
        out.append " ";
        out.append (c.tag.view ());
        out.append " = ";
        let vs: stl::string = IrTerm::to_string ['m] (c.value.as_raw ());
        out.append (vs.view ());
        out.append "}";
        out
      },
      lambda c => {
        let out: stl::string = stl::string::from_view "\\(";
        out.append (c.arg.id.view ());
        out.append ": ";
        let at: stl::string = c.arg.typ.to_string ();
        out.append (at.view ());
        out.append ") -> ";
        let bs: stl::string = IrTerm::to_string ['m] (c.body.as_raw ());
        out.append (bs.view ());
        out
      },
      let_t c => {
        let out: stl::string = stl::string::from_view "let ";
        out.append (c.var.view ());
        if c.var_type.has_value () {
          out.append ": ";
          let vt: IrType 'm = c.var_type.get_value ();
          let vts: stl::string = vt.to_string ();
          out.append (vts.view ());
        }
        out.append " = ";
        let vs: stl::string = IrTerm::to_string ['m] (c.value.as_raw ());
        out.append (vs.view ());
        out
      },
      match_t c => {
        let out: stl::string = stl::string::from_view "case ";
        let ts: stl::string = IrTerm::to_string ['m] (c.term.as_raw ());
        out.append (ts.view ());
        out.append " {";
        let n: i64 = c.arms.size ();
        let i: i64 = 0;
        for i < n {
          let arm: MatchArm 'm (IrTerm 'm) = c.arms.get i;
          out.append "\n  ";
          out.append (arm.tag.view ());
          out.append " ";
          out.append (arm.arg.view ());
          out.append " -> ";
          let bs: stl::string = IrTerm::to_string ['m] (arm.body.as_raw ());
          out.append (bs.view ());
          i <- i + 1;
        }
        out.append "}";
        out
      },
      projection c => {
        let out: stl::string = IrTerm::to_string ['m] (c.term.as_raw ());
        out.append ".";
        out.append (c.label.view ());
        out
      },
      return_t expr => {
        let out: stl::string = stl::string::from_view "return ";
        let es: stl::string = IrTerm::to_string ['m] (expr.as_raw ());
        out.append (es.view ());
        out
      },
      struct_t values => {
        let out: stl::string = stl::string::from_view "struct{";
        let n: i64 = values.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let lv: LabelValue 'm (IrTerm 'm) = values.get i;
          out.append (lv.label.view ());
          out.append " = ";
          let vs: stl::string = IrTerm::to_string ['m] (lv.value.as_raw ());
          out.append (vs.view ());
          i <- i + 1;
        }
        out.append "}";
        out
      },
      tuple_t elems => {
        let out: stl::string = stl::string::from_view "(";
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let e: IrTerm 'm = elems.get i;
          let es: stl::string = e.to_string ();
          out.append (es.view ());
          i <- i + 1;
        }
        out.append ")";
        out
      },
      type_abs c => {
        let out: stl::string = stl::string::from_view "/\\'";
        out.append (c.param.var.view ());
        out.append ". ";
        let bs: stl::string = IrTerm::to_string ['m] (c.body.as_raw ());
        out.append (bs.view ());
        out
      },
      var_t id => id,
      loop_t b => {
        let out: stl::string = stl::string::from_view "loop ";
        let bs: stl::string = IrTerm::to_string ['m] (b.as_raw ());
        out.append (bs.view ());
        out
      },
      break_t _ => stl::string::from_view "break",
      continue_t _ => stl::string::from_view "continue",
      try_t e => {
        let out: stl::string = stl::string::from_view "(";
        let es: stl::string = IrTerm::to_string ['m] (e.as_raw ());
        out.append (es.view ());
        out.append ")?";
        out
      },
      region_t r => {
        let out: stl::string = stl::string::from_view "region ";
        out.append (r.name.view ());
        out.append " : ";
        out.append (r.parent.view ());
        out.append " ";
        let bs: stl::string = IrTerm::to_string ['m] (r.body.as_raw ());
        out.append (bs.view ());
        out
      }
    };
    if self.typ.has_value () {
      let t: IrType 'm = self.typ.get_value ();
      let ts: stl::string = t.to_string ();
      let out: stl::string = stl::string::from_view "(";
      out.append (s.view ());
      out.append ":";
      out.append (ts.view ());
      out.append ")";
      return out;
    }
    s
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

  fn new_region(reg: RegionHandle 'm, name: stl::string, parent: stl::string, body: IrTerm 'm, typ: Optional (IrType 'm), pos: Pos) -> IrTerm 'm {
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

  fn to_bpl_string(self: &Self) -> stl::string {
    let inner: stl::string = match self.data {
      app_term at => {
        let fun_is_lam: bool = if !(at.fun.is_set ()) {
          false
        } else {
          match (*(at.fun.as_raw ())).data {
            lambda _ => true,
            _ => false
          }
        };
        let arg_needs_p: bool = if !(at.arg.is_set ()) {
          false
        } else {
          match (*(at.arg.as_raw ())).data {
            app_term _ => true,
            lambda _ => true,
            _ => false
          }
        };
        let out: stl::string = stl::string::from_view "";
        if fun_is_lam { out.append "("; }
        if at.fun.is_set () {
          let fs: stl::string = IrTerm::to_bpl_string ['m] (at.fun.as_raw ());
          out.append (fs.view ());
        }
        if fun_is_lam { out.append ")"; }
        out.append " ";
        if arg_needs_p { out.append "("; }
        if at.arg.is_set () {
          let as_: stl::string = IrTerm::to_bpl_string ['m] (at.arg.as_raw ());
          out.append (as_.view ());
        }
        if arg_needs_p { out.append ")"; }
        out
      },
      app_type at => {
        let out: stl::string = if !(at.fun.is_set ()) {
          stl::string::from_view ""
        } else {
          IrTerm::to_bpl_string ['m] (at.fun.as_raw ())
        };
        out.append " [";
        let as_: stl::string = ir_type_to_string (&at.arg);
        out.append (as_.view ());
        out.append "]";
        out
      },
      assign a => {
        let out: stl::string = if !(a.ret.is_set ()) {
          stl::string::from_view ""
        } else {
          IrTerm::to_bpl_string ['m] (a.ret.as_raw ())
        };
        out.append " <- ";
        if a.arg.is_set () {
          let as_: stl::string = IrTerm::to_bpl_string ['m] (a.arg.as_raw ());
          out.append (as_.view ());
        }
        out
      },
      block terms => {
        let out: stl::string = stl::string::from_view "{\n";
        let n: i64 = terms.size ();
        let i: i64 = 0;
        let nl: stl::string = stl::string::from_view "\n";
        for i < n {
          let t: IrTerm 'm = terms.get i;
          let ts: stl::string = IrTerm::to_bpl_string (&t);
          let tlen: i64 = ts.size ();
          let start: i64 = 0;
          let sub: StringView = ts.view ();
          for start < tlen {
            let pos: i64 = ts.find (&nl, start);
            out.append "  ";
            if pos < 0 {
              let rem: StringView = sub.substr (start, tlen - start);
              out.append rem;
              out.append "\n";
              start <- tlen;
            } else {
              let line: StringView = sub.substr (start, pos - start + 1);
              out.append line;
              start <- pos + 1;
            }
          }
          i <- i + 1;
        }
        out.append "}";
        out
      },
      const_t lit => lit.to_string (),
      injection inj => {
        let type_needs_p: bool = match inj.variant_type.data {
          app_t _ => true,
          forall_t _ => true,
          fun_t _ => true,
          lambda_t _ => true,
          _ => false
        };
        let out: stl::string = stl::string::from_view "variant{";
        if type_needs_p { out.append "("; }
        let vt: stl::string = ir_type_to_string (&inj.variant_type);
        out.append (vt.view ());
        if type_needs_p { out.append ")"; }
        out.append " ";
        out.append (inj.tag.view ());
        out.append " = ";
        if inj.value.is_set () {
          let vs: stl::string = IrTerm::to_bpl_string ['m] (inj.value.as_raw ());
          out.append (vs.view ());
        }
        out.append "}";
        out
      },
      lambda l => {
        let out: stl::string = stl::string::from_view "\\(";
        out.append (l.arg.id.view ());
        out.append ": ";
        let at: stl::string = ir_type_to_string (&l.arg.typ);
        out.append (at.view ());
        out.append ") -> ";
        if l.body.is_set () {
          let bs: stl::string = IrTerm::to_bpl_string ['m] (l.body.as_raw ());
          out.append (bs.view ());
        }
        out
      },
      let_t lt => {
        let out: stl::string = stl::string::from_view "let ";
        out.append (lt.var.view ());
        if lt.var_type.has_value () {
          out.append ": ";
          let vt: IrType 'm = lt.var_type.get_value ();
          let vts: stl::string = ir_type_to_string (&vt);
          out.append (vts.view ());
        }
        out.append " = ";
        if lt.value.is_set () {
          let vs: stl::string = IrTerm::to_bpl_string ['m] (lt.value.as_raw ());
          out.append (vs.view ());
        }
        out
      },
      match_t m => {
        let out: stl::string = stl::string::from_view "case ";
        if m.term.is_set () {
          let ts: stl::string = IrTerm::to_bpl_string ['m] (m.term.as_raw ());
          out.append (ts.view ());
        }
        out.append " {";
        let n: i64 = m.arms.size ();
        if n == 1 {
          let arm: MatchArm 'm (IrTerm 'm) = m.arms.get 0;
          out.append " ";
          if arm.tag == stl::string::from_view "_" {
            out.append "_ -> ";
          } else {
            out.append (arm.tag.view ());
            out.append " ";
            out.append (arm.arg.view ());
            out.append " -> ";
          }
          if arm.body.is_set () {
            let bs: stl::string = IrTerm::to_bpl_string ['m] (arm.body.as_raw ());
            out.append (bs.view ());
          }
          out.append " }";
        } else if n > 1 {
          out.append "\n";
          let i: i64 = 0;
          for i < n {
            if i > 0 { out.append "\n"; }
            out.append "    ";
            let arm: MatchArm 'm (IrTerm 'm) = m.arms.get i;
            if arm.tag == stl::string::from_view "_" {
              out.append "_ -> ";
            } else {
              out.append (arm.tag.view ());
              out.append " ";
              out.append (arm.arg.view ());
              out.append " -> ";
            }
            if arm.body.is_set () {
              let bs: stl::string = IrTerm::to_bpl_string ['m] (arm.body.as_raw ());
              out.append (bs.view ());
            }
            i <- i + 1;
          }
          out.append "}";
        } else {
          out.append "}";
        }
        out
      },
      projection p => {
        let out: stl::string = if !(p.term.is_set ()) {
          stl::string::from_view ""
        } else {
          IrTerm::to_bpl_string ['m] (p.term.as_raw ())
        };
        out.append ".";
        out.append (p.label.view ());
        out
      },
      return_t r => {
        let out: stl::string = stl::string::from_view "return ";
        if r.is_set () {
          let rs: stl::string = IrTerm::to_bpl_string ['m] (r.as_raw ());
          out.append (rs.view ());
        }
        out
      },
      loop_t b => {
        let out: stl::string = stl::string::from_view "for ";
        if b.is_set () {
          let bs: stl::string = IrTerm::to_bpl_string ['m] (b.as_raw ());
          out.append (bs.view ());
        }
        out
      },
      break_t _ => stl::string::from_view "break",
      continue_t _ => stl::string::from_view "continue",
      try_t e => {
        let out: stl::string = stl::string::from_view "(";
        if e.is_set () {
          let es: stl::string = IrTerm::to_bpl_string ['m] (e.as_raw ());
          out.append (es.view ());
        }
        out.append ")?";
        out
      },
      region_t r => {
        let out: stl::string = stl::string::from_view "region ";
        out.append (r.name.view ());
        out.append " : ";
        out.append (r.parent.view ());
        out.append " ";
        if r.body.is_set () {
          let bs: stl::string = IrTerm::to_bpl_string ['m] (r.body.as_raw ());
          out.append (bs.view ());
        }
        out
      },
      struct_t vals => {
        let out: stl::string = stl::string::from_view "struct{";
        let n: i64 = vals.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let lv: LabelValue 'm (IrTerm 'm) = vals.get i;
          out.append (lv.label.view ());
          out.append " = ";
          if lv.value.is_set () {
            let vs: stl::string = IrTerm::to_bpl_string ['m] (lv.value.as_raw ());
            out.append (vs.view ());
          }
          i <- i + 1;
        }
        out.append "}";
        out
      },
      tuple_t elems => {
        let out: stl::string = stl::string::from_view "(";
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let e: IrTerm 'm = elems.get i;
          let es: stl::string = IrTerm::to_bpl_string (&e);
          out.append (es.view ());
          i <- i + 1;
        }
        out.append ")";
        out
      },
      type_abs ta => {
        let out: stl::string = stl::string::from_view "Λ";
        let tps: stl::string = ir_type_param_to_string (&ta.param);
        out.append (tps.view ());
        out.append ". ";
        if ta.body.is_set () {
          let bs: stl::string = IrTerm::to_bpl_string ['m] (ta.body.as_raw ());
          out.append (bs.view ());
        }
        out
      },
      var_t v => v
    };

    if !(self.typ.has_value ()) {
      return inner
    }

    let term_needs_p: bool = match self.data {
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
    };
    let t: IrType 'm = self.typ.get_value ();
    let type_needs_p: bool = match t.data {
      app_t _ => true,
      forall_t _ => true,
      fun_t _ => true,
      lambda_t _ => true,
      _ => false
    };
    let res: stl::string = stl::string::from_view "";
    if term_needs_p { res.append "("; }
    res.append (inner.view ());
    if term_needs_p { res.append ")"; }
    res.append ":";
    if type_needs_p { res.append "("; }
    let ts: stl::string = ir_type_to_string (&t);
    res.append (ts.view ());
    if type_needs_p { res.append ")"; }
    res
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
  let new_typ: Optional (IrType 'm) = if term.typ.has_value () {
    let t: IrType 'm = term.typ.get_value ();
    Optional::make_optional [IrType 'm] (ir_substitute_type (reg, &t, source, target))
  } else {
    Optional::none [IrType 'm] ()
  };
  let new_data: IrTermData 'm (IrTerm 'm) = match term.data {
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
      let out: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm 'm = terms.get i;
        out.push_back (ir_substitute_type_in_term (reg, &t, source, target));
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
      let new_vt: Optional (IrType 'm) = if lt.var_type.has_value () {
        let vt: IrType 'm = lt.var_type.get_value ();
        Optional::make_optional [IrType 'm] (ir_substitute_type (reg, &vt, source, target))
      } else {
        Optional::none [IrType 'm] ()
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
      let new_arms: stl::vector (MatchArm 'm (IrTerm 'm)) = stl::vector::mk [MatchArm 'm (IrTerm 'm)] ();
      let n: i64 = m.arms.size ();
      let i: i64 = 0;
      for i < n {
        let arm: MatchArm 'm (IrTerm 'm) = m.arms.get i;
        new_arms.push_back (struct {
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
      let new_rt: Optional (IrType 'm) = if p.reduced_type.has_value () {
        let rt: IrType 'm = p.reduced_type.get_value ();
        Optional::make_optional [IrType 'm] (ir_substitute_type (reg, &rt, source, target))
      } else {
        Optional::none [IrType 'm] ()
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
      let new_vals: stl::vector (LabelValue 'm (IrTerm 'm)) = stl::vector::mk [LabelValue 'm (IrTerm 'm)] ();
      let n: i64 = vals.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue 'm (IrTerm 'm) = vals.get i;
        new_vals.push_back (struct {
          label = lv.label,
          value = sub_term_ptr (reg, &lv.value, source, target)
        });
        i <- i + 1;
      }
      variant { (IrTermData 'm (IrTerm 'm)) struct_t = new_vals }
    },
    tuple_t elems => {
      let out: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm 'm = elems.get i;
        out.push_back (ir_substitute_type_in_term (reg, &e, source, target));
        i <- i + 1;
      }
      variant { (IrTermData 'm (IrTerm 'm)) tuple_t = out }
    },
    type_abs ta => {
      let new_bounds: stl::vector (IrType 'm) = stl::vector::mk [IrType 'm] ();
      let n: i64 = ta.param.bounds.size ();
      let i: i64 = 0;
      for i < n {
        let b: IrType 'm = ta.param.bounds.get i;
        new_bounds.push_back (ir_substitute_type (reg, &b, source, target));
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
