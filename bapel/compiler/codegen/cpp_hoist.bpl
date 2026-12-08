implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

fn is_if_app_term(term: &IrTerm) -> bool {
  match term.data {
    app_term _ => {
      let app_res: (IrTerm, Vector IrType, IrTerm) = term.app_args ();
      let id: IrTerm = app_res.0;
      match id.data {
        var_t vname => {
          let vv: StringView = vname.view ();
          vv == "ifthen" || vv == "ifelse"
        },
        _ => false
      }
    },
    _ => false
  }
}

fn hoist_expr_ptr(
  p: &GlobalMutPtr IrTerm,
  stmts: &Vector IrTerm,
  counter: &i64
) -> GlobalMutPtr IrTerm {
  if !(p.is_set ()) {
    *p
  } else {
    Global::alloc [IrTerm] (hoist_expr (p.as_raw (), stmts, counter))
  }
}

fn hoist_stmt_ptr(
  p: &GlobalMutPtr IrTerm,
  counter: &i64
) -> GlobalMutPtr IrTerm {
  if !(p.is_set ()) {
    *p
  } else {
    Global::alloc [IrTerm] (hoist_stmt (p.as_raw (), counter))
  }
}

fn hoist_expr(
  term: &IrTerm,
  stmts: &Vector IrTerm,
  counter: &i64
) -> IrTerm {
  if is_cpp_statement term {
    let stmt_t: IrTerm = hoist_stmt (term, counter);
    let idx: i64 = *counter;
    Ptr::set (counter, idx + 1);
    let name: String = String::from_view "__hoist_";
    let idx_s: String = i64_to_string idx;
    name.append (idx_s.view ());
    let let_term: IrTerm = IrTerm::new_let (
      name,
      term.typ,
      stmt_t,
      Optional::none [IrType] (),
      term.pos
    );
    stmts.push_back let_term;
    return IrTerm::mk (
      variant { (IrTermData IrTerm) var_t = name },
      term.typ,
      term.pos
    )
  }

  match term.data {
    app_term at => {
      let f: IrTerm = if !(at.fun.is_set ()) { IrTerm::new_unit () } else { hoist_expr (at.fun.as_raw (), stmts, counter) };
      let a: IrTerm = if !(at.arg.is_set ()) { IrTerm::new_unit () } else { hoist_expr (at.arg.as_raw (), stmts, counter) };
      IrTerm::new_app_term (f, a, term.typ, term.pos)
    },
    app_type at => {
      let f: IrTerm = if !(at.fun.is_set ()) { IrTerm::new_unit () } else { hoist_expr (at.fun.as_raw (), stmts, counter) };
      IrTerm::new_app_type (f, at.arg, term.typ, term.pos)
    },
    assign a => {
      let arg_t: IrTerm = if !(a.arg.is_set ()) { IrTerm::new_unit () } else { hoist_expr (a.arg.as_raw (), stmts, counter) };
      let ret_t: IrTerm = if !(a.ret.is_set ()) { IrTerm::new_unit () } else { hoist_expr (a.ret.as_raw (), stmts, counter) };
      IrTerm::new_assign (arg_t, ret_t, term.typ, term.pos)
    },
    injection inj => {
      let v: IrTerm = if !(inj.value.is_set ()) { IrTerm::new_unit () } else { hoist_expr (inj.value.as_raw (), stmts, counter) };
      IrTerm::new_injection (inj.variant_type, inj.tag, v, inj.tag_index, term.typ, term.pos)
    },
    lambda l => {
      let b: IrTerm = if !(l.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (l.body.as_raw (), counter) };
      IrTerm::new_lambda (l.arg, b, term.typ, term.pos)
    },
    type_abs ta => {
      let b: IrTerm = if !(ta.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (ta.body.as_raw (), counter) };
      IrTerm::new_type_abs (ta.param, b, term.typ, term.pos)
    },
    projection p => {
      let t: IrTerm = if !(p.term.is_set ()) { IrTerm::new_unit () } else { hoist_expr (p.term.as_raw (), stmts, counter) };
      IrTerm::new_projection (t, p.label, p.reduced_type, term.typ, term.pos)
    },
    return_t r => {
      let e: IrTerm = if !(r.is_set ()) { IrTerm::new_unit () } else { hoist_expr (r.as_raw (), stmts, counter) };
      IrTerm::new_return (e, term.typ, term.pos)
    },
    struct_t vals => {
      let new_vals: Vector (LabelValue IrTerm) = Vector::mk [LabelValue IrTerm] ();
      let n: i64 = vals.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue IrTerm = vals.get i;
        new_vals.push_back (struct {
          label = lv.label,
          value = hoist_expr_ptr (&lv.value, stmts, counter)
        });
        i <- i + 1;
      }
      IrTerm::new_struct (new_vals, term.typ, term.pos)
    },
    tuple_t elems => {
      let out: Vector IrTerm = Vector::mk [IrTerm] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm = elems.get i;
        out.push_back (hoist_expr (&e, stmts, counter));
        i <- i + 1;
      }
      IrTerm::mk (variant { (IrTermData IrTerm) tuple_t = out }, term.typ, term.pos)
    },
    _ => *term
  }
}

fn hoist_if_stmt(
  term: &IrTerm,
  stmts: &Vector IrTerm,
  counter: &i64
) -> IrTerm {
  match term.data {
    app_term at => {
      let arg_t: IrTerm = *(at.arg.as_raw ());
      match arg_t.data {
        tuple_t elems => {
          let n: i64 = elems.size ();
          if n >= 2 {
            let new_elems: Vector IrTerm = Vector::mk [IrTerm] ();
            let cond: IrTerm = elems.get 0;
            new_elems.push_back (hoist_expr (&cond, stmts, counter));
            let i: i64 = 1;
            for i < n {
              let br: IrTerm = elems.get i;
              new_elems.push_back (hoist_stmt (&br, counter));
              i <- i + 1;
            }
            let new_arg: IrTerm = IrTerm::mk (
              variant { (IrTermData IrTerm) tuple_t = new_elems },
              arg_t.typ,
              arg_t.pos
            );
            return IrTerm::new_app_term (*(at.fun.as_raw ()), new_arg, term.typ, term.pos)
          }
          *term
        },
        _ => *term
      }
    },
    _ => *term
  }
}

fn hoist_stmt(term: &IrTerm, counter: &i64) -> IrTerm {
  match term.data {
    block terms => {
      let new_terms: Vector IrTerm = Vector::mk [IrTerm] ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm = terms.get i;
        let stmts: Vector IrTerm = Vector::mk [IrTerm] ();
        let rewritten: IrTerm = match e.data {
          let_t lt => {
            let new_val: IrTerm = if !(lt.value.is_set ()) {
              IrTerm::new_unit ()
            } else if is_cpp_statement (lt.value.as_raw ()) {
              hoist_stmt (lt.value.as_raw (), counter)
            } else {
              hoist_expr (lt.value.as_raw (), &stmts, counter)
            };
            IrTerm::new_let (lt.var, lt.var_type, new_val, e.typ, e.pos)
          },
          assign a => {
            let arg_t: IrTerm = if !(a.arg.is_set ()) { IrTerm::new_unit () } else { hoist_expr (a.arg.as_raw (), &stmts, counter) };
            let ret_t: IrTerm = if !(a.ret.is_set ()) { IrTerm::new_unit () } else { hoist_expr (a.ret.as_raw (), &stmts, counter) };
            IrTerm::new_assign (arg_t, ret_t, e.typ, e.pos)
          },
          _ => if is_if_app_term (&e) {
            hoist_if_stmt (&e, &stmts, counter)
          } else if is_cpp_statement (&e) {
            hoist_stmt (&e, counter)
          } else {
            hoist_expr (&e, &stmts, counter)
          }
        };
        let pn: i64 = stmts.size ();
        let pi: i64 = 0;
        for pi < pn {
          new_terms.push_back (stmts.get pi);
          pi <- pi + 1;
        }
        new_terms.push_back rewritten;
        i <- i + 1;
      }
      IrTerm::new_block (new_terms, term.typ, term.pos)
    },
    match_t m => {
      let stmts: Vector IrTerm = Vector::mk [IrTerm] ();
      let new_scrut: IrTerm = if !(m.term.is_set ()) { IrTerm::new_unit () } else { hoist_expr (m.term.as_raw (), &stmts, counter) };
      let new_arms: Vector (MatchArm IrTerm) = Vector::mk [MatchArm IrTerm] ();
      let n: i64 = m.arms.size ();
      let i: i64 = 0;
      for i < n {
        let arm: MatchArm IrTerm = m.arms.get i;
        new_arms.push_back (struct {
          tag = arm.tag,
          arg = arm.arg,
          body = hoist_stmt_ptr (&arm.body, counter),
          index = arm.index
        });
        i <- i + 1;
      }
      let new_m: IrTerm = IrTerm::new_match (new_scrut, new_arms, term.typ, term.pos);
      if stmts.size () == 0 {
        new_m
      } else {
        stmts.push_back new_m;
        IrTerm::new_block (stmts, term.typ, term.pos)
      }
    },
    loop_t body => {
      let b: IrTerm = if !(body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (body.as_raw (), counter) };
      IrTerm::new_loop (b, term.typ, term.pos)
    },
    region_t r => {
      let b: IrTerm = if !(r.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (r.body.as_raw (), counter) };
      IrTerm::new_region (r.name, r.parent, b, term.typ, term.pos)
    },
    lambda l => {
      let b: IrTerm = if !(l.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (l.body.as_raw (), counter) };
      IrTerm::new_lambda (l.arg, b, term.typ, term.pos)
    },
    type_abs ta => {
      let b: IrTerm = if !(ta.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (ta.body.as_raw (), counter) };
      IrTerm::new_type_abs (ta.param, b, term.typ, term.pos)
    },
    return_t r => {
      let stmts: Vector IrTerm = Vector::mk [IrTerm] ();
      let e: IrTerm = if !(r.is_set ()) { IrTerm::new_unit () } else { hoist_expr (r.as_raw (), &stmts, counter) };
      let new_r: IrTerm = IrTerm::new_return (e, term.typ, term.pos);
      if stmts.size () == 0 {
        new_r
      } else {
        stmts.push_back new_r;
        IrTerm::new_block (stmts, term.typ, term.pos)
      }
    },
    let_t lt => {
      let stmts: Vector IrTerm = Vector::mk [IrTerm] ();
      let new_val: IrTerm = if !(lt.value.is_set ()) {
        IrTerm::new_unit ()
      } else if is_cpp_statement (lt.value.as_raw ()) {
        hoist_stmt (lt.value.as_raw (), counter)
      } else {
        hoist_expr (lt.value.as_raw (), &stmts, counter)
      };
      let new_l: IrTerm = IrTerm::new_let (lt.var, lt.var_type, new_val, term.typ, term.pos);
      if stmts.size () == 0 {
        new_l
      } else {
        stmts.push_back new_l;
        IrTerm::new_block (stmts, term.typ, term.pos)
      }
    },
    break_t _ => *term,
    continue_t _ => *term,
    _ => {
      let stmts: Vector IrTerm = Vector::mk [IrTerm] ();
      let rewritten: IrTerm = if is_if_app_term term {
        hoist_if_stmt (term, &stmts, counter)
      } else if is_cpp_statement term {
        *term
      } else {
        hoist_expr (term, &stmts, counter)
      };
      if stmts.size () == 0 {
        rewritten
      } else {
        stmts.push_back rewritten;
        IrTerm::new_block (stmts, term.typ, term.pos)
      }
    }
  }
}

pub fn hoist_function_body(body: &IrTerm) -> IrTerm {
  let counter: i64 = 0;
  hoist_stmt (body, &counter)
}
