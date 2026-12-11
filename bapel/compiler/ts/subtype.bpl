implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


scope ['m: Region, 'r: Region] {
pub fn lookup_mu_alias_name(ctx: &Context 'm 'r, mu_type: &IrType 'm) -> Optional stl::string {
  match mu_type.data {
    mu_t _ => {
      let mu_v: Vec 'r (AliasBindData 'm) = ctx.mu_aliases;
      let empty_vars: Set 'r stl::string = Set::mk ['r, stl::string] ctx.reg;
      let idx: i64 = mu_v.size () - 1;
      for idx >= 0 {
        let ad: AliasBindData 'm = mu_v.get idx;
        let empty_subs: Map 'r stl::string (IrType 'm) = Map::mk ['r, stl::string, IrType 'm] ctx.reg;
        if ts_match_type ['m, 'r] (ctx.mod_reg, &(ad.typ), mu_type, &empty_vars, &empty_subs) {
          return Optional::make_optional [stl::string] ad.name;
        }
        idx <- idx - 1;
      }
      Optional::none [stl::string] ()
    },
    _ => Optional::none [stl::string] ()
  }
}

pub fn satisfies_bound(ctx: &Context 'm 'r, self_type: &IrType 'm, bound: &IrType 'm) -> Optional stl::string {
  match self_type.data {
    var_t v => {
      let vs: stl::string = stl::string::from_view (v.view ());
      let opt_tp: Optional (TypeParamBindData 'm) = ctx.lookup_type_param (&vs);
      if opt_tp.has_value () {
        let tp: TypeParamBindData 'm = opt_tp.get_value ();
        let n: i64 = tp.bounds.size ();
        let i: i64 = 0;
        let matched: bool = false;
        for i < n && !matched {
          let b: IrType 'm = tp.bounds.get i;
          if b.equals bound {
            matched <- true;
          }
          i <- i + 1;
        }
        if matched {
          return Optional::none [stl::string] ();
        }
      }
    },
    _ => ()
  }

  let opt_impl: Optional (TraitImplBindData 'm) = ctx.lookup_trait_impl (bound, self_type);
  if opt_impl.has_value () {
    return Optional::none [stl::string] ();
  }

  let opt_alias: Optional stl::string = lookup_mu_alias_name (ctx, self_type);
  if opt_alias.has_value () {
    let aname: stl::string = opt_alias.get_value ();
    let alias_type: IrType 'm = IrType::new_name (String::from_view (ctx.mod_reg, aname.view ()));
    let opt_impl2: Optional (TraitImplBindData 'm) = ctx.lookup_trait_impl (bound, &alias_type);
    if opt_impl2.has_value () {
      return Optional::none [stl::string] ();
    }
  }

  let err: stl::string = stl::string::from_view "type ";
  let ss: stl::string = self_type.to_string ();
  err.append (ss.view ());
  err.append " does not implement trait ";
  let bs: stl::string = bound.to_string ();
  err.append (bs.view ());
  Optional::make_optional [stl::string] err
}

pub fn satisfies_bounds(ctx: &Context 'm 'r, self_type: &IrType 'm, bounds: &Vec 'm (IrType 'm)) -> Optional stl::string {
  let n: i64 = bounds.size ();
  let i: i64 = 0;
  let err: Optional stl::string = Optional::none [stl::string] ();
  for i < n && !(err.has_value ()) {
    let b: IrType 'm = bounds.get i;
    err <- satisfies_bound (ctx, self_type, &b);
    i <- i + 1;
  }
  err
}

}

type TypePair ['m: Region] = struct {
  left: IrType 'm,
  right: IrType 'm
}

fn is_assumed ['m: Region, 'r: Region](assumed: &Vec 'r (TypePair 'm), left: &IrType 'm, right: &IrType 'm) -> bool {
  let n: i64 = assumed.size ();
  let i: i64 = 0;
  let found: bool = false;
  for i < n && !found {
    let pair: TypePair 'm = assumed.get i;
    if pair.left.equals left && pair.right.equals right {
      found <- true;
    }
    i <- i + 1;
  }
  found
}

fn extract_region_ptr ['m: Region](t: &IrType 'm) -> (i64, stl::string, IrType 'm) {
  let empty: stl::string = stl::string::from_view "";
  let unit_t: IrType 'm = IrType::new_unit ();
  match t.data {
    app_t outer => {
      let inner: &IrType 'm = outer.fun.as_raw ();
      let elem: IrType 'm = *(outer.arg.as_raw ());
      // Single-arg region type: String 'r
      match inner.data {
        name_t cn => {
          if cn.view () == "String" {
            let reg_name: stl::string = match elem.data {
              name_t rn => stl::string::from_view (rn.view ()),
              var_t rv => stl::string::from_view (rv.view ()),
              _ => empty
            };
            if !(reg_name.empty ()) {
              return (5, reg_name, unit_t);
            }
          }
          (0, empty, unit_t)
        },
        app_t inner_app => {
          let ctor: &IrType 'm = inner_app.fun.as_raw ();
          let reg: &IrType 'm = inner_app.arg.as_raw ();
          let kind_id: i64 = match ctor.data {
            name_t cn => {
              if cn.view () == "RegionPtr" { 1 }
              else if cn.view () == "RegionMutPtr" { 2 }
              else if cn.view () == "Slice" { 3 }
              else if cn.view () == "MutSlice" { 4 }
              else { 0 }
            },
            _ => 0
          };
          if kind_id == 0 { return (0, empty, unit_t); }
          let reg_name: stl::string = match reg.data {
            name_t rn => stl::string::from_view (rn.view ()),
            var_t rv => stl::string::from_view (rv.view ()),
            _ => empty
          };
          if reg_name.empty () { return (0, empty, unit_t); }
          (kind_id, reg_name, elem)
        },
        _ => (0, empty, unit_t)
      }
    },
    _ => (0, empty, unit_t)
  }
}

scope ['m: Region, 'r: Region] {
fn subtype_check_impl(
  ctx: &Context 'm 'r,
  left_in: &IrType 'm,
  right_in: &IrType 'm,
  assumed: &Vec 'r (TypePair 'm)
) -> Result () stl::string {
  if left_in.equals right_in {
    return Result::ok [(), stl::string] ();
  }

  let left: IrType 'm = reduce_whnf (ctx, left_in);
  let right: IrType 'm = reduce_whnf (ctx, right_in);

  if left.equals (&right) {
    return Result::ok [(), stl::string] ();
  }

  if is_assumed (assumed, &left, &right) {
    return Result::ok [(), stl::string] ();
  }

  match left.data {
    mu_t lm => {
      match right.data {
        mu_t _ => {
          assumed.push (struct { left = left, right = right });
          let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type (&right);
          let new_ctx: Context 'm 'r = res.0;
          let tvar: TypeParam 'm (IrType 'm) = res.1;
          let right_body: IrType 'm = res.2;
          let fresh_v: IrType 'm = IrType::new_var tvar.var;
          let lmv: stl::string = stl::string::from_view (lm.var.view ());
          let left_body: IrType 'm = IrType::substitute_var (lm.body.as_raw (), ctx.mod_reg, &lmv, &fresh_v);
          let r: Result () stl::string = subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
          assumed.pop_back ();
          return r;
        },
        _ => {
          assumed.push (struct { left = left, right = right });
          let unfolded: IrType 'm = unfold_mu_type (ctx.mod_reg, &left);
          let r: Result () stl::string = subtype_check_impl (ctx, &unfolded, &right, assumed);
          assumed.pop_back ();
          return r;
        }
      }
    },
    _ => ()
  }

  match right.data {
    mu_t _ => {
      assumed.push (struct { left = left, right = right });
      let unfolded: IrType 'm = unfold_mu_type (ctx.mod_reg, &right);
      let r: Result () stl::string = subtype_check_impl (ctx, &left, &unfolded, assumed);
      assumed.pop_back ();
      return r;
    },
    _ => ()
  }

  // Region-indexed subtyping (left <: right, i.e., left is actual/subtype, right is expected/supertype):
  // - RegionPtr r T (1) / Slice r T (3) / String r (5): covariant in r (outlives) and T
  // - RegionMutPtr r T (2) downgrades to RegionPtr r T (1); MutSlice r T (4) downgrades to Slice r T (3)
  // - RegionMutPtr r T (2) and MutSlice r T (4) are invariant in r and T
  let lp: (i64, stl::string, IrType 'm) = extract_region_ptr (&left);
  let rp: (i64, stl::string, IrType 'm) = extract_region_ptr (&right);
  if lp.0 != 0 && rp.0 != 0 {
    let same_family: bool =
      (lp.0 <= 2 && rp.0 <= 2) ||
      ((lp.0 == 3 || lp.0 == 4) && (rp.0 == 3 || rp.0 == 4)) ||
      (lp.0 == 5 && rp.0 == 5);
    if same_family {
      if rp.0 == 1 || rp.0 == 3 || rp.0 == 5 {
        // Expected read-only (RegionPtr / Slice / String).
        if !(ctx.region_outlives (&(lp.1), &(rp.1))) {
          let msg: stl::string = stl::string::from_view "region ";
          msg.append (lp.1.view ());
          msg.append " does not outlive region ";
          msg.append (rp.1.view ());
          return Result::err [(), stl::string] msg;
        }
        if rp.0 == 5 {
          return Result::ok [(), stl::string] ();
        }
        return subtype_check_impl (ctx, &(lp.2), &(rp.2), assumed);
      } else {
        // Expected mutable (RegionMutPtr / MutSlice): invariant in region and element.
        if lp.0 != rp.0 {
          return Result::err [(), stl::string] (stl::string::from_view "cannot convert read-only region pointer/slice to mutable");
        }
        if lp.1 != rp.1 {
          let msg: stl::string = stl::string::from_view "mutable region pointer/slice is invariant: expected region ";
          msg.append (rp.1.view ());
          msg.append ", got ";
          msg.append (lp.1.view ());
          return Result::err [(), stl::string] msg;
        }
        subtype_check_impl (ctx, &(lp.2), &(rp.2), assumed)?;
        return subtype_check_impl (ctx, &(rp.2), &(lp.2), assumed);
      }
    }
  }

  match left.data {
    app_t la => match right.data {
      app_t ra => {
        match subtype_check_impl (ctx, la.fun.as_raw (), ra.fun.as_raw (), assumed) {
          ok _ => (),
          err e1s => {
            let err: stl::string = stl::string::from_view "mismatch in function types: ";
            err.append (e1s.view ());
            return Result::err [(), stl::string] err;
          }
        }
        match subtype_check_impl (ctx, la.arg.as_raw (), ra.arg.as_raw (), assumed) {
          ok _ => (),
          err e2s => {
            let err: stl::string = stl::string::from_view "mismatch in argument types: ";
            err.append (e2s.view ());
            return Result::err [(), stl::string] err;
          }
        }
        return Result::ok [(), stl::string] ();
      },
      _ => ()
    },
    array_t la => match right.data {
      array_t ra => {
        match subtype_check_impl (ctx, la.elem.as_raw (), ra.elem.as_raw (), assumed) {
          ok _ => (),
          err e1s => {
            let err: stl::string = stl::string::from_view "mismatch in array element types: ";
            err.append (e1s.view ());
            return Result::err [(), stl::string] err;
          }
        }
        if la.size != ra.size {
          let err: stl::string = stl::string::from_view "expected array with ";
          let ls: stl::string = i64_to_string la.size;
          err.append (ls.view ());
          err.append " elements; got ";
          let rs: stl::string = i64_to_string ra.size;
          err.append (rs.view ());
          err.append " elements";
          return Result::err [(), stl::string] err;
        }
        return Result::ok [(), stl::string] ();
      },
      _ => ()
    },
    forall_t lf => match right.data {
      forall_t _ => {
        let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_forall_unique (&right);
        let new_ctx: Context 'm 'r = res.0;
        let tvar: TypeParam 'm (IrType 'm) = res.1;
        let right_body: IrType 'm = res.2;
        let fresh_v: IrType 'm = IrType::new_var tvar.var;

        let lbn: i64 = lf.param.bounds.size ();
        let rbn: i64 = tvar.bounds.size ();
        let bounds_ok: bool = true;
        let i: i64 = 0;
        for i < lbn && bounds_ok {
          let lb_raw: IrType 'm = lf.param.bounds.get i;
          let lfv: stl::string = stl::string::from_view (lf.param.var.view ());
          let lb: IrType 'm = lb_raw.substitute_var (ctx.mod_reg, &lfv, &fresh_v);
          let found: bool = false;
          let j: i64 = 0;
          for j < rbn && !found {
            let rb: IrType 'm = tvar.bounds.get j;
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
          return Result::err [(), stl::string] (stl::string::from_view "bounds mismatch: right bounds do not satisfy left bounds");
        }

        let lfv: stl::string = stl::string::from_view (lf.param.var.view ());
        let left_body: IrType 'm = IrType::substitute_var (lf.body.as_raw (), ctx.mod_reg, &lfv, &fresh_v);
        return subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
      },
      _ => ()
    },
    lambda_t ll => match right.data {
      lambda_t _ => {
        let res: (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) = ctx.add_fresh_type (&right);
        let new_ctx: Context 'm 'r = res.0;
        let tvar: TypeParam 'm (IrType 'm) = res.1;
        let right_body: IrType 'm = res.2;
        let fresh_v: IrType 'm = IrType::new_var tvar.var;
        let llv: stl::string = stl::string::from_view (ll.var.view ());
        let left_body: IrType 'm = IrType::substitute_var (ll.body.as_raw (), ctx.mod_reg, &llv, &fresh_v);
        return subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
      },
      _ => ()
    },
    fun_t lf => match right.data {
      fun_t rf => {
        subtype_check_impl (ctx, rf.arg.as_raw (), lf.arg.as_raw (), assumed)?;
        return subtype_check_impl (ctx, lf.ret.as_raw (), rf.ret.as_raw (), assumed);
      },
      _ => ()
    },
    struct_t lf => match right.data {
      struct_t rf => {
        let ln: i64 = lf.size ();
        let rn: i64 = rf.size ();
        if ln != rn {
          let err: stl::string = stl::string::from_view "expected ";
          let ls: stl::string = i64_to_string ln;
          err.append (ls.view ());
          err.append " fields; got ";
          let rs: stl::string = i64_to_string rn;
          err.append (rs.view ());
          return Result::err [(), stl::string] err;
        }
        let i: i64 = 0;
        for i < ln {
          let a: NamedType 'm (IrType 'm) = lf.get i;
          let b: NamedType 'm (IrType 'm) = rf.get i;
          if a.id != b.id {
            let msg: stl::string = stl::string::from_view "field name mismatch: ";
            msg.append (a.id.view ());
            msg.append " != ";
            msg.append (b.id.view ());
            return Result::err [(), stl::string] msg;
          }
          subtype_check_impl (ctx, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
          i <- i + 1;
        }
        return Result::ok [(), stl::string] ();
      },
      _ => ()
    },
    tuple_t le => match right.data {
      tuple_t re => {
        let ln: i64 = le.size ();
        let rn: i64 = re.size ();
        if ln != rn {
          let err: stl::string = stl::string::from_view "expected ";
          let ls: stl::string = i64_to_string ln;
          err.append (ls.view ());
          err.append " elements; got ";
          let rs: stl::string = i64_to_string rn;
          err.append (rs.view ());
          return Result::err [(), stl::string] err;
        }
        let i: i64 = 0;
        for i < ln {
          let a: IrType 'm = le.get i;
          let b: IrType 'm = re.get i;
          subtype_check_impl (ctx, &a, &b, assumed)?;
          i <- i + 1;
        }
        return Result::ok [(), stl::string] ();
      },
      _ => ()
    },
    variant_t lt => match right.data {
      variant_t rt => {
        let ln: i64 = lt.size ();
        let rn: i64 = rt.size ();
        if ln != rn {
          let err: stl::string = stl::string::from_view "expected ";
          let ls: stl::string = i64_to_string ln;
          err.append (ls.view ());
          err.append " tags; got ";
          let rs: stl::string = i64_to_string rn;
          err.append (rs.view ());
          return Result::err [(), stl::string] err;
        }
        let i: i64 = 0;
        for i < ln {
          let a: NamedType 'm (IrType 'm) = lt.get i;
          let b: NamedType 'm (IrType 'm) = rt.get i;
          if a.id != b.id {
            let msg: stl::string = stl::string::from_view "tag name mismatch: ";
            msg.append (a.id.view ());
            msg.append " != ";
            msg.append (b.id.view ());
            return Result::err [(), stl::string] msg;
          }
          subtype_check_impl (ctx, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
          i <- i + 1;
        }
        return Result::ok [(), stl::string] ();
      },
      _ => ()
    },
    var_t lv => match right.data {
      var_t rv => {
        if lv == rv { return Result::ok [(), stl::string] (); }
      },
      _ => ()
    },
    name_t ln => match right.data {
      name_t rn => {
        let lns: stl::string = stl::string::from_view (ln.view ());
        if ln == rn && ctx.contains_const (&lns) {
          return Result::ok [(), stl::string] ();
        }
      },
      _ => ()
    },
    _ => ()
  }

  let err: stl::string = stl::string::from_view "expected type ";
  let ls: stl::string = left.to_string ();
  err.append (ls.view ());
  err.append "; got ";
  let rs: stl::string = right.to_string ();
  err.append (rs.view ());
  Result::err [(), stl::string] err
}

fn subtype_res(ctx: &Context 'm 'r, left: &IrType 'm, right: &IrType 'm) -> Result () stl::string {
  let e1: Optional stl::string = is_wellformed_type (ctx, left);
  if e1.has_value () { return Result::err [(), stl::string] (e1.get_value ()); }
  let e2: Optional stl::string = is_wellformed_type (ctx, right);
  if e2.has_value () { return Result::err [(), stl::string] (e2.get_value ()); }
  let assumed: Vec 'r (TypePair 'm) = Vec::mk ['r, TypePair 'm] ctx.reg;
  match subtype_check_impl (ctx, left, right, &assumed) {
    ok _ => Result::ok [(), stl::string] (),
    err msg => {
      msg.append "\n  subtyping ";
      let ls: stl::string = left.to_string ();
      msg.append (ls.view ());
      msg.append " and ";
      let rs: stl::string = right.to_string ();
      msg.append (rs.view ());
      Result::err [(), stl::string] msg
    }
  }
}

pub fn subtype(ctx: &Context 'm 'r, left: &IrType 'm, right: &IrType 'm) -> Optional stl::string {
  match subtype_res (ctx, left, right) {
    ok _ => Optional::none [stl::string] (),
    err msg => Optional::make_optional [stl::string] msg
  }
}
}
