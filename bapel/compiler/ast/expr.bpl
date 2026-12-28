implements bapel.compiler.ast

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}

scope ['m: Region] {
  pub type AstStructPatField ['p] = struct {
    field: String 'm,
    pat: 'p
  }

  pub type AstPattern = variant {
    pat_var struct { name: String 'm, by_ref: bool },
    pat_tuple Vec 'm (AstPattern 'm),
    pat_struct Vec 'm (AstStructPatField 'm (AstPattern 'm))
  }

  impl AstPattern 'm {
    fn new_var(name: String 'm, by_ref: bool) -> AstPattern 'm {
      variant { (AstPattern 'm) pat_var = struct { name = name, by_ref = by_ref } }
    }

    fn new_tuple(elems: Vec 'm (AstPattern 'm)) -> AstPattern 'm {
      variant { (AstPattern 'm) pat_tuple = elems }
    }

    fn new_struct(fields: Vec 'm (AstStructPatField 'm (AstPattern 'm))) -> AstPattern 'm {
      variant { (AstPattern 'm) pat_struct = fields }
    }

    fn write_bpl(self: &AstPattern 'm, sb: &StringBuilder) -> () {
      match *self {
        pat_var v => {
          if v.by_ref { sb.append "&"; }
          sb.append v.name;
        },
        pat_tuple elems => {
          sb.append "(";
          let n = elems.size ();
          for i in Range.mk (0, n) {
            if i > 0 { sb.append ", "; }
            let p: AstPattern 'm = elems.get i;
            p.write_bpl sb;
          }
          sb.append ")";
        },
        pat_struct fields => {
          sb.append "{";
          let n = fields.size ();
          for i in Range.mk (0, n) {
            if i > 0 { sb.append ", "; }
            let f = fields.get i;
            sb.append f.field;
            sb.append ": ";
            let p: AstPattern 'm = f.pat;
            p.write_bpl sb;
          }
          sb.append "}";
        }
      }
    }

    fn has_bindings(self: &Self) -> bool {
      match *self {
        pat_var v => v.name != "_",
        pat_tuple elems => {
          for e in elems {
            let p: AstPattern 'm = e;
            if p.has_bindings () { return true; }
          }
          false
        },
        pat_struct fields => {
          for f in fields {
            let p: AstPattern 'm = f.pat;
            if p.has_bindings () { return true; }
          }
          false
        }
      }
    }
  }

  pub type AstMatchArm ['e] = struct {
    tag: String 'm,
    pat: AstPattern 'm,
    body: RegionMutPtr 'm 'e,
    index: Optional i64
  }

  pub type AstCondMatchArm ['e] = struct {
    cond: RegionMutPtr 'm 'e,
    body: RegionMutPtr 'm 'e
  }

  pub type AstLabelValue ['e] = struct {
    label: String 'm,
    value: RegionMutPtr 'm 'e
  }

  pub type AstFmtPart ['e] = variant {
    fmt_lit String 'm,
    fmt_expr struct { expr: RegionMutPtr 'm 'e, spec: String 'm }
  }

  pub type AstExprData ['e] = variant {
    ast_app_term struct { fun: RegionMutPtr 'm 'e, arg: RegionMutPtr 'm 'e },
    ast_app_type struct { fun: RegionMutPtr 'm 'e, arg: IrType 'm },
    ast_assign struct { arg: RegionMutPtr 'm 'e, ret: RegionMutPtr 'm 'e },
    ast_block Vec 'm 'e,
    ast_const (IrLiteral 'm),
    ast_injection struct { variant_type: IrType 'm, tag: String 'm, value: RegionMutPtr 'm 'e, tag_index: Optional i64 },
    ast_lambda struct { arg_id: String 'm, arg_type: Optional (IrType 'm), body: RegionMutPtr 'm 'e, captures: Vec 'm (Capture 'm), is_curried_arg: bool },
    ast_let struct { pat: AstPattern 'm, var_type: Optional (IrType 'm), value: RegionMutPtr 'm 'e },
    ast_match struct { expr: RegionMutPtr 'm 'e, arms: Vec 'm (AstMatchArm 'm 'e) },
    ast_projection struct { expr: RegionMutPtr 'm 'e, label: String 'm },
    ast_return RegionMutPtr 'm 'e,
    ast_struct struct { type_name: Optional (IrType 'm), values: Vec 'm (AstLabelValue 'm 'e) },
    ast_tuple Vec 'm 'e,
    ast_type_abs struct { param: TypeParam 'm (IrType 'm), body: RegionMutPtr 'm 'e },
    ast_var String 'm,
    ast_for struct { cond: RegionMutPtr 'm 'e, body: RegionMutPtr 'm 'e },
    ast_for_in struct { pat: AstPattern 'm, iter: RegionMutPtr 'm 'e, body: RegionMutPtr 'm 'e },
    ast_break (),
    ast_continue (),
    ast_try RegionMutPtr 'm 'e,
    ast_region struct { name: String 'm, parent: String 'm, body: RegionMutPtr 'm 'e },
    ast_fmt struct { writer: RegionMutPtr 'm 'e, parts: Vec 'm (AstFmtPart 'm 'e) },
    ast_is struct { expr: RegionMutPtr 'm 'e, tag: String 'm, pat: AstPattern 'm },
    ast_cond_match Vec 'm (AstCondMatchArm 'm 'e)
  }

  pub type AstExpr = struct {
    data: AstExprData 'm (AstExpr 'm),
    pos: Pos 'm
  }

  impl AstExpr 'm {
    fn new_var(id: String 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_var = id }, pos = pos }
    }

    fn new_const(lit: IrLiteral 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_const = lit }, pos = pos }
    }

    fn new_app_term(reg: RegionHandle 'm, fun: AstExpr 'm, arg: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_app_term = struct AstExprData.ast_app_term {
          fun = reg.alloc fun,
          arg = reg.alloc arg
        } },
        pos = pos
      }
    }

    fn new_app_type(reg: RegionHandle 'm, fun: AstExpr 'm, arg: IrType 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_app_type = struct AstExprData.ast_app_type {
          fun = reg.alloc fun,
          arg = arg
        } },
        pos = pos
      }
    }

    fn new_assign(reg: RegionHandle 'm, arg: AstExpr 'm, ret: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_assign = struct AstExprData.ast_assign {
          arg = reg.alloc arg,
          ret = reg.alloc ret
        } },
        pos = pos
      }
    }

    fn new_block(exprs: Vec 'm (AstExpr 'm), pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_block = exprs }, pos = pos }
    }

    fn new_injection(reg: RegionHandle 'm, vtype: IrType 'm, tag: String 'm, val: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_injection = struct AstExprData.ast_injection {
          variant_type = vtype,
          tag = tag,
          value = reg.alloc val,
          tag_index = Optional.none ()
        } },
        pos = pos
      }
    }

    fn new_lambda(reg: RegionHandle 'm, arg: FunctionArg 'm, body: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      AstExpr.new_lambda_ex (reg, arg, body, Vec.mk reg, false, pos)
    }

    fn new_lambda_ex(reg: RegionHandle 'm, arg: FunctionArg 'm, body: AstExpr 'm, captures: Vec 'm (Capture 'm), is_curried_arg: bool, pos: Pos 'm) -> AstExpr 'm {
      AstExpr.new_lambda_opt (reg, arg.id, Optional.some arg.typ, body, captures, is_curried_arg, pos)
    }

    fn new_lambda_opt(reg: RegionHandle 'm, arg_id: String 'm, arg_type: Optional (IrType 'm), body: AstExpr 'm, captures: Vec 'm (Capture 'm), is_curried_arg: bool, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_lambda = struct AstExprData.ast_lambda {
          arg_id = arg_id,
          arg_type = arg_type,
          body = reg.alloc body,
          captures = captures,
          is_curried_arg = is_curried_arg
        } },
        pos = pos
      }
    }

    fn new_let(reg: RegionHandle 'm, pat: AstPattern 'm, var_type: Optional (IrType 'm), val: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_let = struct AstExprData.ast_let {
          pat = pat,
          var_type = var_type,
          value = reg.alloc val
        } },
        pos = pos
      }
    }

    fn new_match(reg: RegionHandle 'm, expr: AstExpr 'm, arms: Vec 'm (AstMatchArm 'm (AstExpr 'm)), pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_match = struct AstExprData.ast_match {
          expr = reg.alloc expr,
          arms = arms
        } },
        pos = pos
      }
    }

    fn new_is(reg: RegionHandle 'm, expr: AstExpr 'm, tag: String 'm, pat: AstPattern 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_is = struct AstExprData.ast_is {
          expr = reg.alloc expr,
          tag = tag,
          pat = pat
        } },
        pos = pos
      }
    }

    fn new_cond_match(arms: Vec 'm (AstCondMatchArm 'm (AstExpr 'm)), pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_cond_match = arms },
        pos = pos
      }
    }

    fn new_projection(reg: RegionHandle 'm, expr: AstExpr 'm, label: String 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_projection = struct AstExprData.ast_projection {
          expr = reg.alloc expr,
          label = label
        } },
        pos = pos
      }
    }

    fn new_return(reg: RegionHandle 'm, expr: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_return = reg.alloc expr }, pos = pos }
    }

    fn new_struct(values: Vec 'm (AstLabelValue 'm (AstExpr 'm)), pos: Pos 'm) -> AstExpr 'm {
      AstExpr.new_named_struct (Optional.none (), values, pos)
    }

    fn new_named_struct(type_name: Optional (IrType 'm), values: Vec 'm (AstLabelValue 'm (AstExpr 'm)), pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_struct = struct AstExprData.ast_struct { type_name = type_name, values = values } }, pos = pos }
    }

    fn new_tuple(elems: Vec 'm (AstExpr 'm), pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_tuple = elems }, pos = pos }
    }

    fn new_type_abs(reg: RegionHandle 'm, param: TypeParam 'm (IrType 'm), body: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_type_abs = struct AstExprData.ast_type_abs {
          param = param,
          body = reg.alloc body
        } },
        pos = pos
      }
    }

    fn new_for(reg: RegionHandle 'm, cond: AstExpr 'm, body: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_for = struct AstExprData.ast_for {
          cond = reg.alloc cond,
          body = reg.alloc body
        } },
        pos = pos
      }
    }

    fn new_for_in(reg: RegionHandle 'm, pat: AstPattern 'm, iter: AstExpr 'm, body: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_for_in = struct AstExprData.ast_for_in {
          pat = pat,
          iter = reg.alloc iter,
          body = reg.alloc body
        } },
        pos = pos
      }
    }

    fn new_fmt(reg: RegionHandle 'm, writer: AstExpr 'm, parts: Vec 'm (AstFmtPart 'm (AstExpr 'm)), pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_fmt = struct AstExprData.ast_fmt {
          writer = reg.alloc writer,
          parts = parts
        } },
        pos = pos
      }
    }

    fn new_for_infinite(reg: RegionHandle 'm, body: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_for = struct AstExprData.ast_for {
          cond = RegionMutPtr.unset ['m, AstExpr 'm] (),
          body = reg.alloc body
        } },
        pos = pos
      }
    }

    fn new_break(pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_break = () }, pos = pos }
    }

    fn new_continue(pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_continue = () }, pos = pos }
    }

    fn new_try(reg: RegionHandle 'm, expr: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr { data = variant { (AstExprData 'm (AstExpr 'm)) ast_try = reg.alloc expr }, pos = pos }
    }

    fn new_region(reg: RegionHandle 'm, name: String 'm, parent: String 'm, body: AstExpr 'm, pos: Pos 'm) -> AstExpr 'm {
      struct AstExpr {
        data = variant { (AstExprData 'm (AstExpr 'm)) ast_region = struct AstExprData.ast_region {
          name = name,
          parent = parent,
          body = reg.alloc body
        } },
        pos = pos
      }
    }

    fn write_bpl ['r: Region](self: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r) -> () {
      match self.data {
        ast_app_term at => {
          let fun_paren = if at.fun.is_set () {
            let f: &AstExpr 'm = at.fun.as_raw ();
            f.data is ast_lambda
          } else { false };
          let arg_paren = if at.arg.is_set () {
            let a: &AstExpr 'm = at.arg.as_raw ();
            a.data is ast_app_term || a.data is ast_lambda
          } else { false };
          if fun_paren { sb.append "("; }
          if at.fun.is_set () { AstExpr.write_bpl ['m, 'r] (at.fun.as_raw (), reg, sb); }
          if fun_paren { sb.append ")"; }
          sb.append " ";
          if arg_paren { sb.append "("; }
          if at.arg.is_set () { AstExpr.write_bpl ['m, 'r] (at.arg.as_raw (), reg, sb); }
          if arg_paren { sb.append ")"; }
        },
        ast_app_type _ => {
          let args = Vec.mk reg;
          let cur = *self;
          for cur.data is ast_app_type at {
            args.push at.arg;
            if at.fun.is_set () {
              cur <- at.fun.get ();
            } else {
              break;
            }
          }
          cur.write_bpl (reg, sb);
          sb.append " [";
          let i = args.size () - 1;
          for i >= 0 {
            if i < args.size () - 1 { sb.append ", "; }
            let a = args.get i;
            a.format (sb, "");
            i <- i - 1;
          }
          sb.append "]";
        },
        ast_assign a => {
          if a.ret.is_set () { AstExpr.write_bpl ['m, 'r] (a.ret.as_raw (), reg, sb); }
          sb.append " <- ";
          if a.arg.is_set () { AstExpr.write_bpl ['m, 'r] (a.arg.as_raw (), reg, sb); }
          ()
        },
        ast_block exprs => {
          sb.append "{\n";
          for e in exprs {
            sb.append "  ";
            e.write_bpl (reg, sb);
            sb.append "\n";
          }
          sb.append "}";
        },
        ast_const lit => {
          lit.format (sb, "");
        },
        ast_injection inj => {
          sb.append "variant{";
          format (sb, "{inj.variant_type} {inj.tag} = ");
          if inj.value.is_set () { AstExpr.write_bpl ['m, 'r] (inj.value.as_raw (), reg, sb); }
          sb.append "}";
        },
        ast_lambda lam => {
          match lam.arg_type {
            some vt => format (sb, "\\({lam.arg_id}: {vt}) -> "),
            none _ => format (sb, "\\({lam.arg_id}) -> ")
          };
          if lam.body.is_set () { AstExpr.write_bpl ['m, 'r] (lam.body.as_raw (), reg, sb); }
          ()
        },
        ast_let lt => {
          sb.append "let ";
          lt.pat.write_bpl sb;
          if lt.var_type is some vt {
            format (sb, ": {vt}");
          }
          sb.append " = ";
          if lt.value.is_set () { AstExpr.write_bpl ['m, 'r] (lt.value.as_raw (), reg, sb); }
          ()
        },
        ast_match m => {
          sb.append "case ";
          if m.expr.is_set () { AstExpr.write_bpl ['m, 'r] (m.expr.as_raw (), reg, sb); }
          sb.append " {";
          let n = m.arms.size ();
          if n == 1 {
            let a = m.arms.get 0;
            sb.append " ";
            if a.tag == "_" {
              sb.append "_ -> ";
            } else {
              sb.append a.tag;
              sb.append " ";
              a.pat.write_bpl sb;
              sb.append " -> ";
            }
            if a.body.is_set () { AstExpr.write_bpl ['m, 'r] (a.body.as_raw (), reg, sb); }
            sb.append " }";
          } else {
            sb.append "\n";
            for a in m.arms {
              sb.append "    ";
              if a.tag == "_" {
                sb.append "_ -> ";
              } else {
                sb.append a.tag;
                sb.append " ";
                a.pat.write_bpl sb;
                sb.append " -> ";
              }
              if a.body.is_set () { AstExpr.write_bpl ['m, 'r] (a.body.as_raw (), reg, sb); }
              sb.append "\n";
            }
            sb.append "}";
          }
        },
        ast_is is_e => {
          sb.append "(";
          if is_e.expr.is_set () { AstExpr.write_bpl ['m, 'r] (is_e.expr.as_raw (), reg, sb); }
          sb.append " is ";
          sb.append is_e.tag;
          sb.append " ";
          is_e.pat.write_bpl sb;
          sb.append ")";
        },
        ast_cond_match arms => {
          sb.append "match {\n";
          for a in arms {
            sb.append "    ";
            if a.cond.is_set () { AstExpr.write_bpl ['m, 'r] (a.cond.as_raw (), reg, sb); }
            sb.append " => ";
            if a.body.is_set () { AstExpr.write_bpl ['m, 'r] (a.body.as_raw (), reg, sb); }
            sb.append "\n";
          }
          sb.append "}";
        },
        ast_projection p => {
          if p.expr.is_set () { AstExpr.write_bpl ['m, 'r] (p.expr.as_raw (), reg, sb); }
          sb.append ".";
          sb.append p.label;
        },
        ast_return r => {
          sb.append "return ";
          if r.is_set () { AstExpr.write_bpl ['m, 'r] (r.as_raw (), reg, sb); }
          ()
        },
        ast_break _ => { sb.append "break"; () },
        ast_continue _ => { sb.append "continue"; () },
        ast_try t => {
          if t.is_set () {
            sb.append "(";
            AstExpr.write_bpl ['m, 'r] (t.as_raw (), reg, sb);
            sb.append ")?";
          }
        },
        ast_struct s => {
          match s.type_name {
            some tn => format (sb, "struct {tn}{{"),
            none _ => { sb.append "struct{"; () }
          };
          let n = s.values.size ();
          for i in Range.mk (0, n) {
            if i > 0 { sb.append ", "; () }
            let lv = s.values.get i;
            sb.append lv.label;
            sb.append " = ";
            if lv.value.is_set () { AstExpr.write_bpl ['m, 'r] (lv.value.as_raw (), reg, sb); }
          }
          sb.append "}";
        },
        ast_tuple elems => {
          sb.append "(";
          let n = elems.size ();
          for i in Range.mk (0, n) {
            if i > 0 { sb.append ", "; () }
            let e: AstExpr 'm = elems.get i;
            e.write_bpl (reg, sb);
          }
          sb.append ")";
        },
        ast_type_abs ta => {
          sb.append "Λ";
          ir_type_param_write ['m, 'r] (sb, &ta.param);
          sb.append ". ";
          if ta.body.is_set () { AstExpr.write_bpl ['m, 'r] (ta.body.as_raw (), reg, sb); }
          ()
        },
        ast_var v => {
          sb.append v;
        },
        ast_for_in f => {
          sb.append "for ";
          f.pat.write_bpl sb;
          sb.append " in ";
          if f.iter.is_set () {
            AstExpr.write_bpl ['m, 'r] (f.iter.as_raw (), reg, sb);
          }
          sb.append " ";
          if f.body.is_set () {
            AstExpr.write_bpl ['m, 'r] (f.body.as_raw (), reg, sb);
          }
          ()
        },
        ast_for f => {
          sb.append "for ";
          if f.cond.is_set () {
            AstExpr.write_bpl ['m, 'r] (f.cond.as_raw (), reg, sb);
            sb.append " ";
          }
          if f.body.is_set () { AstExpr.write_bpl ['m, 'r] (f.body.as_raw (), reg, sb); }
          ()
        },
        ast_region r => {
          sb.append "region ";
          sb.append r.name;
          sb.append " : ";
          sb.append r.parent;
          sb.append " ";
          if r.body.is_set () { AstExpr.write_bpl ['m, 'r] (r.body.as_raw (), reg, sb); }
          ()
        },
        ast_fmt f => {
          sb.append "format (";
          if f.writer.is_set () { AstExpr.write_bpl ['m, 'r] (f.writer.as_raw (), reg, sb); }
          sb.append ", \"";
          for part in f.parts {
            match part {
              fmt_lit s => { sb.append s; () },
              fmt_expr fe => {
                sb.append "{";
                if fe.expr.is_set () { AstExpr.write_bpl ['m, 'r] (fe.expr.as_raw (), reg, sb); }
                if !(fe.spec.empty ()) {
                  sb.append ":";
                  sb.append fe.spec;
                }
                sb.append "}";
              }
            }
          }
          sb.append "\")";
        }
      }
    }
  }

  impl Formatter for (AstExpr 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      region tmp : Global {
        let sb = StringBuilder.mk tmp;
        self.write_bpl (tmp, &sb);
        w.write_str (sb.freeze ());
      }
    }
  }
}
