implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


scope ['m: Region](mod_reg: RegionHandle 'm) {
fn is_if_app_term(term: &IrTerm 'm) -> bool {
  match term.data {
    app_term _ => {
      let app_res: (IrTerm 'm, stl::vector (IrType 'm), IrTerm 'm) = term.app_args ();
      let id: IrTerm 'm = app_res.0;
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

fn hoist_expr_ptr(p: &'m.MutPtr (IrTerm 'm),
  stmts: &stl::vector (IrTerm 'm),
  counter: &i64
) -> 'm.MutPtr (IrTerm 'm) {
  if !(p.is_set ()) {
    *p
  } else {
    mod_reg.alloc (hoist_expr (mod_reg, p.as_raw (), stmts, counter))
  }
}

fn hoist_stmt_ptr(p: &'m.MutPtr (IrTerm 'm),
  counter: &i64
) -> 'm.MutPtr (IrTerm 'm) {
  if !(p.is_set ()) {
    *p
  } else {
    mod_reg.alloc (hoist_stmt (mod_reg, p.as_raw (), counter))
  }
}

fn hoist_expr(term: &IrTerm 'm,
  stmts: &stl::vector (IrTerm 'm),
  counter: &i64
) -> IrTerm 'm {
  if is_cpp_statement term {
    let stmt_t: IrTerm 'm = hoist_stmt (mod_reg, term, counter);
    let idx: i64 = *counter;
    Ptr::set (counter, idx + 1);
    let name: stl::string = stl::string::from_view "__hoist_";
    let idx_s: stl::string = i64_to_string idx;
    name.append (idx_s.view ());
    let let_term: IrTerm 'm = IrTerm::new_let (mod_reg, 
      name,
      term.typ,
      stmt_t,
      Optional::none [IrType 'm] (),
      term.pos
    );
    stmts.push_back let_term;
    return IrTerm::mk (
      variant { (IrTermData 'm (IrTerm 'm)) var_t = name },
      term.typ,
      term.pos
    )
  }

  match term.data {
    app_term at => {
      let f: IrTerm 'm = if !(at.fun.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, at.fun.as_raw (), stmts, counter) };
      let a: IrTerm 'm = if !(at.arg.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, at.arg.as_raw (), stmts, counter) };
      IrTerm::new_app_term (mod_reg, f, a, term.typ, term.pos)
    },
    app_type at => {
      let f: IrTerm 'm = if !(at.fun.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, at.fun.as_raw (), stmts, counter) };
      IrTerm::new_app_type (mod_reg, f, at.arg, term.typ, term.pos)
    },
    assign a => {
      let arg_t: IrTerm 'm = if !(a.arg.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, a.arg.as_raw (), stmts, counter) };
      let ret_t: IrTerm 'm = if !(a.ret.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, a.ret.as_raw (), stmts, counter) };
      IrTerm::new_assign (mod_reg, arg_t, ret_t, term.typ, term.pos)
    },
    injection inj => {
      let v: IrTerm 'm = if !(inj.value.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, inj.value.as_raw (), stmts, counter) };
      IrTerm::new_injection (mod_reg, inj.variant_type, inj.tag, v, inj.tag_index, term.typ, term.pos)
    },
    lambda l => {
      let b: IrTerm 'm = if !(l.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (mod_reg, l.body.as_raw (), counter) };
      IrTerm::new_lambda (mod_reg, l.arg, b, term.typ, term.pos)
    },
    type_abs ta => {
      let b: IrTerm 'm = if !(ta.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (mod_reg, ta.body.as_raw (), counter) };
      IrTerm::new_type_abs (mod_reg, ta.param, b, term.typ, term.pos)
    },
    projection p => {
      let t: IrTerm 'm = if !(p.term.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, p.term.as_raw (), stmts, counter) };
      IrTerm::new_projection (mod_reg, t, p.label, p.reduced_type, term.typ, term.pos)
    },
    return_t r => {
      let e: IrTerm 'm = if !(r.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, r.as_raw (), stmts, counter) };
      IrTerm::new_return (mod_reg, e, term.typ, term.pos)
    },
    struct_t vals => {
      let new_vals: stl::vector (LabelValue 'm (IrTerm 'm)) = stl::vector::mk [LabelValue 'm (IrTerm 'm)] ();
      let n: i64 = vals.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue 'm (IrTerm 'm) = vals.get i;
        new_vals.push_back (struct {
          label = lv.label,
          value = hoist_expr_ptr (mod_reg, &lv.value, stmts, counter)
        });
        i <- i + 1;
      }
      IrTerm::new_struct (new_vals, term.typ, term.pos)
    },
    tuple_t elems => {
      let out: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm 'm = elems.get i;
        out.push_back (hoist_expr (mod_reg, &e, stmts, counter));
        i <- i + 1;
      }
      IrTerm::mk (variant { (IrTermData 'm (IrTerm 'm)) tuple_t = out }, term.typ, term.pos)
    },
    _ => *term
  }
}

fn hoist_if_stmt(
  term: &IrTerm 'm,
  stmts: &stl::vector (IrTerm 'm),
  counter: &i64
) -> IrTerm 'm {
  match term.data {
    app_term at => {
      let arg_t: IrTerm 'm = *(at.arg.as_raw ());
      match arg_t.data {
        tuple_t elems => {
          let n: i64 = elems.size ();
          if n >= 2 {
            let new_elems: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
            let cond: IrTerm 'm = elems.get 0;
            new_elems.push_back (hoist_expr (mod_reg, &cond, stmts, counter));
            let i: i64 = 1;
            for i < n {
              let br: IrTerm 'm = elems.get i;
              new_elems.push_back (hoist_stmt (mod_reg, &br, counter));
              i <- i + 1;
            }
            let new_arg: IrTerm 'm = IrTerm::mk (
              variant { (IrTermData 'm (IrTerm 'm)) tuple_t = new_elems },
              arg_t.typ,
              arg_t.pos
            );
            return IrTerm::new_app_term (mod_reg, *(at.fun.as_raw ()), new_arg, term.typ, term.pos)
          }
          *term
        },
        _ => *term
      }
    },
    _ => *term
  }
}

fn hoist_stmt(term: &IrTerm 'm, counter: &i64) -> IrTerm 'm {
  match term.data {
    block terms => {
      let new_terms: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm 'm = terms.get i;
        let stmts: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
        let rewritten: IrTerm 'm = match e.data {
          let_t lt => {
            let new_val: IrTerm 'm = if !(lt.value.is_set ()) {
              IrTerm::new_unit ()
            } else if is_cpp_statement ['m] (lt.value.as_raw ()) {
              hoist_stmt (mod_reg, lt.value.as_raw (), counter)
            } else {
              hoist_expr (mod_reg, lt.value.as_raw (), &stmts, counter)
            };
            IrTerm::new_let (mod_reg, lt.var, lt.var_type, new_val, e.typ, e.pos)
          },
          assign a => {
            let arg_t: IrTerm 'm = if !(a.arg.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, a.arg.as_raw (), &stmts, counter) };
            let ret_t: IrTerm 'm = if !(a.ret.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, a.ret.as_raw (), &stmts, counter) };
            IrTerm::new_assign (mod_reg, arg_t, ret_t, e.typ, e.pos)
          },
          _ => if is_if_app_term (mod_reg, &e) {
            hoist_if_stmt (mod_reg, &e, &stmts, counter)
          } else if is_cpp_statement (&e) {
            hoist_stmt (mod_reg, &e, counter)
          } else {
            hoist_expr (mod_reg, &e, &stmts, counter)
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
      let stmts: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let new_scrut: IrTerm 'm = if !(m.term.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, m.term.as_raw (), &stmts, counter) };
      let new_arms: stl::vector (MatchArm 'm (IrTerm 'm)) = stl::vector::mk [MatchArm 'm (IrTerm 'm)] ();
      let n: i64 = m.arms.size ();
      let i: i64 = 0;
      for i < n {
        let arm: MatchArm 'm (IrTerm 'm) = m.arms.get i;
        new_arms.push_back (struct {
          tag = arm.tag,
          arg = arm.arg,
          body = hoist_stmt_ptr (mod_reg, &arm.body, counter),
          index = arm.index
        });
        i <- i + 1;
      }
      let new_m: IrTerm 'm = IrTerm::new_match (mod_reg, new_scrut, new_arms, term.typ, term.pos);
      if stmts.size () == 0 {
        new_m
      } else {
        stmts.push_back new_m;
        IrTerm::new_block (stmts, term.typ, term.pos)
      }
    },
    loop_t body => {
      let b: IrTerm 'm = if !(body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (mod_reg, body.as_raw (), counter) };
      IrTerm::new_loop (mod_reg, b, term.typ, term.pos)
    },
    region_t r => {
      let b: IrTerm 'm = if !(r.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (mod_reg, r.body.as_raw (), counter) };
      IrTerm::new_region (mod_reg, r.name, r.parent, b, term.typ, term.pos)
    },
    lambda l => {
      let b: IrTerm 'm = if !(l.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (mod_reg, l.body.as_raw (), counter) };
      IrTerm::new_lambda (mod_reg, l.arg, b, term.typ, term.pos)
    },
    type_abs ta => {
      let b: IrTerm 'm = if !(ta.body.is_set ()) { IrTerm::new_unit () } else { hoist_stmt (mod_reg, ta.body.as_raw (), counter) };
      IrTerm::new_type_abs (mod_reg, ta.param, b, term.typ, term.pos)
    },
    return_t r => {
      let stmts: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let e: IrTerm 'm = if !(r.is_set ()) { IrTerm::new_unit () } else { hoist_expr (mod_reg, r.as_raw (), &stmts, counter) };
      let new_r: IrTerm 'm = IrTerm::new_return (mod_reg, e, term.typ, term.pos);
      if stmts.size () == 0 {
        new_r
      } else {
        stmts.push_back new_r;
        IrTerm::new_block (stmts, term.typ, term.pos)
      }
    },
    let_t lt => {
      let stmts: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let new_val: IrTerm 'm = if !(lt.value.is_set ()) {
        IrTerm::new_unit ()
      } else if is_cpp_statement ['m] (lt.value.as_raw ()) {
        hoist_stmt (mod_reg, lt.value.as_raw (), counter)
      } else {
        hoist_expr (mod_reg, lt.value.as_raw (), &stmts, counter)
      };
      let new_l: IrTerm 'm = IrTerm::new_let (mod_reg, lt.var, lt.var_type, new_val, term.typ, term.pos);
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
      let stmts: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let rewritten: IrTerm 'm = if is_if_app_term (mod_reg, term) {
        hoist_if_stmt (mod_reg, term, &stmts, counter)
      } else if is_cpp_statement term {
        *term
      } else {
        hoist_expr (mod_reg, term, &stmts, counter)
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

pub fn hoist_function_body(body: &IrTerm 'm) -> IrTerm 'm {
  let counter: i64 = 0;
  hoist_stmt (mod_reg, body, &counter)
}
}
