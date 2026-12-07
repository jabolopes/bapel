implements bapel.compiler.ir

imports {
  bapel.core
  bapel.stl
}

pub type MatchArm ['e] = struct {
  tag: String,
  arg: String,
  body: SharedPtr 'e,
  index: Optional i64
}

pub type LabelValue ['e] = struct {
  label: String,
  value: SharedPtr 'e
}

pub type IrTermData ['e] = variant {
  app_term struct {
    fun: SharedPtr 'e,
    arg: SharedPtr 'e
  },
  app_type struct {
    fun: SharedPtr 'e,
    arg: IrType
  },
  assign struct {
    arg: SharedPtr 'e,
    ret: SharedPtr 'e
  },
  block Vector 'e,
  const_t IrLiteral,
  injection struct {
    variant_type: IrType,
    tag: String,
    value: SharedPtr 'e,
    tag_index: Optional i64
  },
  lambda struct {
    arg: FunctionArg,
    body: SharedPtr 'e
  },
  let_t struct {
    var: String,
    var_type: Optional IrType,
    value: SharedPtr 'e
  },
  match_t struct {
    term: SharedPtr 'e,
    arms: Vector (MatchArm 'e)
  },
  projection struct {
    term: SharedPtr 'e,
    label: String,
    reduced_type: Optional IrType
  },
  return_t SharedPtr 'e,
  for_t struct {
    cond: SharedPtr 'e,
    body: SharedPtr 'e
  },
  break_t (),
  continue_t (),
  try_t SharedPtr 'e,
  set_t struct {
    term: SharedPtr 'e,
    values: Vector (LabelValue 'e),
    reduced_type: Optional IrType
  },
  struct_t Vector (LabelValue 'e),
  tuple_t Vector 'e,
  type_abs struct {
    param: TypeParam IrType,
    body: SharedPtr 'e
  },
  var_t String
}

pub type IrTerm = struct {
  data: IrTermData IrTerm,
  typ: Optional IrType,
  pos: Pos
}

impl IrTerm {
  fn mk(data: IrTermData IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    struct { data = data, typ = typ, pos = pos }
  }

  fn new_var(id: String) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) var_t = id },
      Optional::none [IrType] (),
      Pos::empty ()
    )
  }

  fn new_const(lit: IrLiteral) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) const_t = lit },
      Optional::none [IrType] (),
      Pos::empty ()
    )
  }

  fn new_tuple(elems: Vector IrTerm) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) tuple_t = elems },
      Optional::none [IrType] (),
      Pos::empty ()
    )
  }

  fn new_unit() -> IrTerm {
    IrTerm::new_tuple (Vector::mk [IrTerm] ())
  }

  fn new_app_term(fun: IrTerm, arg: IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) app_term = struct {
        fun = SharedPtr::make_shared [IrTerm] fun,
        arg = SharedPtr::make_shared [IrTerm] arg
      } },
      typ,
      pos
    )
  }

  fn new_app_type(fun: IrTerm, arg: IrType, typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) app_type = struct {
        fun = SharedPtr::make_shared [IrTerm] fun,
        arg = arg
      } },
      typ,
      pos
    )
  }

  fn new_assign(arg: IrTerm, ret: IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) assign = struct {
        arg = SharedPtr::make_shared [IrTerm] arg,
        ret = SharedPtr::make_shared [IrTerm] ret
      } },
      typ,
      pos
    )
  }

  fn new_block(terms: Vector IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (variant { (IrTermData IrTerm) block = terms }, typ, pos)
  }

  fn new_injection(
    variant_type: IrType,
    tag: String,
    value: IrTerm,
    tag_index: Optional i64,
    typ: Optional IrType,
    pos: Pos
  ) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) injection = struct {
        variant_type = variant_type,
        tag = tag,
        value = SharedPtr::make_shared [IrTerm] value,
        tag_index = tag_index
      } },
      typ,
      pos
    )
  }

  fn new_lambda(arg: FunctionArg, body: IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) lambda = struct {
        arg = arg,
        body = SharedPtr::make_shared [IrTerm] body
      } },
      typ,
      pos
    )
  }

  fn new_let(
    var: String,
    var_type: Optional IrType,
    value: IrTerm,
    typ: Optional IrType,
    pos: Pos
  ) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) let_t = struct {
        var = var,
        var_type = var_type,
        value = SharedPtr::make_shared [IrTerm] value
      } },
      typ,
      pos
    )
  }

  fn new_match(term: IrTerm, arms: Vector (MatchArm IrTerm), typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) match_t = struct {
        term = SharedPtr::make_shared [IrTerm] term,
        arms = arms
      } },
      typ,
      pos
    )
  }

  fn new_projection(
    term: IrTerm,
    label: String,
    reduced_type: Optional IrType,
    typ: Optional IrType,
    pos: Pos
  ) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) projection = struct {
        term = SharedPtr::make_shared [IrTerm] term,
        label = label,
        reduced_type = reduced_type
      } },
      typ,
      pos
    )
  }

  fn new_return(expr: IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) return_t = SharedPtr::make_shared [IrTerm] expr },
      typ,
      pos
    )
  }

  fn new_set(
    term: IrTerm,
    values: Vector (LabelValue IrTerm),
    reduced_type: Optional IrType,
    typ: Optional IrType,
    pos: Pos
  ) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) set_t = struct {
        term = SharedPtr::make_shared [IrTerm] term,
        values = values,
        reduced_type = reduced_type
      } },
      typ,
      pos
    )
  }

  fn new_struct(values: Vector (LabelValue IrTerm), typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (variant { (IrTermData IrTerm) struct_t = values }, typ, pos)
  }

  fn new_type_abs(param: TypeParam IrType, body: IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    IrTerm::mk (
      variant { (IrTermData IrTerm) type_abs = struct {
        param = param,
        body = SharedPtr::make_shared [IrTerm] body
      } },
      typ,
      pos
    )
  }

  fn app_types(self: &Self) -> (IrTerm, Vector IrType) {
    match (*self).data {
      app_type at => {
        let res: (IrTerm, Vector IrType) = IrTerm::app_types (at.fun.get ());
        let types: Vector IrType = res.1;
        types.push_back at.arg;
        (res.0, types)
      },
      _ => (*self, Vector::mk [IrType] ())
    }
  }

  fn app_args(self: &Self) -> (IrTerm, Vector IrType, IrTerm) {
    match (*self).data {
      app_term at => {
        let app_t: (IrTerm, Vector IrType) = IrTerm::app_types (at.fun.get ());
        (app_t.0, app_t.1, *(at.arg.get ()))
      },
      _ => (*self, Vector::mk [IrType] (), IrTerm::new_tuple (Vector::mk [IrTerm] ()))
    }
  }

  fn to_function(self: &Self) -> (Vector (TypeParam IrType), Vector FunctionArg, IrTerm) {
    let tvars: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
    let args: Vector FunctionArg = Vector::mk [FunctionArg] ();
    let cur: IrTerm = *self;
    let peeling_t: bool = true;
    for peeling_t {
      match cur.data {
        type_abs ta => {
          tvars.push_back ta.param;
          let next: IrTerm = *(ta.body.get ());
          cur <- next;
          ()
        },
        _ => {
          peeling_t <- false;
          ()
        }
      }
    }
    let peeling_l: bool = true;
    for peeling_l {
      match cur.data {
        lambda l => {
          args.push_back l.arg;
          let next: IrTerm = *(l.body.get ());
          cur <- next;
          ()
        },
        _ => {
          peeling_l <- false;
          ()
        }
      }
    }
    (tvars, args, cur)
  }

  fn to_string(self: &Self) -> String {
    let s: String = match (*self).data {
      app_term c => {
        let out: String = IrTerm::to_string (c.fun.get ());
        out.append " ";
        let a: String = IrTerm::to_string (c.arg.get ());
        out.append (a.view ());
        out
      },
      app_type c => {
        let out: String = IrTerm::to_string (c.fun.get ());
        out.append " [";
        let a: String = c.arg.to_string ();
        out.append (a.view ());
        out.append "]";
        out
      },
      assign c => {
        let out: String = IrTerm::to_string (c.ret.get ());
        out.append " <- ";
        let a: String = IrTerm::to_string (c.arg.get ());
        out.append (a.view ());
        out
      },
      block terms => {
        let out: String = String::from_view "{\n";
        let n: i64 = terms.size ();
        let i: i64 = 0;
        for i < n {
          let t: IrTerm = terms.get i;
          out.append "  ";
          let ts: String = t.to_string ();
          out.append (ts.view ());
          out.append "\n";
          i <- i + 1;
        }
        out.append "}";
        out
      },
      const_t lit => match lit {
        int_lit v => i64_to_string v,
        float_lit _ => String::from_view "<float>",
        rune_lit v => v,
        str_lit v => v
      },
      injection c => {
        let out: String = String::from_view "variant{";
        let vt: String = c.variant_type.to_string ();
        out.append (vt.view ());
        out.append " ";
        out.append (c.tag.view ());
        out.append " = ";
        let vs: String = IrTerm::to_string (c.value.get ());
        out.append (vs.view ());
        out.append "}";
        out
      },
      lambda c => {
        let out: String = String::from_view "\\(";
        out.append (c.arg.id.view ());
        out.append ": ";
        let at: String = c.arg.typ.to_string ();
        out.append (at.view ());
        out.append ") -> ";
        let bs: String = IrTerm::to_string (c.body.get ());
        out.append (bs.view ());
        out
      },
      let_t c => {
        let out: String = String::from_view "let ";
        out.append (c.var.view ());
        if c.var_type.has_value () {
          out.append ": ";
          let vt: IrType = c.var_type.get_value ();
          let vts: String = vt.to_string ();
          out.append (vts.view ());
        }
        out.append " = ";
        let vs: String = IrTerm::to_string (c.value.get ());
        out.append (vs.view ());
        out
      },
      match_t c => {
        let out: String = String::from_view "case ";
        let ts: String = IrTerm::to_string (c.term.get ());
        out.append (ts.view ());
        out.append " {";
        let n: i64 = c.arms.size ();
        let i: i64 = 0;
        for i < n {
          let arm: MatchArm IrTerm = c.arms.get i;
          out.append "\n  ";
          out.append (arm.tag.view ());
          out.append " ";
          out.append (arm.arg.view ());
          out.append " -> ";
          let bs: String = IrTerm::to_string (arm.body.get ());
          out.append (bs.view ());
          i <- i + 1;
        }
        out.append "}";
        out
      },
      projection c => {
        let out: String = IrTerm::to_string (c.term.get ());
        out.append ".";
        out.append (c.label.view ());
        out
      },
      return_t expr => {
        let out: String = String::from_view "return ";
        let es: String = IrTerm::to_string (expr.get ());
        out.append (es.view ());
        out
      },
      set_t c => {
        let out: String = String::from_view "set ";
        let ts: String = IrTerm::to_string (c.term.get ());
        out.append (ts.view ());
        out
      },
      struct_t values => {
        let out: String = String::from_view "struct{";
        let n: i64 = values.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let lv: LabelValue IrTerm = values.get i;
          out.append (lv.label.view ());
          out.append " = ";
          let vs: String = IrTerm::to_string (lv.value.get ());
          out.append (vs.view ());
          i <- i + 1;
        }
        out.append "}";
        out
      },
      tuple_t elems => {
        let out: String = String::from_view "(";
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let e: IrTerm = elems.get i;
          let es: String = e.to_string ();
          out.append (es.view ());
          i <- i + 1;
        }
        out.append ")";
        out
      },
      type_abs c => {
        let out: String = String::from_view "/\\'";
        out.append (c.param.var.view ());
        out.append ". ";
        let bs: String = IrTerm::to_string (c.body.get ());
        out.append (bs.view ());
        out
      },
      var_t id => id,
      for_t f => {
        let out: String = String::from_view "for ";
        let cs: String = IrTerm::to_string (f.cond.get ());
        let bs: String = IrTerm::to_string (f.body.get ());
        out.append (cs.view ());
        out.append " ";
        out.append (bs.view ());
        out
      },
      break_t _ => String::from_view "break",
      continue_t _ => String::from_view "continue",
      try_t e => {
        let out: String = String::from_view "(";
        let es: String = IrTerm::to_string (e.get ());
        out.append (es.view ());
        out.append ")?";
        out
      }
    };
    if (*self).typ.has_value () {
      let t: IrType = (*self).typ.get_value ();
      let ts: String = t.to_string ();
      let out: String = String::from_view "(";
      out.append (s.view ());
      out.append ":";
      out.append (ts.view ());
      out.append ")";
      return out;
    }
    s
  }

  fn new_for(cond: IrTerm, body: IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    struct {
      data = variant {
        (IrTermData IrTerm) for_t = struct {
          cond = SharedPtr::make_shared [IrTerm] cond,
          body = SharedPtr::make_shared [IrTerm] body
        }
      },
      typ = typ,
      pos = pos
    }
  }

  fn new_break(typ: Optional IrType, pos: Pos) -> IrTerm {
    struct {
      data = variant {
        (IrTermData IrTerm) break_t = ()
      },
      typ = typ,
      pos = pos
    }
  }

  fn new_continue(typ: Optional IrType, pos: Pos) -> IrTerm {
    struct {
      data = variant {
        (IrTermData IrTerm) continue_t = ()
      },
      typ = typ,
      pos = pos
    }
  }

  fn new_try(expr: IrTerm, typ: Optional IrType, pos: Pos) -> IrTerm {
    struct {
      data = variant {
        (IrTermData IrTerm) try_t = SharedPtr::make_shared [IrTerm] expr
      },
      typ = typ,
      pos = pos
    }
  }

  fn to_bpl_string(self: &Self) -> String {
    let inner: String = match (*self).data {
      app_term at => {
        let fun_is_lam: bool = if at.fun.is_null () {
          false
        } else {
          match (*(at.fun.get ())).data {
            lambda _ => true,
            _ => false
          }
        };
        let arg_needs_p: bool = if at.arg.is_null () {
          false
        } else {
          match (*(at.arg.get ())).data {
            app_term _ => true,
            lambda _ => true,
            _ => false
          }
        };
        let out: String = String::from_view "";
        if fun_is_lam { out.append "("; }
        if !(at.fun.is_null ()) {
          let fs: String = IrTerm::to_bpl_string (at.fun.get ());
          out.append (fs.view ());
        }
        if fun_is_lam { out.append ")"; }
        out.append " ";
        if arg_needs_p { out.append "("; }
        if !(at.arg.is_null ()) {
          let as_: String = IrTerm::to_bpl_string (at.arg.get ());
          out.append (as_.view ());
        }
        if arg_needs_p { out.append ")"; }
        out
      },
      app_type at => {
        let out: String = if at.fun.is_null () {
          String::from_view ""
        } else {
          IrTerm::to_bpl_string (at.fun.get ())
        };
        out.append " [";
        let as_: String = ir_type_to_string (&at.arg);
        out.append (as_.view ());
        out.append "]";
        out
      },
      assign a => {
        let out: String = if a.ret.is_null () {
          String::from_view ""
        } else {
          IrTerm::to_bpl_string (a.ret.get ())
        };
        out.append " <- ";
        if !(a.arg.is_null ()) {
          let as_: String = IrTerm::to_bpl_string (a.arg.get ());
          out.append (as_.view ());
        }
        out
      },
      block terms => {
        let out: String = String::from_view "{\n";
        let n: i64 = terms.size ();
        let i: i64 = 0;
        let nl: String = String::from_view "\n";
        for i < n {
          let t: IrTerm = terms.get i;
          let ts: String = IrTerm::to_bpl_string (&t);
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
        let out: String = String::from_view "variant{";
        if type_needs_p { out.append "("; }
        let vt: String = ir_type_to_string (&inj.variant_type);
        out.append (vt.view ());
        if type_needs_p { out.append ")"; }
        out.append " ";
        out.append (inj.tag.view ());
        out.append " = ";
        if !(inj.value.is_null ()) {
          let vs: String = IrTerm::to_bpl_string (inj.value.get ());
          out.append (vs.view ());
        }
        out.append "}";
        out
      },
      lambda l => {
        let out: String = String::from_view "\\(";
        out.append (l.arg.id.view ());
        out.append ": ";
        let at: String = ir_type_to_string (&l.arg.typ);
        out.append (at.view ());
        out.append ") -> ";
        if !(l.body.is_null ()) {
          let bs: String = IrTerm::to_bpl_string (l.body.get ());
          out.append (bs.view ());
        }
        out
      },
      let_t lt => {
        let out: String = String::from_view "let ";
        out.append (lt.var.view ());
        if lt.var_type.has_value () {
          out.append ": ";
          let vt: IrType = lt.var_type.get_value ();
          let vts: String = ir_type_to_string (&vt);
          out.append (vts.view ());
        }
        out.append " = ";
        if !(lt.value.is_null ()) {
          let vs: String = IrTerm::to_bpl_string (lt.value.get ());
          out.append (vs.view ());
        }
        out
      },
      match_t m => {
        let out: String = String::from_view "case ";
        if !(m.term.is_null ()) {
          let ts: String = IrTerm::to_bpl_string (m.term.get ());
          out.append (ts.view ());
        }
        out.append " {";
        let n: i64 = m.arms.size ();
        if n == 1 {
          let arm: MatchArm IrTerm = m.arms.get 0;
          out.append " ";
          if arm.tag == String::from_view "_" {
            out.append "_ -> ";
          } else {
            out.append (arm.tag.view ());
            out.append " ";
            out.append (arm.arg.view ());
            out.append " -> ";
          }
          if !(arm.body.is_null ()) {
            let bs: String = IrTerm::to_bpl_string (arm.body.get ());
            out.append (bs.view ());
          }
          out.append " }";
        } else if n > 1 {
          out.append "\n";
          let i: i64 = 0;
          for i < n {
            if i > 0 { out.append "\n"; }
            out.append "    ";
            let arm: MatchArm IrTerm = m.arms.get i;
            if arm.tag == String::from_view "_" {
              out.append "_ -> ";
            } else {
              out.append (arm.tag.view ());
              out.append " ";
              out.append (arm.arg.view ());
              out.append " -> ";
            }
            if !(arm.body.is_null ()) {
              let bs: String = IrTerm::to_bpl_string (arm.body.get ());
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
        let out: String = if p.term.is_null () {
          String::from_view ""
        } else {
          IrTerm::to_bpl_string (p.term.get ())
        };
        out.append ".";
        out.append (p.label.view ());
        out
      },
      return_t r => {
        let out: String = String::from_view "return ";
        if !(r.is_null ()) {
          let rs: String = IrTerm::to_bpl_string (r.get ());
          out.append (rs.view ());
        }
        out
      },
      for_t f => {
        let out: String = String::from_view "for ";
        if !(f.cond.is_null ()) {
          let cs: String = IrTerm::to_bpl_string (f.cond.get ());
          out.append (cs.view ());
        }
        out.append " ";
        if !(f.body.is_null ()) {
          let bs: String = IrTerm::to_bpl_string (f.body.get ());
          out.append (bs.view ());
        }
        out
      },
      break_t _ => String::from_view "break",
      continue_t _ => String::from_view "continue",
      try_t e => {
        let out: String = String::from_view "(";
        if !(e.is_null ()) {
          let es: String = IrTerm::to_bpl_string (e.get ());
          out.append (es.view ());
        }
        out.append ")?";
        out
      },
      set_t st => {
        let out: String = String::from_view "set ";
        if !(st.term.is_null ()) {
          let ts: String = IrTerm::to_bpl_string (st.term.get ());
          out.append (ts.view ());
        }
        out.append " {";
        let n: i64 = st.values.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let lv: LabelValue IrTerm = st.values.get i;
          out.append (lv.label.view ());
          out.append " = ";
          if !(lv.value.is_null ()) {
            let vs: String = IrTerm::to_bpl_string (lv.value.get ());
            out.append (vs.view ());
          }
          i <- i + 1;
        }
        out.append "}";
        out
      },
      struct_t vals => {
        let out: String = String::from_view "struct{";
        let n: i64 = vals.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let lv: LabelValue IrTerm = vals.get i;
          out.append (lv.label.view ());
          out.append " = ";
          if !(lv.value.is_null ()) {
            let vs: String = IrTerm::to_bpl_string (lv.value.get ());
            out.append (vs.view ());
          }
          i <- i + 1;
        }
        out.append "}";
        out
      },
      tuple_t elems => {
        let out: String = String::from_view "(";
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          if i > 0 { out.append ", "; }
          let e: IrTerm = elems.get i;
          let es: String = IrTerm::to_bpl_string (&e);
          out.append (es.view ());
          i <- i + 1;
        }
        out.append ")";
        out
      },
      type_abs ta => {
        let out: String = String::from_view "Λ";
        let tps: String = ir_type_param_to_string (&ta.param);
        out.append (tps.view ());
        out.append ". ";
        if !(ta.body.is_null ()) {
          let bs: String = IrTerm::to_bpl_string (ta.body.get ());
          out.append (bs.view ());
        }
        out
      },
      var_t v => v
    };

    if !((*self).typ.has_value ()) {
      return inner
    }

    let term_needs_p: bool = match (*self).data {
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
    let t: IrType = (*self).typ.get_value ();
    let type_needs_p: bool = match t.data {
      app_t _ => true,
      forall_t _ => true,
      fun_t _ => true,
      lambda_t _ => true,
      _ => false
    };
    let res: String = String::from_view "";
    if term_needs_p { res.append "("; }
    res.append (inner.view ());
    if term_needs_p { res.append ")"; }
    res.append ":";
    if type_needs_p { res.append "("; }
    let ts: String = ir_type_to_string (&t);
    res.append (ts.view ());
    if type_needs_p { res.append ")"; }
    res
  }
}

fn sub_term_ptr(p: &SharedPtr IrTerm, source: &IrType, target: &IrType) -> SharedPtr IrTerm {
  if p.is_null () {
    *p
  } else {
    SharedPtr::make_shared [IrTerm] (ir_substitute_type_in_term (p.get (), source, target))
  }
}

pub fn ir_substitute_type_in_term(term: &IrTerm, source: &IrType, target: &IrType) -> IrTerm {
  let new_typ: Optional IrType = if (*term).typ.has_value () {
    let t: IrType = (*term).typ.get_value ();
    Optional::make_optional [IrType] (ir_substitute_type (&t, source, target))
  } else {
    Optional::none [IrType] ()
  };
  let new_data: IrTermData IrTerm = match (*term).data {
    app_term at => variant {
      (IrTermData IrTerm) app_term = struct {
        fun = sub_term_ptr (&at.fun, source, target),
        arg = sub_term_ptr (&at.arg, source, target)
      }
    },
    app_type at => variant {
      (IrTermData IrTerm) app_type = struct {
        fun = sub_term_ptr (&at.fun, source, target),
        arg = ir_substitute_type (&at.arg, source, target)
      }
    },
    assign a => variant {
      (IrTermData IrTerm) assign = struct {
        arg = sub_term_ptr (&a.arg, source, target),
        ret = sub_term_ptr (&a.ret, source, target)
      }
    },
    block terms => {
      let out: Vector IrTerm = Vector::mk [IrTerm] ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm = terms.get i;
        out.push_back (ir_substitute_type_in_term (&t, source, target));
        i <- i + 1;
      }
      variant { (IrTermData IrTerm) block = out }
    },
    injection inj => variant {
      (IrTermData IrTerm) injection = struct {
        variant_type = ir_substitute_type (&inj.variant_type, source, target),
        tag = inj.tag,
        value = sub_term_ptr (&inj.value, source, target),
        tag_index = inj.tag_index
      }
    },
    lambda l => variant {
      (IrTermData IrTerm) lambda = struct {
        arg = struct {
          id = l.arg.id,
          typ = ir_substitute_type (&l.arg.typ, source, target)
        },
        body = sub_term_ptr (&l.body, source, target)
      }
    },
    let_t lt => {
      let new_vt: Optional IrType = if lt.var_type.has_value () {
        let vt: IrType = lt.var_type.get_value ();
        Optional::make_optional [IrType] (ir_substitute_type (&vt, source, target))
      } else {
        Optional::none [IrType] ()
      };
      variant {
        (IrTermData IrTerm) let_t = struct {
          var = lt.var,
          var_type = new_vt,
          value = sub_term_ptr (&lt.value, source, target)
        }
      }
    },
    match_t m => {
      let new_arms: Vector (MatchArm IrTerm) = Vector::mk [MatchArm IrTerm] ();
      let n: i64 = m.arms.size ();
      let i: i64 = 0;
      for i < n {
        let arm: MatchArm IrTerm = m.arms.get i;
        new_arms.push_back (struct {
          tag = arm.tag,
          arg = arm.arg,
          body = sub_term_ptr (&arm.body, source, target),
          index = arm.index
        });
        i <- i + 1;
      }
      variant {
        (IrTermData IrTerm) match_t = struct {
          term = sub_term_ptr (&m.term, source, target),
          arms = new_arms
        }
      }
    },
    projection p => {
      let new_rt: Optional IrType = if p.reduced_type.has_value () {
        let rt: IrType = p.reduced_type.get_value ();
        Optional::make_optional [IrType] (ir_substitute_type (&rt, source, target))
      } else {
        Optional::none [IrType] ()
      };
      variant {
        (IrTermData IrTerm) projection = struct {
          term = sub_term_ptr (&p.term, source, target),
          label = p.label,
          reduced_type = new_rt
        }
      }
    },
    return_t r => variant {
      (IrTermData IrTerm) return_t = sub_term_ptr (&r, source, target)
    },
    try_t e => variant {
      (IrTermData IrTerm) try_t = sub_term_ptr (&e, source, target)
    },
    for_t f => variant {
      (IrTermData IrTerm) for_t = struct {
        cond = sub_term_ptr (&f.cond, source, target),
        body = sub_term_ptr (&f.body, source, target)
      }
    },
    set_t st => {
      let new_vals: Vector (LabelValue IrTerm) = Vector::mk [LabelValue IrTerm] ();
      let n: i64 = st.values.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue IrTerm = st.values.get i;
        new_vals.push_back (struct {
          label = lv.label,
          value = sub_term_ptr (&lv.value, source, target)
        });
        i <- i + 1;
      }
      let new_rt: Optional IrType = if st.reduced_type.has_value () {
        let rt: IrType = st.reduced_type.get_value ();
        Optional::make_optional [IrType] (ir_substitute_type (&rt, source, target))
      } else {
        Optional::none [IrType] ()
      };
      variant {
        (IrTermData IrTerm) set_t = struct {
          term = sub_term_ptr (&st.term, source, target),
          values = new_vals,
          reduced_type = new_rt
        }
      }
    },
    struct_t vals => {
      let new_vals: Vector (LabelValue IrTerm) = Vector::mk [LabelValue IrTerm] ();
      let n: i64 = vals.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue IrTerm = vals.get i;
        new_vals.push_back (struct {
          label = lv.label,
          value = sub_term_ptr (&lv.value, source, target)
        });
        i <- i + 1;
      }
      variant { (IrTermData IrTerm) struct_t = new_vals }
    },
    tuple_t elems => {
      let out: Vector IrTerm = Vector::mk [IrTerm] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm = elems.get i;
        out.push_back (ir_substitute_type_in_term (&e, source, target));
        i <- i + 1;
      }
      variant { (IrTermData IrTerm) tuple_t = out }
    },
    type_abs ta => {
      let new_bounds: Vector IrType = Vector::mk [IrType] ();
      let n: i64 = ta.param.bounds.size ();
      let i: i64 = 0;
      for i < n {
        let b: IrType = ta.param.bounds.get i;
        new_bounds.push_back (ir_substitute_type (&b, source, target));
        i <- i + 1;
      }
      variant {
        (IrTermData IrTerm) type_abs = struct {
          param = struct {
            var = ta.param.var,
            kind = ta.param.kind,
            bounds = new_bounds
          },
          body = sub_term_ptr (&ta.body, source, target)
        }
      }
    },
    _ => (*term).data
  };
  struct {
    data = new_data,
    typ = new_typ,
    pos = (*term).pos
  }
}
