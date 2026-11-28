implements bapel.compiler.ts

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

pub fn lookup_mu_alias_name(ctx: &Context, mu_type: &IrType) -> Optional String {
  match (*mu_type).data {
    mu_t _ => {
      let res: Optional String = Optional::none [String] ();
      let cur: SharedPtr ContextNode = (*ctx).head;
      let empty_vars: Set String = Set::mk [String] ();
      for !(cur.is_null ()) && !(res.has_value ()) {
        let node: &ContextNode = cur.get ();
        match (*node).bind {
          alias_bind ad => {
            match ad.typ.data {
              mu_t _ => {
                let empty_subs: Map String IrType = Map::mk [String, IrType] ();
                if ts_match_type (&(ad.typ), mu_type, &empty_vars, &empty_subs) {
                  res <- Optional::make_optional [String] ad.name;
                }
              },
              _ => ()
            }
          },
          _ => ()
        }
        cur <- (*node).next;
      }
      res
    },
    _ => Optional::none [String] ()
  }
}

pub fn satisfies_bound(ctx: &Context, self_type: &IrType, bound: &IrType) -> Optional String {
  match (*self_type).data {
    var_t v => {
      let opt_tp: Optional TypeParamBindData = ctx.lookup_type_param (&v);
      if opt_tp.has_value () {
        let tp: TypeParamBindData = opt_tp.get_value ();
        let n: i64 = tp.bounds.size ();
        let i: i64 = 0;
        let matched: bool = false;
        for i < n && !matched {
          let b: IrType = tp.bounds.get i;
          if b.equals bound {
            matched <- true;
          }
          i <- i + 1;
        }
        if matched {
          return Optional::none [String] ();
        }
      }
    },
    _ => ()
  }

  let opt_impl: Optional TraitImplBindData = ctx.lookup_trait_impl (bound, self_type);
  if opt_impl.has_value () {
    return Optional::none [String] ();
  }

  let opt_alias: Optional String = lookup_mu_alias_name (ctx, self_type);
  if opt_alias.has_value () {
    let alias_type: IrType = IrType::new_name (opt_alias.get_value ());
    let opt_impl2: Optional TraitImplBindData = ctx.lookup_trait_impl (bound, &alias_type);
    if opt_impl2.has_value () {
      return Optional::none [String] ();
    }
  }

  let err: String = String::from_view "type ";
  let ss: String = self_type.to_string ();
  err.append (ss.view ());
  err.append " does not implement trait ";
  let bs: String = bound.to_string ();
  err.append (bs.view ());
  Optional::make_optional [String] err
}

pub fn satisfies_bounds(ctx: &Context, self_type: &IrType, bounds: &Vector IrType) -> Optional String {
  let n: i64 = bounds.size ();
  let i: i64 = 0;
  let err: Optional String = Optional::none [String] ();
  for i < n && !(err.has_value ()) {
    let b: IrType = bounds.get i;
    err <- satisfies_bound (ctx, self_type, &b);
    i <- i + 1;
  }
  err
}

type TypePair = struct {
  left: IrType,
  right: IrType
}

fn is_assumed(assumed: &Vector TypePair, left: &IrType, right: &IrType) -> bool {
  let n: i64 = assumed.size ();
  let i: i64 = 0;
  let found: bool = false;
  for i < n && !found {
    let pair: TypePair = assumed.get i;
    if pair.left.equals left && pair.right.equals right {
      found <- true;
    }
    i <- i + 1;
  }
  found
}

fn subtype_check_impl(
  ctx: &Context,
  left_in: &IrType,
  right_in: &IrType,
  assumed: &Vector TypePair
) -> Optional String {
  if left_in.equals right_in {
    return Optional::none [String] ();
  }

  let left: IrType = reduce_whnf (ctx, left_in);
  let right: IrType = reduce_whnf (ctx, right_in);

  if left.equals (&right) {
    return Optional::none [String] ();
  }

  if is_assumed (assumed, &left, &right) {
    return Optional::none [String] ();
  }

  match left.data {
    mu_t lm => {
      match right.data {
        mu_t _ => {
          assumed.push_back (struct { left = left, right = right });
          let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_type (&right);
          let new_ctx: Context = res.0;
          let tvar: TypeParam IrType = res.1;
          let right_body: IrType = res.2;
          let fresh_v: IrType = IrType::new_var tvar.var;
          let left_body: IrType = IrType::substitute_var (lm.body.get (), &(lm.var), &fresh_v);
          let err: Optional String = subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
          assumed.pop_back ();
          return err;
          ()
        },
        _ => {
          assumed.push_back (struct { left = left, right = right });
          let unfolded: IrType = unfold_mu_type (&left);
          let err: Optional String = subtype_check_impl (ctx, &unfolded, &right, assumed);
          assumed.pop_back ();
          return err;
          ()
        }
      }
    },
    _ => ()
  }

  match right.data {
    mu_t _ => {
      assumed.push_back (struct { left = left, right = right });
      let unfolded: IrType = unfold_mu_type (&right);
      let err: Optional String = subtype_check_impl (ctx, &left, &unfolded, assumed);
      assumed.pop_back ();
      return err;
      ()
    },
    _ => ()
  }

  match left.data {
    app_t la => match right.data {
      app_t ra => {
        let e1: Optional String = subtype_check_impl (ctx, la.fun.get (), ra.fun.get (), assumed);
        if e1.has_value () {
          let err: String = String::from_view "mismatch in function types: ";
          let e1s: String = e1.get_value ();
          err.append (e1s.view ());
          return Optional::make_optional [String] err;
        }
        let e2: Optional String = subtype_check_impl (ctx, la.arg.get (), ra.arg.get (), assumed);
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
    array_t la => match right.data {
      array_t ra => {
        let e1: Optional String = subtype_check_impl (ctx, la.elem.get (), ra.elem.get (), assumed);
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
    forall_t lf => match right.data {
      forall_t _ => {
        let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_forall_unique (&right);
        let new_ctx: Context = res.0;
        let tvar: TypeParam IrType = res.1;
        let right_body: IrType = res.2;
        let fresh_v: IrType = IrType::new_var tvar.var;

        let lbn: i64 = lf.param.bounds.size ();
        let rbn: i64 = tvar.bounds.size ();
        let bounds_ok: bool = true;
        let i: i64 = 0;
        for i < lbn && bounds_ok {
          let lb_raw: IrType = lf.param.bounds.get i;
          let lb: IrType = lb_raw.substitute_var (&(lf.param.var), &fresh_v);
          let found: bool = false;
          let j: i64 = 0;
          for j < rbn && !found {
            let rb: IrType = tvar.bounds.get j;
            if lb.equals (&rb) {
              found <- true;
            }
            j <- j + 1;
          }
          if !found {
            bounds_ok <- false;
          }
          i <- i + 1;
        }
        if !bounds_ok {
          return Optional::make_optional [String] (String::from_view "bounds mismatch: right bounds do not satisfy left bounds");
        }

        let left_body: IrType = IrType::substitute_var (lf.body.get (), &(lf.param.var), &fresh_v);
        return subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
        ()
      },
      _ => ()
    },
    lambda_t ll => match right.data {
      lambda_t _ => {
        let res: (Context, TypeParam IrType, IrType) = ctx.add_fresh_type (&right);
        let new_ctx: Context = res.0;
        let tvar: TypeParam IrType = res.1;
        let right_body: IrType = res.2;
        let fresh_v: IrType = IrType::new_var tvar.var;
        let left_body: IrType = IrType::substitute_var (ll.body.get (), &(ll.var), &fresh_v);
        return subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
        ()
      },
      _ => ()
    },
    fun_t lf => match right.data {
      fun_t rf => {
        let e1: Optional String = subtype_check_impl (ctx, rf.arg.get (), lf.arg.get (), assumed);
        if e1.has_value () { return e1; }
        return subtype_check_impl (ctx, lf.ret.get (), rf.ret.get (), assumed);
        ()
      },
      _ => ()
    },
    struct_t lf => match right.data {
      struct_t rf => {
        let ln: i64 = lf.size ();
        let rn: i64 = rf.size ();
        if ln != rn {
          let err: String = String::from_view "expected ";
          let ls: String = i64_to_string ln;
          err.append (ls.view ());
          err.append " fields; got ";
          let rs: String = i64_to_string rn;
          err.append (rs.view ());
          return Optional::make_optional [String] err;
        }
        let i: i64 = 0;
        let err: Optional String = Optional::none [String] ();
        for i < ln && !(err.has_value ()) {
          let a: NamedType IrType = lf.get i;
          let b: NamedType IrType = rf.get i;
          if a.id != b.id {
            let msg: String = String::from_view "field name mismatch: ";
            msg.append (a.id.view ());
            msg.append " != ";
            msg.append (b.id.view ());
            err <- Optional::make_optional [String] msg;
          } else {
            err <- subtype_check_impl (ctx, a.typ.get (), b.typ.get (), assumed);
          }
          i <- i + 1;
        }
        return err;
        ()
      },
      _ => ()
    },
    tuple_t le => match right.data {
      tuple_t re => {
        let ln: i64 = le.size ();
        let rn: i64 = re.size ();
        if ln != rn {
          let err: String = String::from_view "expected ";
          let ls: String = i64_to_string ln;
          err.append (ls.view ());
          err.append " elements; got ";
          let rs: String = i64_to_string rn;
          err.append (rs.view ());
          return Optional::make_optional [String] err;
        }
        let i: i64 = 0;
        let err: Optional String = Optional::none [String] ();
        for i < ln && !(err.has_value ()) {
          let a: IrType = le.get i;
          let b: IrType = re.get i;
          err <- subtype_check_impl (ctx, &a, &b, assumed);
          i <- i + 1;
        }
        return err;
        ()
      },
      _ => ()
    },
    variant_t lt => match right.data {
      variant_t rt => {
        let ln: i64 = lt.size ();
        let rn: i64 = rt.size ();
        if ln != rn {
          let err: String = String::from_view "expected ";
          let ls: String = i64_to_string ln;
          err.append (ls.view ());
          err.append " tags; got ";
          let rs: String = i64_to_string rn;
          err.append (rs.view ());
          return Optional::make_optional [String] err;
        }
        let i: i64 = 0;
        let err: Optional String = Optional::none [String] ();
        for i < ln && !(err.has_value ()) {
          let a: NamedType IrType = lt.get i;
          let b: NamedType IrType = rt.get i;
          if a.id != b.id {
            let msg: String = String::from_view "tag name mismatch: ";
            msg.append (a.id.view ());
            msg.append " != ";
            msg.append (b.id.view ());
            err <- Optional::make_optional [String] msg;
          } else {
            err <- subtype_check_impl (ctx, a.typ.get (), b.typ.get (), assumed);
          }
          i <- i + 1;
        }
        return err;
        ()
      },
      _ => ()
    },
    var_t lv => match right.data {
      var_t rv => {
        if lv == rv { return Optional::none [String] (); }
      },
      _ => ()
    },
    name_t ln => match right.data {
      name_t rn => {
        if ln == rn && ctx.contains_const (&ln) {
          return Optional::none [String] ();
        }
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

pub fn subtype(ctx: &Context, left: &IrType, right: &IrType) -> Optional String {
  let e1: Optional String = is_wellformed_type (ctx, left);
  if e1.has_value () { return e1; }
  let e2: Optional String = is_wellformed_type (ctx, right);
  if e2.has_value () { return e2; }
  let assumed: Vector TypePair = Vector::mk [TypePair] ();
  let err: Optional String = subtype_check_impl (ctx, left, right, &assumed);
  if err.has_value () {
    let msg: String = err.get_value ();
    msg.append "\n  subtyping ";
    let ls: String = left.to_string ();
    msg.append (ls.view ());
    msg.append " and ";
    let rs: String = right.to_string ();
    msg.append (rs.view ());
    return Optional::make_optional [String] msg;
  }
  Optional::none [String] ()
}
