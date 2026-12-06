implements bapel.compiler.ts

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

fn find_tag_idx(vt: &IrType, tag_name: &String) -> Optional i64 {
  match (*vt).data {
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      let found: Optional i64 = Optional::none [i64] ();
      for i < n && !(found.has_value ()) {
        let t: NamedType IrType = tags.get i;
        if t.id == *tag_name {
          found <- Optional::make_optional [i64] i;
        }
        i <- i + 1;
      }
      found
    },
    _ => Optional::none [i64] ()
  }
}

pub fn solve_term(ctx: &Context, state: &UnificationState, term: &IrTerm) -> IrTerm {
  let new_typ: Optional IrType = if (*term).typ.has_value () {
    let t: IrType = (*term).typ.get_value ();
    Optional::make_optional [IrType] (state.solve_type (&t))
  } else {
    Optional::none [IrType] ()
  };
  let pos: Pos = (*term).pos;

  match (*term).data {
    app_term c => IrTerm::new_app_term (
      solve_term (ctx, state, c.fun.get ()),
      solve_term (ctx, state, c.arg.get ()),
      new_typ,
      pos
    ),
    app_type c => IrTerm::new_app_type (
      solve_term (ctx, state, c.fun.get ()),
      state.solve_type (&(c.arg)),
      new_typ,
      pos
    ),
    assign c => IrTerm::new_assign (
      solve_term (ctx, state, c.arg.get ()),
      solve_term (ctx, state, c.ret.get ()),
      new_typ,
      pos
    ),
    block terms => {
      let nt: Vector IrTerm = Vector::mk [IrTerm] ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm = terms.get i;
        nt.push_back (solve_term (ctx, state, &t));
        i <- i + 1;
      }
      IrTerm::new_block (nt, new_typ, pos)
    },
    injection c => {
      let svt: IrType = state.solve_type (&(c.variant_type));
      let tidx: Optional i64 = find_tag_idx (&svt, &(c.tag));
      let final_idx: Optional i64 = if tidx.has_value () { tidx } else { c.tag_index };
      IrTerm::new_injection (
        svt,
        c.tag,
        solve_term (ctx, state, c.value.get ()),
        final_idx,
        new_typ,
        pos
      )
    },
    lambda c => {
      let new_arg: FunctionArg = struct {
        id = c.arg.id,
        typ = state.solve_type (&(c.arg.typ))
      };
      IrTerm::new_lambda (new_arg, solve_term (ctx, state, c.body.get ()), new_typ, pos)
    },
    let_t c => {
      let new_vt: Optional IrType = if c.var_type.has_value () {
        let vt: IrType = c.var_type.get_value ();
        Optional::make_optional [IrType] (state.solve_type (&vt))
      } else {
        Optional::none [IrType] ()
      };
      IrTerm::new_let (c.var, new_vt, solve_term (ctx, state, c.value.get ()), new_typ, pos)
    },
    match_t c => {
      let st: IrTerm = solve_term (ctx, state, c.term.get ());
      let obj_type: IrType = if st.typ.has_value () {
        let stt: IrType = st.typ.get_value ();
        let red: IrType = reduce_whnf (ctx, &stt);
        unfold_mu_type (&red)
      } else {
        IrType::new_tuple (Vector::mk [IrType] ())
      };
      let new_arms: Vector (MatchArm IrTerm) = Vector::mk [MatchArm IrTerm] ();
      let n: i64 = c.arms.size ();
      let i: i64 = 0;
      for i < n {
        let arm: MatchArm IrTerm = c.arms.get i;
        let idx: Optional i64 = find_tag_idx (&obj_type, &(arm.tag));
        let final_idx: Optional i64 = if idx.has_value () { idx } else { arm.index };
        let sb: IrTerm = solve_term (ctx, state, arm.body.get ());
        new_arms.push_back (struct {
          tag = arm.tag,
          arg = arm.arg,
          body = SharedPtr::make_shared [IrTerm] sb,
          index = final_idx
        });
        i <- i + 1;
      }
      IrTerm::new_match (st, new_arms, new_typ, pos)
    },
    projection c => {
      let st: IrTerm = solve_term (ctx, state, c.term.get ());
      let rtype: Optional IrType = if st.typ.has_value () {
        let stt: IrType = st.typ.get_value ();
        let red: IrType = reduce_whnf (ctx, &stt);
        Optional::make_optional [IrType] (unfold_mu_type (&red))
      } else {
        c.reduced_type
      };
      IrTerm::new_projection (st, c.label, rtype, new_typ, pos)
    },
    return_t expr => IrTerm::new_return (solve_term (ctx, state, expr.get ()), new_typ, pos),
    try_t expr => IrTerm::new_try (solve_term (ctx, state, expr.get ()), new_typ, pos),
    for_t f => IrTerm::new_for (
      solve_term (ctx, state, f.cond.get ()),
      solve_term (ctx, state, f.body.get ()),
      new_typ,
      pos
    ),
    break_t _ => IrTerm::new_break (new_typ, pos),
    continue_t _ => IrTerm::new_continue (new_typ, pos),
    set_t c => {
      let st: IrTerm = solve_term (ctx, state, c.term.get ());
      let rtype: Optional IrType = if st.typ.has_value () {
        let stt: IrType = st.typ.get_value ();
        let red: IrType = reduce_whnf (ctx, &stt);
        Optional::make_optional [IrType] (unfold_mu_type (&red))
      } else {
        c.reduced_type
      };
      let nvals: Vector (LabelValue IrTerm) = Vector::mk [LabelValue IrTerm] ();
      let n: i64 = c.values.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue IrTerm = c.values.get i;
        let sv: IrTerm = solve_term (ctx, state, lv.value.get ());
        nvals.push_back (struct { label = lv.label, value = SharedPtr::make_shared [IrTerm] sv });
        i <- i + 1;
      }
      IrTerm::new_set (st, nvals, rtype, new_typ, pos)
    },
    struct_t values => {
      let nvals: Vector (LabelValue IrTerm) = Vector::mk [LabelValue IrTerm] ();
      let n: i64 = values.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue IrTerm = values.get i;
        let sv: IrTerm = solve_term (ctx, state, lv.value.get ());
        nvals.push_back (struct { label = lv.label, value = SharedPtr::make_shared [IrTerm] sv });
        i <- i + 1;
      }
      IrTerm::new_struct (nvals, new_typ, pos)
    },
    tuple_t elems => {
      let ne: Vector IrTerm = Vector::mk [IrTerm] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm = elems.get i;
        ne.push_back (solve_term (ctx, state, &e));
        i <- i + 1;
      }
      let res: IrTerm = IrTerm::new_tuple ne;
      set res { typ = new_typ, pos = pos }
    },
    type_abs c => IrTerm::new_type_abs (c.param, solve_term (ctx, state, c.body.get ()), new_typ, pos),
    _ => set (*term) { typ = new_typ }
  }
}
