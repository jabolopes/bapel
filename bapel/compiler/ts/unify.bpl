implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}


fn same_named_ids ['m: Region](a: &Vec 'm (NamedType 'm (IrType 'm)), b: &Vec 'm (NamedType 'm (IrType 'm))) -> bool {
  let n = a.size ();
  if n != b.size () { return false; }
  let i = 0;
  let ok = true;
  for i < n && ok {
    let fa = a.get i;
    let fb = b.get i;
    if fa.id != fb.id { ok <- false; }
    i <- i + 1;
  }
  ok
}

pub type UnificationState ['m: Region] = struct {
  mod_reg: RegionHandle 'm,
  solutions: Map 'm i64 (IrType 'm),
  defaults: Map 'm i64 (IrType 'm),
  evar_gen: i64
}

impl ['m: Region] UnificationState 'm {
  fn mk(mod_reg: RegionHandle 'm) -> UnificationState 'm {
    struct {
      mod_reg = mod_reg,
      solutions = Map::mk mod_reg,
      defaults = Map::mk mod_reg,
      evar_gen = 0
    }
  }

  fn new_evar(self: &Self) -> IrType 'm {
    let id = self.evar_gen;
    Ptr::set (&(self.evar_gen), id + 1);
    IrType::new_exist_var id
  }

  fn new_evar_with_default(self: &Self, default_t: IrType 'm) -> IrType 'm {
    let id = self.evar_gen;
    Ptr::set (&(self.evar_gen), id + 1);
    let dm = self.defaults;
    dm.insert (id, default_t);
    IrType::new_exist_var id
  }

  fn apply_defaults(self: &Self) -> () {
    let dm = self.defaults;
    let sm = self.solutions;
    let keys = dm.keys ();
    for k in keys {
      let ev = IrType::new_exist_var k;
      let sol = self.get_solution (&ev);
      match sol.data {
        exist_var_t uid => {
          match dm.get (&k) {
            some d => {
              sm.insert (uid, d);
              ()
            },
            none _ => ()
          }
        },
        _ => ()
      }
    }
  }

  fn is_assigned(self: &Self, tvar: &IrType 'm) -> bool {
    match tvar.data {
      exist_var_t id => {
        let m = self.solutions;
        m.contains (&id)
      },
      _ => false
    }
  }

  fn is_unassigned(self: &Self, tvar: &IrType 'm) -> bool {
    match tvar.data {
      exist_var_t id => {
        let m = self.solutions;
        !(m.contains (&id))
      },
      _ => false
    }
  }

  fn get_solution(self: &Self, evar: &IrType 'm) -> IrType 'm {
    match evar.data {
      exist_var_t id => {
        let m = self.solutions;
        let sol = match m.get (&id) {
          some s => s,
          none _ => return *evar
        };
        if self.is_assigned (&sol) {
          let final_sol = self.get_solution (&sol);
          m.insert (id, final_sol);
          return final_sol;
        }
        sol
      },
      _ => *evar
    }
  }

  fn can_assign(evar: &IrType 'm, typ: &IrType 'm) -> bool {
    match typ.data {
      forall_t _ => false,
      exist_var_t tid => match evar.data {
        exist_var_t eid => tid < eid,
        _ => false
      },
      _ => true
    }
  }

  fn solve_evar(self: &Self, evar: &IrType 'm, typ: IrType 'm) -> () {
    match evar.data {
      exist_var_t id => {
        let m = self.solutions;
        m.insert (id, typ);
        ()
      },
      _ => ()
    }
  }

  fn solve_type(self: &Self, typ: &IrType 'm) -> IrType 'm {
    if self.solutions.size () == 0 {
      return *typ;
    }
    let res = self.solve_type_inner typ;
    res.1
  }

  fn solve_type_inner(self: &Self, typ: &IrType 'm) -> (bool, IrType 'm) {
    match typ.data {
      exist_var_t _ => {
        if self.is_assigned typ {
          let sol = self.get_solution typ;
          let resolved = self.solve_type_inner &sol;
          return (true, resolved.1);
        }
        (false, *typ)
      },
      app_t a => {
        let f = self.solve_type_inner (a.fun.as_raw ());
        let x = self.solve_type_inner (a.arg.as_raw ());
        if !f.0 && !x.0 {
          return (false, *typ);
        }
        (true, IrType::new_app (self.mod_reg, f.1, x.1))
      },
      array_t arr => {
        let e = self.solve_type_inner (arr.elem.as_raw ());
        if !e.0 {
          return (false, *typ);
        }
        (true, IrType::new_array (self.mod_reg, e.1, arr.size))
      },
      fun_t f => {
        let a = self.solve_type_inner (f.arg.as_raw ());
        let r = self.solve_type_inner (f.ret.as_raw ());
        if !a.0 && !r.0 {
          return (false, *typ);
        }
        (true, IrType::new_fun (self.mod_reg, a.1, r.1))
      },
      forall_t fa => {
        let b = self.solve_type_inner (fa.body.as_raw ());
        if !b.0 {
          return (false, *typ);
        }
        (true, IrType::new_forall (self.mod_reg, fa.param, b.1))
      },
      lambda_t l => {
        let b = self.solve_type_inner (l.body.as_raw ());
        if !b.0 {
          return (false, *typ);
        }
        (true, IrType::new_lambda (self.mod_reg, l.var, l.kind, b.1))
      },
      mu_t m => {
        let b = self.solve_type_inner (m.body.as_raw ());
        if !b.0 {
          return (false, *typ);
        }
        (true, IrType::new_mu (self.mod_reg, m.var, m.kind, b.1))
      },
      struct_t fields => {
        let changed = false;
        let nf = fields;
        let n = fields.size ();
        for i in Range::mk (0, n) {
          let f = fields.get i;
          let fr = self.solve_type_inner (f.typ.as_raw ());
          if fr.0 {
            if !changed {
              changed <- true;
              nf <- Vec::mk self.mod_reg;
              for j in Range::mk (0, i) {
                nf.push (fields.get j);
              }
            }
            nf.push (struct { id = f.id, typ = self.mod_reg.alloc fr.1 });
          } else if changed {
            nf.push f;
          }
        }
        if !changed {
          return (false, *typ);
        }
        (true, IrType::new_struct nf)
      },
      tuple_t elems => {
        let changed = false;
        let ne = elems;
        let n = elems.size ();
        for i in Range::mk (0, n) {
          let e = elems.get i;
          let er = self.solve_type_inner &e;
          if er.0 {
            if !changed {
              changed <- true;
              ne <- Vec::mk self.mod_reg;
              for j in Range::mk (0, i) {
                ne.push (elems.get j);
              }
            }
            ne.push er.1;
          } else if changed {
            ne.push e;
          }
        }
        if !changed {
          return (false, *typ);
        }
        (true, IrType::new_tuple ne)
      },
      variant_t tags => {
        let changed = false;
        let nt = tags;
        let n = tags.size ();
        for i in Range::mk (0, n) {
          let tag = tags.get i;
          let tr = self.solve_type_inner (tag.typ.as_raw ());
          if tr.0 {
            if !changed {
              changed <- true;
              nt <- Vec::mk self.mod_reg;
              for j in Range::mk (0, i) {
                nt.push (tags.get j);
              }
            }
            nt.push (struct { id = tag.id, typ = self.mod_reg.alloc tr.1 });
          } else if changed {
            nt.push tag;
          }
        }
        if !changed {
          return (false, *typ);
        }
        (true, IrType::new_variant nt)
      },
      _ => (false, *typ)
    }
  }
}

scope ['m: Region, 'r: Region] {
fn try_join_region_types(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  t1: &IrType 'm,
  t2: &IrType 'm,
  assumed: &Vec 'r (TypePair 'm)
) -> Optional (IrType 'm) {
  let lp = extract_region_ptr t1;
  let rp = extract_region_ptr t2;
  if lp.0 == 0 || rp.0 == 0 || (lp.0 == rp.0 && lp.1 == rp.1) {
    return Optional::none ();
  }
  let lr = String::from_view (ctx.mod_reg, lp.1);
  let rr = String::from_view (ctx.mod_reg, rp.1);
  let jname = match ctx.region_join (&lr, &rr) {
    some j => j,
    none _ => return Optional::none ()
  };
  let jreg = if ctx.contains_type_param (&jname) {
    IrType::new_var jname
  } else {
    IrType::new_name jname
  };
  match unify_impl (ctx, state, &(lp.2), &(rp.2), assumed) {
    ok _ => {
      let jelem = state.solve_type (&(lp.2));
      let jty = IrType::new_app (
        ctx.mod_reg,
        IrType::new_app (ctx.mod_reg, IrType::new_name (String::from_view (ctx.mod_reg, "RegionPtr")), jreg),
        jelem
      );
      Optional::some jty
    },
    err _ => Optional::none ()
  }
}

fn unify_impl(
  ctx: &Context 'm 'r,
  state: &UnificationState 'm,
  left: &IrType 'm,
  right: &IrType 'm,
  assumed: &Vec 'r (TypePair 'm)
) -> Result () (String 'r) {
  if state.is_assigned left {
    let sol = state.get_solution left;
    let rsol = state.solve_type right;
    match try_join_region_types (ctx, state, &sol, &rsol, assumed) {
      some jty => {
        state.solve_evar (left, jty);
        return Result::ok ();
      },
      none _ => ()
    }
    return unify_impl (ctx, state, &sol, right, assumed);
  }
  if state.is_assigned right {
    let sol = state.get_solution right;
    let lsol = state.solve_type left;
    match try_join_region_types (ctx, state, &lsol, &sol, assumed) {
      some jty => {
        state.solve_evar (right, jty);
        return Result::ok ();
      },
      none _ => ()
    }
    return unify_impl (ctx, state, left, &sol, assumed);
  }

  match left.data {
    exist_var_t lid => match right.data {
      exist_var_t rid => {
        if lid == rid { return Result::ok (); }
      },
      _ => ()
    },
    _ => ()
  }

  if state.is_unassigned left && UnificationState::can_assign (left, right) {
    state.solve_evar (left, *right);
    return Result::ok ();
  }
  if state.is_unassigned right && UnificationState::can_assign (right, left) {
    state.solve_evar (right, *left);
    return Result::ok ();
  }

  if left.equals right {
    return Result::ok ();
  }

  if is_assumed (assumed, left, right) {
    return Result::ok ();
  }

  match right.data {
    forall_t _ => {
      let res = ctx.add_fresh_type right;
      let new_ctx = res.0;
      let body = res.2;
      return unify_impl (&new_ctx, state, left, &body, assumed);
      ()
    },
    _ => ()
  }

  match left.data {
    forall_t lf => {
      let evar = state.new_evar ();
      let new_body = IrType::substitute_var (lf.body.as_raw (), ctx.mod_reg, lf.param.var, &evar);
      return unify_impl (ctx, state, &new_body, right, assumed);
      ()
    },
    _ => ()
  }

  match left.data {
    mu_t lm => match right.data {
      mu_t rm => {
        assumed.push (struct { left = *left, right = *right });
        let r = if !(ctx.contains_type_param (&lm.var)) {
          let empty_bounds = Vec::mk ['m, IrType 'm] ctx.mod_reg;
          let new_ctx = ctx.add_bind_unchecked (Binding::new_type_param (lm.var, lm.kind, empty_bounds));
          let body = lm.body.get ();
          let right_body = if rm.var == lm.var {
            rm.body.get ()
          } else {
            let v = IrType::new_var lm.var;
            IrType::substitute_var (rm.body.as_raw (), ctx.mod_reg, rm.var, &v)
          };
          unify_impl (&new_ctx, state, &body, &right_body, assumed)
        } else {
          let res = ctx.add_fresh_type left;
          let new_ctx = res.0;
          let tp = res.1;
          let body = res.2;
          let fresh_v = IrType::new_var tp.var;
          let right_body = IrType::substitute_var (rm.body.as_raw (), ctx.mod_reg, rm.var, &fresh_v);
          unify_impl (&new_ctx, state, &body, &right_body, assumed)
        };
        assumed.pop_back ();
        return r;
        ()
      },
      _ => {
        assumed.push (struct { left = *left, right = *right });
        let unfolded = left.unfold_mu ctx.mod_reg;
        let r = unify_impl (ctx, state, &unfolded, right, assumed);
        assumed.pop_back ();
        return r;
        ()
      }
    },
    _ => ()
  }

  match right.data {
    mu_t _ => {
      assumed.push (struct { left = *left, right = *right });
      let unfolded = right.unfold_mu ctx.mod_reg;
      let r = unify_impl (ctx, state, left, &unfolded, assumed);
      assumed.pop_back ();
      return r;
      ()
    },
    _ => ()
  }

  match left.data {
    name_t ln => {
      match ctx.lookup_alias_sym (&ln) {
        some ad => return unify_impl (ctx, state, &(ad.typ), right, assumed),
        none _ => ()
      }
    },
    _ => ()
  }

  match right.data {
    name_t rn => {
      match ctx.lookup_alias_sym (&rn) {
        some ad => return unify_impl (ctx, state, left, &(ad.typ), assumed),
        none _ => ()
      }
    },
    _ => ()
  }

  match left.data {
    app_t la => match right.data {
      app_t ra => {
        match unify_impl (ctx, state, la.fun.as_raw (), ra.fun.as_raw (), assumed) {
          ok _ => (),
          err e1s => {
            let err = StringBuilder::mk ctx.reg;
            format (&err, "mismatch in function types: {e1s}");
            return Result::err (err.freeze ());
          }
        }
        match unify_impl (ctx, state, la.arg.as_raw (), ra.arg.as_raw (), assumed) {
          ok _ => (),
          err e2s => {
            let err = StringBuilder::mk ctx.reg;
            format (&err, "mismatch in argument types: {e2s}");
            return Result::err (err.freeze ());
          }
        }
        return Result::ok ();
        ()
      },
      _ => ()
    },
    array_t la => match right.data {
      array_t ra => {
        match unify_impl (ctx, state, la.elem.as_raw (), ra.elem.as_raw (), assumed) {
          ok _ => (),
          err e1s => {
            let err = StringBuilder::mk ctx.reg;
            format (&err, "mismatch in array element types: {e1s}");
            return Result::err (err.freeze ());
          }
        }
        if la.size != ra.size {
          let err = StringBuilder::mk ctx.reg;
          format (&err, "expected array with {la.size} elements; got {ra.size} elements");
          return Result::err (err.freeze ());
        }
        return Result::ok ();
        ()
      },
      _ => ()
    },
    lambda_t ll => match right.data {
      lambda_t rl => {
        if !(ctx.contains_type_param (&ll.var)) {
          let empty_bounds = Vec::mk ['m, IrType 'm] ctx.mod_reg;
          let new_ctx = ctx.add_bind_unchecked (Binding::new_type_param (ll.var, ll.kind, empty_bounds));
          let body = ll.body.get ();
          let right_body = if rl.var == ll.var {
            rl.body.get ()
          } else {
            let v = IrType::new_var ll.var;
            IrType::substitute_var (rl.body.as_raw (), ctx.mod_reg, rl.var, &v)
          };
          return unify_impl (&new_ctx, state, &body, &right_body, assumed);
        }
        let res = ctx.add_fresh_type left;
        let new_ctx = res.0;
        let tp = res.1;
        let body = res.2;
        let fresh_v = IrType::new_var tp.var;
        let right_body = IrType::substitute_var (rl.body.as_raw (), ctx.mod_reg, rl.var, &fresh_v);
        return unify_impl (&new_ctx, state, &body, &right_body, assumed);
        ()
      },
      _ => ()
    },
    fun_t lf => match right.data {
      fun_t rf => {
        unify_impl (ctx, state, lf.arg.as_raw (), rf.arg.as_raw (), assumed)?;
        return unify_impl (ctx, state, lf.ret.as_raw (), rf.ret.as_raw (), assumed);
        ()
      },
      _ => ()
    },
    struct_t lf => match right.data {
      struct_t rf => {
        if same_named_ids (&lf, &rf) {
          let n = lf.size ();
          for i in Range::mk (0, n) {
            let a = lf.get i;
            let b = rf.get i;
            unify_impl (ctx, state, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
          }
          return Result::ok ();
        }
      },
      _ => ()
    },
    tuple_t le => match right.data {
      tuple_t re => {
        let n = le.size ();
        if n == re.size () {
          for i in Range::mk (0, n) {
            let a = le.get i;
            let b = re.get i;
            unify_impl (ctx, state, &a, &b, assumed)?;
          }
          return Result::ok ();
        }
      },
      _ => ()
    },
    variant_t lt => match right.data {
      variant_t rt => {
        if same_named_ids (&lt, &rt) {
          let n = lt.size ();
          for i in Range::mk (0, n) {
            let a = lt.get i;
            let b = rt.get i;
            unify_impl (ctx, state, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
          }
          return Result::ok ();
        }
      },
      _ => ()
    },
    name_t ln => match right.data {
      name_t rn => {
        if ln.name == rn.name && ctx.contains_const (&(ln.name)) {
          return Result::ok ();
        }
      },
      _ => ()
    },
    var_t lv => match right.data {
      var_t rv => {
        if lv == rv { return Result::ok (); }
      },
      _ => ()
    },
    _ => ()
  }

  let err = StringBuilder::mk ctx.reg;
  format (&err, "expected type {*left}; got {*right}");
  Result::err (err.freeze ())
}

pub fn unify(ctx: &Context 'm 'r, state: &UnificationState 'm, left: &IrType 'm, right: &IrType 'm) -> Result () (String 'r) {
  is_wellformed_type_res (ctx, left)?;
  is_wellformed_type_res (ctx, right)?;
  let assumed = Vec::mk ctx.reg;
  match unify_impl (ctx, state, left, right, &assumed) {
    ok _ => Result::ok (),
    err msg => {
      let err = StringBuilder::mk ctx.reg;
      format (&err, "{msg}\n  unifying {*left} and {*right}");
      Result::err (err.freeze ())
    }
  }
}
}
