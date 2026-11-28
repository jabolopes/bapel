implements bapel.compiler.ts

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

fn same_named_ids(a: &Vector (NamedType IrType), b: &Vector (NamedType IrType)) -> bool {
  let n: i64 = a.size ();
  if n != b.size () { return false; }
  let i: i64 = 0;
  let ok: bool = true;
  for i < n && ok {
    let fa: NamedType IrType = a.get i;
    let fb: NamedType IrType = b.get i;
    if fa.id != fb.id { ok <- false; }
    i <- i + 1;
  }
  ok
}

pub type UnificationState = struct {
  solutions: Map i64 IrType,
  evar_gen: i64
}

impl UnificationState {
  fn mk() -> UnificationState {
    struct {
      solutions = Map::mk [i64, IrType] (),
      evar_gen = 0
    }
  }

  fn new_evar(self: &Self) -> IrType {
    let id: i64 = (*self).evar_gen;
    Ptr::set (self, set (*self) { evar_gen = id + 1 });
    IrType::new_exist_var id
  }

  fn is_assigned(self: &Self, tvar: &IrType) -> bool {
    match (*tvar).data {
      exist_var_t id => (*self).solutions.contains (&id),
      _ => false
    }
  }

  fn is_unassigned(self: &Self, tvar: &IrType) -> bool {
    match (*tvar).data {
      exist_var_t id => !((*self).solutions.contains (&id)),
      _ => false
    }
  }

  fn get_solution(self: &Self, evar: &IrType) -> IrType {
    match (*evar).data {
      exist_var_t id => {
        let opt: Optional IrType = (*self).solutions.get (&id);
        if !(opt.has_value ()) {
          return *evar;
        }
        let sol: IrType = opt.get_value ();
        if self.is_assigned (&sol) {
          let final_sol: IrType = self.get_solution (&sol);
          (*self).solutions.insert (id, final_sol);
          return final_sol;
        }
        sol
      },
      _ => *evar
    }
  }

  fn can_assign(evar: &IrType, typ: &IrType) -> bool {
    match (*typ).data {
      forall_t _ => false,
      exist_var_t tid => match (*evar).data {
        exist_var_t eid => tid < eid,
        _ => false
      },
      _ => true
    }
  }

  fn solve_evar(self: &Self, evar: &IrType, typ: IrType) -> () {
    match (*evar).data {
      exist_var_t id => {
        (*self).solutions.insert (id, typ);
      },
      _ => ()
    }
  }

  fn solve_type(self: &Self, typ: &IrType) -> IrType {
    match (*typ).data {
      exist_var_t _ => {
        if self.is_assigned typ {
          let sol: IrType = self.get_solution typ;
          return self.solve_type (&sol);
        }
        *typ
      },
      app_t a => IrType::new_app (
        self.solve_type (a.fun.get ()),
        self.solve_type (a.arg.get ())
      ),
      array_t arr => IrType::new_array (
        self.solve_type (arr.elem.get ()),
        arr.size
      ),
      fun_t f => IrType::new_fun (
        self.solve_type (f.arg.get ()),
        self.solve_type (f.ret.get ())
      ),
      forall_t fa => IrType::new_forall (
        fa.param,
        self.solve_type (fa.body.get ())
      ),
      lambda_t l => IrType::new_lambda (
        l.var,
        l.kind,
        self.solve_type (l.body.get ())
      ),
      mu_t m => IrType::new_mu (
        m.var,
        m.kind,
        self.solve_type (m.body.get ())
      ),
      struct_t fields => {
        let nf: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
        let n: i64 = fields.size ();
        let i: i64 = 0;
        for i < n {
          let f: NamedType IrType = fields.get i;
          nf.push_back (struct { id = f.id, typ = SharedPtr::make_shared [IrType] (self.solve_type (f.typ.get ())) });
          i <- i + 1;
        }
        IrType::new_struct nf
      },
      tuple_t elems => {
        let ne: Vector IrType = Vector::mk [IrType] ();
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          let e: IrType = elems.get i;
          ne.push_back (self.solve_type (&e));
          i <- i + 1;
        }
        IrType::new_tuple ne
      },
      variant_t tags => {
        let nt: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
        let n: i64 = tags.size ();
        let i: i64 = 0;
        for i < n {
          let tag: NamedType IrType = tags.get i;
          nt.push_back (struct { id = tag.id, typ = SharedPtr::make_shared [IrType] (self.solve_type (tag.typ.get ())) });
          i <- i + 1;
        }
        IrType::new_variant nt
      },
      _ => *typ
    }
  }
}

fn unify_impl(
  ctx: &Context,
  state: &UnificationState,
  left: &IrType,
  right: &IrType,
  assumed: &Vector TypePair
) -> Optional String {
  if state.is_assigned left {
    let sol: IrType = state.get_solution left;
    return unify_impl (ctx, state, &sol, right, assumed);
  }
  if state.is_assigned right {
    let sol: IrType = state.get_solution right;
    return unify_impl (ctx, state, left, &sol, assumed);
  }

  match (*left).data {
    exist_var_t lid => match (*right).data {
      exist_var_t rid => {
        if lid == rid { return Optional::none [String] (); }
      },
      _ => ()
    },
    _ => ()
  }

  if state.is_unassigned left && UnificationState::can_assign (left, right) {
    state.solve_evar (left, *right);
    return Optional::none [String] ();
  }
  if state.is_unassigned right && UnificationState::can_assign (right, left) {
    state.solve_evar (right, *left);
    return Optional::none [String] ();
  }

  if left.equals right {
    return Optional::none [String] ();
  }

  if is_assumed (assumed, left, right) {
    return Optional::none [String] ();
  }

  match (*right).data {
    forall_t _ => {
      let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_type right;
      let new_ctx: Context = res.0;
      let body: IrType = res.2;
      return unify_impl (&new_ctx, state, left, &body, assumed);
      ()
    },
    _ => ()
  }

  match (*left).data {
    forall_t lf => {
      let evar: IrType = state.new_evar ();
      let new_body: IrType = IrType::substitute_var (lf.body.get (), &(lf.param.var), &evar);
      return unify_impl (ctx, state, &new_body, right, assumed);
      ()
    },
    _ => ()
  }

  match (*left).data {
    mu_t _ => match (*right).data {
      mu_t rm => {
        assumed.push_back (struct { left = *left, right = *right });
        let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_type left;
        let new_ctx: Context = res.0;
        let tp: TypeParam IrType = res.1;
        let body: IrType = res.2;
        let fresh_v: IrType = IrType::new_var tp.var;
        let right_body: IrType = IrType::substitute_var (rm.body.get (), &(rm.var), &fresh_v);
        let err: Optional String = unify_impl (&new_ctx, state, &body, &right_body, assumed);
        assumed.pop_back ();
        return err;
        ()
      },
      _ => {
        assumed.push_back (struct { left = *left, right = *right });
        let unfolded: IrType = unfold_mu_type left;
        let err: Optional String = unify_impl (ctx, state, &unfolded, right, assumed);
        assumed.pop_back ();
        return err;
        ()
      }
    },
    _ => ()
  }

  match (*right).data {
    mu_t _ => {
      assumed.push_back (struct { left = *left, right = *right });
      let unfolded: IrType = unfold_mu_type right;
      let err: Optional String = unify_impl (ctx, state, left, &unfolded, assumed);
      assumed.pop_back ();
      return err;
      ()
    },
    _ => ()
  }

  match (*left).data {
    name_t ln => {
      let opt_a: Optional AliasBindData = ctx.lookup_alias (&ln);
      if opt_a.has_value () {
        let ad: AliasBindData = opt_a.get_value ();
        return unify_impl (ctx, state, &(ad.typ), right, assumed);
      }
    },
    _ => ()
  }

  match (*right).data {
    name_t rn => {
      let opt_a: Optional AliasBindData = ctx.lookup_alias (&rn);
      if opt_a.has_value () {
        let ad: AliasBindData = opt_a.get_value ();
        return unify_impl (ctx, state, left, &(ad.typ), assumed);
      }
    },
    _ => ()
  }

  match (*left).data {
    app_t la => match (*right).data {
      app_t ra => {
        let e1: Optional String = unify_impl (ctx, state, la.fun.get (), ra.fun.get (), assumed);
        if e1.has_value () {
          let err: String = String::from_view "mismatch in function types: ";
          let e1s: String = e1.get_value ();
          err.append (e1s.view ());
          return Optional::make_optional [String] err;
        }
        let e2: Optional String = unify_impl (ctx, state, la.arg.get (), ra.arg.get (), assumed);
        if e2.has_value () {
          let err: String = String::from_view "mismatch in argument types: ";
          let e2s: String = e2.get_value ();
          err.append (e2s.view ());
          return Optional::make_optional [String] err;
        }
        return Optional::none [String] ();
        ()
      },
      _ => ()
    },
    array_t la => match (*right).data {
      array_t ra => {
        let e1: Optional String = unify_impl (ctx, state, la.elem.get (), ra.elem.get (), assumed);
        if e1.has_value () {
          let err: String = String::from_view "mismatch in array element types: ";
          let e1s: String = e1.get_value ();
          err.append (e1s.view ());
          return Optional::make_optional [String] err;
        }
        if la.size != ra.size {
          let err: String = String::from_view "expected array with ";
          let ls: String = i64_to_string la.size;
          err.append (ls.view ());
          err.append " elements; got ";
          let rs: String = i64_to_string ra.size;
          err.append (rs.view ());
          err.append " elements";
          return Optional::make_optional [String] err;
        }
        return Optional::none [String] ();
        ()
      },
      _ => ()
    },
    lambda_t _ => match (*right).data {
      lambda_t rl => {
        let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_type left;
        let new_ctx: Context = res.0;
        let tp: TypeParam IrType = res.1;
        let body: IrType = res.2;
        let fresh_v: IrType = IrType::new_var tp.var;
        let right_body: IrType = IrType::substitute_var (rl.body.get (), &(rl.var), &fresh_v);
        return unify_impl (&new_ctx, state, &body, &right_body, assumed);
        ()
      },
      _ => ()
    },
    fun_t lf => match (*right).data {
      fun_t rf => {
        let e1: Optional String = unify_impl (ctx, state, lf.arg.get (), rf.arg.get (), assumed);
        if e1.has_value () { return e1; }
        return unify_impl (ctx, state, lf.ret.get (), rf.ret.get (), assumed);
        ()
      },
      _ => ()
    },
    struct_t lf => match (*right).data {
      struct_t rf => {
        if same_named_ids (&lf, &rf) {
          let n: i64 = lf.size ();
          let i: i64 = 0;
          let err: Optional String = Optional::none [String] ();
          for i < n && !(err.has_value ()) {
            let a: NamedType IrType = lf.get i;
            let b: NamedType IrType = rf.get i;
            err <- unify_impl (ctx, state, a.typ.get (), b.typ.get (), assumed);
            i <- i + 1;
          }
          return err;
        }
      },
      _ => ()
    },
    tuple_t le => match (*right).data {
      tuple_t re => {
        let n: i64 = le.size ();
        if n == re.size () {
          let i: i64 = 0;
          let err: Optional String = Optional::none [String] ();
          for i < n && !(err.has_value ()) {
            let a: IrType = le.get i;
            let b: IrType = re.get i;
            err <- unify_impl (ctx, state, &a, &b, assumed);
            i <- i + 1;
          }
          return err;
        }
      },
      _ => ()
    },
    variant_t lt => match (*right).data {
      variant_t rt => {
        if same_named_ids (&lt, &rt) {
          let n: i64 = lt.size ();
          let i: i64 = 0;
          let err: Optional String = Optional::none [String] ();
          for i < n && !(err.has_value ()) {
            let a: NamedType IrType = lt.get i;
            let b: NamedType IrType = rt.get i;
            err <- unify_impl (ctx, state, a.typ.get (), b.typ.get (), assumed);
            i <- i + 1;
          }
          return err;
        }
      },
      _ => ()
    },
    name_t ln => match (*right).data {
      name_t rn => {
        if ln == rn && ctx.contains_const (&ln) {
          return Optional::none [String] ();
        }
      },
      _ => ()
    },
    var_t lv => match (*right).data {
      var_t rv => {
        if lv == rv { return Optional::none [String] (); }
      },
      _ => ()
    },
    _ => ()
  }

  let err: String = String::from_view "expected type ";
  let ls: String = left.to_string ();
  err.append (ls.view ());
  err.append "; got ";
  let rs: String = right.to_string ();
  err.append (rs.view ());
  Optional::make_optional [String] err
}

pub fn unify(ctx: &Context, state: &UnificationState, left: &IrType, right: &IrType) -> Optional String {
  let e1: Optional String = is_wellformed_type (ctx, left);
  if e1.has_value () { return e1; }
  let e2: Optional String = is_wellformed_type (ctx, right);
  if e2.has_value () { return e2; }
  let assumed: Vector TypePair = Vector::mk [TypePair] ();
  let err: Optional String = unify_impl (ctx, state, left, right, &assumed);
  if err.has_value () {
    let msg: String = err.get_value ();
    msg.append "\n  unifying ";
    let ls: String = left.to_string ();
    msg.append (ls.view ());
    msg.append " and ";
    let rs: String = right.to_string ();
    msg.append (rs.view ());
    return Optional::make_optional [String] msg;
  }
  Optional::none [String] ()
}
