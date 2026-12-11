implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


fn find_tag_idx ['m: Region](vt: &IrType 'm, tag_name: &String 'm) -> Optional i64 {
  match vt.data {
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      let found: Optional i64 = Optional::none [i64] ();
      for i < n && !(found.has_value ()) {
        let t: NamedType 'm (IrType 'm) = tags.get i;
        if t.id.view () == tag_name.view () {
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
      let nt: Vec 'm (IrTerm 'm) = Vec::mk ['m, IrTerm 'm] ctx.mod_reg;
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm 'm = terms.get i;
        nt.push (solve_term (ctx, state, &t));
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
      let new_arms: Vec 'm (MatchArm 'm (IrTerm 'm)) = Vec::mk ['m, MatchArm 'm (IrTerm 'm)] ctx.mod_reg;
      let n: i64 = c.arms.size ();
      let i: i64 = 0;
      for i < n {
        let arm: MatchArm 'm (IrTerm 'm) = c.arms.get i;
        let idx: Optional i64 = find_tag_idx (&obj_type, &(arm.tag));
        let final_idx: Optional i64 = if idx.has_value () { idx } else { arm.index };
        let sb: IrTerm 'm = solve_term (ctx, state, arm.body.as_raw ());
        new_arms.push (struct {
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
      let nvals: Vec 'm (LabelValue 'm (IrTerm 'm)) = Vec::mk ['m, LabelValue 'm (IrTerm 'm)] ctx.mod_reg;
      let n: i64 = values.size ();
      let i: i64 = 0;
      for i < n {
        let lv: LabelValue 'm (IrTerm 'm) = values.get i;
        let sv: IrTerm 'm = solve_term (ctx, state, lv.value.as_raw ());
        nvals.push (struct { label = lv.label, value = ctx.mod_reg.alloc sv });
        i <- i + 1;
      }
      IrTerm::new_struct (nvals, new_typ, pos)
    },
    tuple_t elems => {
      let ne: Vec 'm (IrTerm 'm) = Vec::mk ['m, IrTerm 'm] ctx.mod_reg;
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrTerm 'm = elems.get i;
        ne.push (solve_term (ctx, state, &e));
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

pub fn type_has_evar ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    exist_var_t _ => true,
    app_t a => type_has_evar ['m] (a.fun.as_raw ()) || type_has_evar ['m] (a.arg.as_raw ()),
    array_t arr => type_has_evar ['m] (arr.elem.as_raw ()),
    fun_t f => type_has_evar ['m] (f.arg.as_raw ()) || type_has_evar ['m] (f.ret.as_raw ()),
    forall_t fa => type_has_evar ['m] (fa.body.as_raw ()),
    lambda_t l => type_has_evar ['m] (l.body.as_raw ()),
    mu_t m => type_has_evar ['m] (m.body.as_raw ()),
    struct_t fields => {
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        if type_has_evar ['m] (f.typ.as_raw ()) { return true; }
        i <- i + 1;
      }
      false
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        if type_has_evar ['m] (&e) { return true; }
        i <- i + 1;
      }
      false
    },
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        if type_has_evar ['m] (tag.typ.as_raw ()) { return true; }
        i <- i + 1;
      }
      false
    },
    _ => false
  }
}

pub fn find_unsolved_let_evar ['m: Region](term: &IrTerm 'm) -> Optional (String 'm) {
  let none_s: Optional (String 'm) = Optional::none [String 'm] ();
  match term.data {
    let_t c => {
      if c.var_type.has_value () {
        let vt: IrType 'm = c.var_type.get_value ();
        if type_has_evar ['m] (&vt) {
          return Optional::make_optional [String 'm] c.var;
        }
      }
      find_unsolved_let_evar ['m] (c.value.as_raw ())
    },
    block terms => {
      let n: i64 = terms.size ();
      let i: i64 = 0;
      for i < n {
        let t: IrTerm 'm = terms.get i;
        let r: Optional (String 'm) = find_unsolved_let_evar ['m] (&t);
        if r.has_value () { return r; }
        i <- i + 1;
      }
      none_s
    },
    app_term c => {
      let r1: Optional (String 'm) = find_unsolved_let_evar ['m] (c.fun.as_raw ());
      if r1.has_value () { return r1; }
      find_unsolved_let_evar ['m] (c.arg.as_raw ())
    },
    app_type c => find_unsolved_let_evar ['m] (c.fun.as_raw ()),
    assign c => {
      let r1: Optional (String 'm) = find_unsolved_let_evar ['m] (c.arg.as_raw ());
      if r1.has_value () { return r1; }
      find_unsolved_let_evar ['m] (c.ret.as_raw ())
    },
    lambda c => find_unsolved_let_evar ['m] (c.body.as_raw ()),
    loop_t b => find_unsolved_let_evar ['m] (b.as_raw ()),
    region_t r => find_unsolved_let_evar ['m] (r.body.as_raw ()),
    return_t e => find_unsolved_let_evar ['m] (e.as_raw ()),
    match_t c => {
      let r1: Optional (String 'm) = find_unsolved_let_evar ['m] (c.term.as_raw ());
      if r1.has_value () { return r1; }
      let n: i64 = c.arms.size ();
      let i: i64 = 0;
      for i < n {
        let arm: MatchArm 'm (IrTerm 'm) = c.arms.get i;
        let r2: Optional (String 'm) = find_unsolved_let_evar ['m] (arm.body.as_raw ());
        if r2.has_value () { return r2; }
        i <- i + 1;
      }
      none_s
    },
    _ => none_s
  }
}
