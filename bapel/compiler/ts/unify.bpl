implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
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
    let n = keys.size ();
    let i = 0;
    for i < n {
      let k = keys.get i;
      let ev = IrType::new_exist_var k;
      let sol = self.get_solution (&ev);
      match sol.data {
        exist_var_t uid => {
          let opt_d = dm.get (&k);
          if opt_d.has_value () {
            sm.insert (uid, opt_d.get_value ());
            ()
          }
        },
        _ => ()
      }
      i <- i + 1;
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
        let opt = m.get (&id);
        if !(opt.has_value ()) {
          return *evar;
        }
        let sol = opt.get_value ();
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
    match typ.data {
      exist_var_t _ => {
        if self.is_assigned typ {
          let sol = self.get_solution typ;
          return self.solve_type (&sol);
        }
        *typ
      },
      app_t a => IrType::new_app (self.mod_reg, 
        self.solve_type (a.fun.as_raw ()),
        self.solve_type (a.arg.as_raw ())
      ),
      array_t arr => IrType::new_array (self.mod_reg, 
        self.solve_type (arr.elem.as_raw ()),
        arr.size
      ),
      fun_t f => IrType::new_fun (self.mod_reg, 
        self.solve_type (f.arg.as_raw ()),
        self.solve_type (f.ret.as_raw ())
      ),
      forall_t fa => IrType::new_forall (self.mod_reg, 
        fa.param,
        self.solve_type (fa.body.as_raw ())
      ),
      lambda_t l => IrType::new_lambda (self.mod_reg, 
        l.var,
        l.kind,
        self.solve_type (l.body.as_raw ())
      ),
      mu_t m => IrType::new_mu (self.mod_reg, 
        m.var,
        m.kind,
        self.solve_type (m.body.as_raw ())
      ),
      struct_t fields => {
        let nf = Vec::mk self.mod_reg;
        let n = fields.size ();
        let i = 0;
        for i < n {
          let f = fields.get i;
          nf.push (struct { id = f.id, typ = self.mod_reg.alloc (self.solve_type (f.typ.as_raw ())) });
          i <- i + 1;
        }
        IrType::new_struct nf
      },
      tuple_t elems => {
        let ne = Vec::mk self.mod_reg;
        let n = elems.size ();
        let i = 0;
        for i < n {
          let e = elems.get i;
          ne.push (self.solve_type (&e));
          i <- i + 1;
        }
        IrType::new_tuple ne
      },
      variant_t tags => {
        let nt = Vec::mk self.mod_reg;
        let n = tags.size ();
        let i = 0;
        for i < n {
          let tag = tags.get i;
          nt.push (struct { id = tag.id, typ = self.mod_reg.alloc (self.solve_type (tag.typ.as_raw ())) });
          i <- i + 1;
        }
        IrType::new_variant nt
      },
      _ => *typ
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
  let same_family =
    (lp.0 <= 2 && rp.0 <= 2) ||
    ((lp.0 == 3 || lp.0 == 4) && (rp.0 == 3 || rp.0 == 4)) ||
    (lp.0 == 5 && rp.0 == 5);
  if !same_family {
    return Optional::none ();
  }
  let lr = String::from_view (ctx.mod_reg, lp.1);
  let rr = String::from_view (ctx.mod_reg, rp.1);
  let opt_j = ctx.region_join (&lr, &rr);
  if !(opt_j.has_value ()) {
    return Optional::none ();
  }
  let jname = opt_j.get_value ();
  let jreg = if ctx.contains_type_param (&jname) {
    IrType::new_var jname
  } else {
    IrType::new_name jname
  };
  if lp.0 == 5 {
    let jty = IrType::new_app (ctx.mod_reg, IrType::new_name (String::from_view (ctx.mod_reg, "String")), jreg);
    return Optional::make_optional jty;
  }
  match unify_impl (ctx, state, &(lp.2), &(rp.2), assumed) {
    ok _ => {
      let jelem = state.solve_type (&(lp.2));
      let ctor_name = if lp.0 <= 2 { stl::string::from_view "RegionPtr" } else { stl::string::from_view "Slice" };
      let jty = IrType::new_app (
        ctx.mod_reg,
        IrType::new_app (ctx.mod_reg, IrType::new_name (String::from_view (ctx.mod_reg, ctor_name.view ())), jreg),
        jelem
      );
      Optional::make_optional jty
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
    let opt_jty = try_join_region_types (ctx, state, &sol, &rsol, assumed);
    if opt_jty.has_value () {
      state.solve_evar (left, opt_jty.get_value ());
      return Result::ok ();
    }
    return unify_impl (ctx, state, &sol, right, assumed);
  }
  if state.is_assigned right {
    let sol = state.get_solution right;
    let lsol = state.solve_type left;
    let opt_jty = try_join_region_types (ctx, state, &lsol, &sol, assumed);
    if opt_jty.has_value () {
      state.solve_evar (right, opt_jty.get_value ());
      return Result::ok ();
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
      let new_body = IrType::substitute_var (lf.body.as_raw (), ctx.mod_reg, lf.param.var.view (), &evar);
      return unify_impl (ctx, state, &new_body, right, assumed);
      ()
    },
    _ => ()
  }

  match left.data {
    mu_t _ => match right.data {
      mu_t rm => {
        assumed.push (struct { left = *left, right = *right });
        let res = ctx.add_fresh_type left;
        let new_ctx = res.0;
        let tp = res.1;
        let body = res.2;
        let fresh_v = IrType::new_var tp.var;
        let right_body = IrType::substitute_var (rm.body.as_raw (), ctx.mod_reg, rm.var.view (), &fresh_v);
        let r = unify_impl (&new_ctx, state, &body, &right_body, assumed);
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
      let opt_a = ctx.lookup_alias (&ln);
      if opt_a.has_value () {
        let ad = opt_a.get_value ();
        return unify_impl (ctx, state, &(ad.typ), right, assumed);
      }
    },
    _ => ()
  }

  match right.data {
    name_t rn => {
      let opt_a = ctx.lookup_alias (&rn);
      if opt_a.has_value () {
        let ad = opt_a.get_value ();
        return unify_impl (ctx, state, left, &(ad.typ), assumed);
      }
    },
    _ => ()
  }

  // Temporary bootstrap bridge: String 'r unifies with StringView
  let ulp = extract_region_ptr left;
  if ulp.0 == 5 {
    match right.data {
      name_t rn => {
        if rn.view () == "StringView" { return Result::ok (); }
      },
      _ => ()
    }
  }
  let urp = extract_region_ptr right;
  if urp.0 == 5 {
    match left.data {
      name_t ln => {
        if ln.view () == "StringView" { return Result::ok (); }
      },
      _ => ()
    }
  }

  match left.data {
    app_t la => match right.data {
      app_t ra => {
        match unify_impl (ctx, state, la.fun.as_raw (), ra.fun.as_raw (), assumed) {
          ok _ => (),
          err e1s => {
            let err = StringBuilder::mk ctx.reg;
            err.append "mismatch in function types: ";
            err.append (e1s.view ());
            return Result::err (err.freeze ());
          }
        }
        match unify_impl (ctx, state, la.arg.as_raw (), ra.arg.as_raw (), assumed) {
          ok _ => (),
          err e2s => {
            let err = StringBuilder::mk ctx.reg;
            err.append "mismatch in argument types: ";
            err.append (e2s.view ());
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
            err.append "mismatch in array element types: ";
            err.append (e1s.view ());
            return Result::err (err.freeze ());
          }
        }
        if la.size != ra.size {
          let err = StringBuilder::mk ctx.reg;
          err.append "expected array with ";
          let ls = i64_to_string la.size;
          err.append (ls.view ());
          err.append " elements; got ";
          let rs = i64_to_string ra.size;
          err.append (rs.view ());
          err.append " elements";
          return Result::err (err.freeze ());
        }
        return Result::ok ();
        ()
      },
      _ => ()
    },
    lambda_t _ => match right.data {
      lambda_t rl => {
        let res = ctx.add_fresh_type left;
        let new_ctx = res.0;
        let tp = res.1;
        let body = res.2;
        let fresh_v = IrType::new_var tp.var;
        let right_body = IrType::substitute_var (rl.body.as_raw (), ctx.mod_reg, rl.var.view (), &fresh_v);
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
          let i = 0;
          for i < n {
            let a = lf.get i;
            let b = rf.get i;
            unify_impl (ctx, state, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
            i <- i + 1;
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
          let i = 0;
          for i < n {
            let a = le.get i;
            let b = re.get i;
            unify_impl (ctx, state, &a, &b, assumed)?;
            i <- i + 1;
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
          let i = 0;
          for i < n {
            let a = lt.get i;
            let b = rt.get i;
            unify_impl (ctx, state, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
            i <- i + 1;
          }
          return Result::ok ();
        }
      },
      _ => ()
    },
    name_t ln => match right.data {
      name_t rn => {
        if ln == rn && ctx.contains_const (&ln) {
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
  err.append "expected type ";
  ir_type_write ['m, 'r] (&err, left);
  err.append "; got ";
  ir_type_write ['m, 'r] (&err, right);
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
      err.append (msg.view ());
      err.append "\n  unifying ";
      ir_type_write ['m, 'r] (&err, left);
      err.append " and ";
      ir_type_write ['m, 'r] (&err, right);
      Result::err (err.freeze ())
    }
  }
}
}
