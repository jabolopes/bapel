implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn find_tag_idx ['m: Region](vt: &IrType 'm, tag_name: &stl::string) -> Optional i64 {
  match vt.data {
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      let found: Optional i64 = Optional::none [i64] ();
      for i < n && !(found.has_value ()) {
        let t: NamedType 'm (IrType 'm) = tags.get i;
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

scope ['m: Region, 'r: Region] {
pub fn solve_term(ctx: &Context 'm 'r, state: &UnificationState 'm, term: &IrTerm 'm) -> IrTerm 'm {
  let new_typ: Optional (IrType 'm) = if term.typ.has_value () {
    let t: IrType 'm = term.typ.get_value ();
    Optional::make_optional [IrType 'm] (state.solve_type (&t))
  } else {
    Optional::none [IrType 'm] ()
  };
  let pos: Pos = term.pos;

  match term.data {
    app_term c => IrTerm::new_app_term (ctx.mod_reg, 
      solve_term (ctx, state, c.fun.as_raw ()),
      solve_term (ctx, state, c.arg.as_raw ()),
      new_typ,
      pos
    ),
    app_type c => IrTerm::new_app_type (ctx.mod_reg, 
      solve_term (ctx, state, c.fun.as_raw ()),
      state.solve_type (&(c.arg)),
      new_typ,
      pos
    ),
    assign c => IrTerm::new_assign (ctx.mod_reg, 
      solve_term (ctx, state, c.arg.as_raw ()),
      solve_term (ctx, state, c.ret.as_raw ()),
      new_typ,
      pos
    ),
    block terms => {
      let nt: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm 'm = terms.get i;
        nt.push_back (solve_term (ctx, state, &t));
        i <- i + 1;
      }
      IrTerm::new_block (nt, new_typ, pos)
    },
    injection c => {
      let svt: IrType 'm = state.solve_type (&(c.variant_type));
      let tidx: Optional i64 = find_tag_idx (&svt, &(c.tag));
      let final_idx: Optional i64 = if tidx.has_value () { tidx } else { c.tag_index };
      IrTerm::new_injection (ctx.mod_reg, 
        svt,
        c.tag,
        solve_term (ctx, state, c.value.as_raw ()),
        final_idx,
        new_typ,
        pos
      )
    },
    lambda c => {
      let new_arg: FunctionArg 'm = struct {
        id = c.arg.id,
        typ = state.solve_type (&(c.arg.typ))
      };
      IrTerm::new_lambda (ctx.mod_reg, new_arg, solve_term (ctx, state, c.body.as_raw ()), new_typ, pos)
    },
    let_t c => {
      let new_vt: Optional (IrType 'm) = if c.var_type.has_value () {
        let vt: IrType 'm = c.var_type.get_value ();
        Optional::make_optional [IrType 'm] (state.solve_type (&vt))
      } else {
        Optional::none [IrType 'm] ()
      };
      IrTerm::new_let (ctx.mod_reg, c.var, new_vt, solve_term (ctx, state, c.value.as_raw ()), new_typ, pos)
    },
    match_t c => {
      let st: IrTerm 'm = solve_term (ctx, state, c.term.as_raw ());
      let obj_type: IrType 'm = if st.typ.has_value () {
        let stt: IrType 'm = st.typ.get_value ();
        let red: IrType 'm = reduce_whnf (ctx, &stt);
        unfold_mu_type (ctx.mod_reg, &red)
      } else {
        IrType::new_unit ()
      };
      let new_arms: stl::vector (MatchArm 'm (IrTerm 'm)) = stl::vector::mk [MatchArm 'm (IrTerm 'm)] ();
      let n: i64 = c.arms.size ();
      let i: i64 = 0;
      for i < n {
        let arm: MatchArm 'm (IrTerm 'm) = c.arms.get i;
        let idx: Optional i64 = find_tag_idx (&obj_type, &(arm.tag));
        let final_idx: Optional i64 = if idx.has_value () { idx } else { arm.index };
        let sb: IrTerm 'm = solve_term (ctx, state, arm.body.as_raw ());
        new_arms.push_back (struct {
          tag = arm.tag,
          arg = arm.arg,
          body = ctx.mod_reg.alloc sb,
          index = final_idx
        });
        i <- i + 1;
      }
      IrTerm::new_match (ctx.mod_reg, st, new_arms, new_typ, pos)
    },
    projection c => {
      let st: IrTerm 'm = solve_term (ctx, state, c.term.as_raw ());
      let rtype: Optional (IrType 'm) = if st.typ.has_value () {
        let stt: IrType 'm = st.typ.get_value ();
        let red: IrType 'm = reduce_whnf (ctx, &stt);
        Optional::make_optional [IrType 'm] (unfold_mu_type (ctx.mod_reg, &red))
      } else {
        c.reduced_type
      };
      IrTerm::new_projection (ctx.mod_reg, st, c.label, rtype, new_typ, pos)
    },
    return_t expr => IrTerm::new_return (ctx.mod_reg, solve_term (ctx, state, expr.as_raw ()), new_typ, pos),
    try_t expr => IrTerm::new_try (ctx.mod_reg, solve_term (ctx, state, expr.as_raw ()), new_typ, pos),
    loop_t body => IrTerm::new_loop (ctx.mod_reg, solve_term (ctx, state, body.as_raw ()), new_typ, pos),
    region_t r => IrTerm::new_region (ctx.mod_reg, r.name, r.parent, solve_term (ctx, state, r.body.as_raw ()), new_typ, pos),
    break_t _ => IrTerm::new_break (new_typ, pos),
    continue_t _ => IrTerm::new_continue (new_typ, pos),
    struct_t values => {
      let nvals: stl::vector (LabelValue 'm (IrTerm 'm)) = stl::vector::mk [LabelValue 'm (IrTerm 'm)] ();
      let n: i64 = values.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue 'm (IrTerm 'm) = values.get i;
        let sv: IrTerm 'm = solve_term (ctx, state, lv.value.as_raw ());
        nvals.push_back (struct { label = lv.label, value = ctx.mod_reg.alloc sv });
        i <- i + 1;
      }
      IrTerm::new_struct (nvals, new_typ, pos)
    },
    tuple_t elems => {
      let ne: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm 'm = elems.get i;
        ne.push_back (solve_term (ctx, state, &e));
        i <- i + 1;
      }
      let res: IrTerm 'm = IrTerm::new_tuple ne;
      res.typ <- new_typ;
      res.pos <- pos;
      res
    },
    type_abs c => IrTerm::new_type_abs (ctx.mod_reg, c.param, solve_term (ctx, state, c.body.as_raw ()), new_typ, pos),
    _ => {
      let out: IrTerm 'm = *term;
      out.typ <- new_typ;
      out
    }
  }
}
}
