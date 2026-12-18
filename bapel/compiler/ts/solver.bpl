implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}


scope ['m: Region, 'r: Region] {
pub fn solve_term(ctx: &Context 'm 'r, state: &UnificationState 'm, term: &IrTerm 'm) -> IrTerm 'm {
  let new_typ = match term.typ {
    some t => Optional::some (state.solve_type (&t)),
    none _ => Optional::none ()
  };
  let pos = term.pos;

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
      let nt = Vec::mk ctx.mod_reg;
      let n = terms.size ();
      let i = 0;
      for i < n {
        let t = terms.get i;
        nt.push (solve_term (ctx, state, &t));
        i <- i + 1;
      }
      IrTerm::new_block (nt, new_typ, pos)
    },
    injection c => {
      let svt = state.solve_type (&(c.variant_type));
      let final_idx = match svt.find_tag_idx (&(c.tag)) {
        some v => Optional::some v,
        none _ => c.tag_index
      };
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
      let new_arg = struct {
        id = c.arg.id,
        typ = state.solve_type (&(c.arg.typ))
      };
      IrTerm::new_lambda (ctx.mod_reg, new_arg, solve_term (ctx, state, c.body.as_raw ()), new_typ, pos)
    },
    let_t c => {
      let new_vt = match c.var_type {
        some vt => Optional::some (state.solve_type (&vt)),
        none _ => Optional::none ()
      };
      IrTerm::new_let (ctx.mod_reg, c.var, new_vt, solve_term (ctx, state, c.value.as_raw ()), new_typ, pos)
    },
    match_t c => {
      let st = solve_term (ctx, state, c.term.as_raw ());
      let new_arms = Vec::mk ctx.mod_reg;
      let n = c.arms.size ();
      let i = 0;
      for i < n {
        let arm = c.arms.get i;
        let final_idx = match arm.index {
          some _ => arm.index,
          none _ => match st.typ {
            some stt => {
              let tr = lookup_variant_tag_type (ctx, &stt, &(arm.tag));
              if tr.0 >= 0 { Optional::some tr.0 } else { arm.index }
            },
            none _ => arm.index
          }
        };
        let sb = solve_term (ctx, state, arm.body.as_raw ());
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
      let st = solve_term (ctx, state, c.term.as_raw ());
      let rtype = match st.typ {
        some stt => {
          let red = reduce_whnf (ctx, &stt);
          Optional::some (red.unfold_mu ctx.mod_reg)
        },
        none _ => c.reduced_type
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
      let nvals = Vec::mk ctx.mod_reg;
      let n = values.size ();
      let i = 0;
      for i < n {
        let lv = values.get i;
        let sv = solve_term (ctx, state, lv.value.as_raw ());
        nvals.push (struct { label = lv.label, value = ctx.mod_reg.alloc sv });
        i <- i + 1;
      }
      IrTerm::new_struct (nvals, new_typ, pos)
    },
    tuple_t elems => {
      let ne = Vec::mk ctx.mod_reg;
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        ne.push (solve_term (ctx, state, &e));
        i <- i + 1;
      }
      let res = IrTerm::new_tuple ne;
      res.typ <- new_typ;
      res.pos <- pos;
      res
    },
    type_abs c => IrTerm::new_type_abs (ctx.mod_reg, c.param, solve_term (ctx, state, c.body.as_raw ()), new_typ, pos),
    _ => {
      let out = *term;
      out.typ <- new_typ;
      out
    }
  }
}
}

fn type_has_evar ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    exist_var_t _ => true,
    app_t a => type_has_evar ['m] (a.fun.as_raw ()) || type_has_evar ['m] (a.arg.as_raw ()),
    array_t arr => type_has_evar ['m] (arr.elem.as_raw ()),
    fun_t f => type_has_evar ['m] (f.arg.as_raw ()) || type_has_evar ['m] (f.ret.as_raw ()),
    forall_t fa => type_has_evar ['m] (fa.body.as_raw ()),
    lambda_t l => type_has_evar ['m] (l.body.as_raw ()),
    mu_t m => type_has_evar ['m] (m.body.as_raw ()),
    struct_t fields => {
      let n = fields.size ();
      let i = 0;
      for i < n {
        let f = fields.get i;
        if type_has_evar ['m] (f.typ.as_raw ()) { return true; }
        i <- i + 1;
      }
      false
    },
    tuple_t elems => {
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        if type_has_evar ['m] (&e) { return true; }
        i <- i + 1;
      }
      false
    },
    variant_t tags => {
      let n = tags.size ();
      let i = 0;
      for i < n {
        let tag = tags.get i;
        if type_has_evar ['m] (tag.typ.as_raw ()) { return true; }
        i <- i + 1;
      }
      false
    },
    _ => false
  }
}

pub fn find_unsolved_let_evar ['m: Region](term: &IrTerm 'm) -> Optional (String 'm) {
  let none_s = Optional::none ();
  match term.data {
    let_t c => {
      match c.var_type {
        some vt => {
          if type_has_evar ['m] (&vt) {
            return Optional::some c.var;
          }
        },
        none _ => ()
      }
      find_unsolved_let_evar ['m] (c.value.as_raw ())
    },
    block terms => {
      let n = terms.size ();
      let i = 0;
      for i < n {
        let t = terms.get i;
        match find_unsolved_let_evar ['m] (&t) {
          some v => return Optional::some v,
          none _ => ()
        }
        i <- i + 1;
      }
      none_s
    },
    app_term c => {
      match find_unsolved_let_evar ['m] (c.fun.as_raw ()) {
        some v => return Optional::some v,
        none _ => ()
      }
      find_unsolved_let_evar ['m] (c.arg.as_raw ())
    },
    app_type c => find_unsolved_let_evar ['m] (c.fun.as_raw ()),
    assign c => {
      match find_unsolved_let_evar ['m] (c.arg.as_raw ()) {
        some v => return Optional::some v,
        none _ => ()
      }
      find_unsolved_let_evar ['m] (c.ret.as_raw ())
    },
    lambda c => find_unsolved_let_evar ['m] (c.body.as_raw ()),
    loop_t b => find_unsolved_let_evar ['m] (b.as_raw ()),
    region_t r => find_unsolved_let_evar ['m] (r.body.as_raw ()),
    return_t e => find_unsolved_let_evar ['m] (e.as_raw ()),
    match_t c => {
      match find_unsolved_let_evar ['m] (c.term.as_raw ()) {
        some v => return Optional::some v,
        none _ => ()
      }
      let n = c.arms.size ();
      let i = 0;
      for i < n {
        let arm = c.arms.get i;
        match find_unsolved_let_evar ['m] (arm.body.as_raw ()) {
          some v => return Optional::some v,
          none _ => ()
        }
        i <- i + 1;
      }
      none_s
    },
    _ => none_s
  }
}
