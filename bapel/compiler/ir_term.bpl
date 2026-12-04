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
          cur <- *(ta.body.get ());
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
          cur <- *(l.body.get ());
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
      continue_t _ => String::from_view "continue"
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
}
