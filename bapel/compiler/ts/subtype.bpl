implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}


scope ['m: Region, 'r: Region] {
pub fn lookup_mu_alias_name(ctx: &Context 'm 'r, mu_type: &IrType 'm) -> Optional (String 'm) {
  match mu_type.data {
    mu_t _ => {
      let mu_v = ctx.mu_aliases;
      let empty_vars = Set::mk ['r, String 'm] ctx.reg;
      let idx = mu_v.size () - 1;
      for idx >= 0 {
        let ad = mu_v.get idx;
        let empty_subs = Map::mk ['r, String 'm, IrType 'm] ctx.reg;
        if ts_match_type ['m, 'r] (ctx.mod_reg, &(ad.typ), mu_type, &empty_vars, &empty_subs) {
          return Optional::make_optional [String 'm] ad.name;
        }
        idx <- idx - 1;
      }
      Optional::none [String 'm] ()
    },
    _ => Optional::none [String 'm] ()
  }
}

pub fn satisfies_bound(ctx: &Context 'm 'r, self_type: &IrType 'm, bound: &IrType 'm) -> Optional (String 'r) {
  match self_type.data {
    var_t v => {
      let opt_tp = ctx.lookup_type_param (&v);
      if opt_tp.has_value () {
        let tp = opt_tp.get_value ();
        let n = tp.bounds.size ();
        let i = 0;
        let matched = false;
        for i < n && !matched {
          let b = tp.bounds.get i;
          if b.equals bound {
            matched <- true;
          }
          i <- i + 1;
        }
        if matched {
          return Optional::none [String 'r] ();
        }
      }
    },
    _ => ()
  }

  let opt_impl = ctx.lookup_trait_impl (bound, self_type);
  if opt_impl.has_value () {
    return Optional::none [String 'r] ();
  }

  let opt_alias = lookup_mu_alias_name (ctx, self_type);
  if opt_alias.has_value () {
    let alias_type = IrType::new_name (opt_alias.get_value ());
    let opt_impl2 = ctx.lookup_trait_impl (bound, &alias_type);
    if opt_impl2.has_value () {
      return Optional::none [String 'r] ();
    }
  }

  let err = StringBuilder::mk ctx.reg;
  err.append "type ";
  ir_type_write ['m, 'r] (&err, self_type);
  err.append " does not implement trait ";
  ir_type_write ['m, 'r] (&err, bound);
  Optional::make_optional [String 'r] (err.freeze ())
}

pub fn satisfies_bounds(ctx: &Context 'm 'r, self_type: &IrType 'm, bounds: &Vec 'm (IrType 'm)) -> Optional (String 'r) {
  let n = bounds.size ();
  let i = 0;
  let err = Optional::none [String 'r] ();
  for i < n && !(err.has_value ()) {
    let b = bounds.get i;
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
  let n = assumed.size ();
  let i = 0;
  let found = false;
  for i < n && !found {
    let pair = assumed.get i;
    if pair.left.equals left && pair.right.equals right {
      found <- true;
    }
    i <- i + 1;
  }
  found
}

fn extract_region_ptr ['m: Region](t: &IrType 'm) -> (i64, StringView, IrType 'm) {
  let empty = "";
  let unit_t = IrType::new_unit ();
  match t.data {
    app_t outer => {
      let inner = outer.fun.as_raw ();
      let elem = *(outer.arg.as_raw ());
      // Single-arg region type: String 'r
      match inner.data {
        name_t cn => {
          if cn.view () == "String" {
            let reg_name = match elem.data {
              name_t rn => rn.view (),
              var_t rv => rv.view (),
              _ => empty
            };
            if reg_name != "" {
              return (5, reg_name, unit_t);
            }
          }
          (0, empty, unit_t)
        },
        app_t inner_app => {
          let ctor = inner_app.fun.as_raw ();
          let reg = inner_app.arg.as_raw ();
          let kind_id = match ctor.data {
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
          let reg_name = match reg.data {
            name_t rn => rn.view (),
            var_t rv => rv.view (),
            _ => empty
          };
          if reg_name == "" { return (0, empty, unit_t); }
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
) -> Result () (String 'r) {
  if left_in.equals right_in {
    return Result::ok [(), String 'r] ();
  }

  let left = reduce_whnf (ctx, left_in);
  let right = reduce_whnf (ctx, right_in);

  if left.equals (&right) {
    return Result::ok [(), String 'r] ();
  }

  if is_assumed (assumed, &left, &right) {
    return Result::ok [(), String 'r] ();
  }

  match left.data {
    mu_t lm => {
      match right.data {
        mu_t _ => {
          assumed.push (struct { left = left, right = right });
          let res = ctx.add_fresh_type (&right);
          let new_ctx = res.0;
          let tvar = res.1;
          let right_body = res.2;
          let fresh_v = IrType::new_var tvar.var;
          let left_body = IrType::substitute_var (lm.body.as_raw (), ctx.mod_reg, lm.var.view (), &fresh_v);
          let r = subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
          assumed.pop_back ();
          return r;
        },
        _ => {
          assumed.push (struct { left = left, right = right });
          let unfolded = unfold_mu_type (ctx.mod_reg, &left);
          let r = subtype_check_impl (ctx, &unfolded, &right, assumed);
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
      let unfolded = unfold_mu_type (ctx.mod_reg, &right);
      let r = subtype_check_impl (ctx, &left, &unfolded, assumed);
      assumed.pop_back ();
      return r;
    },
    _ => ()
  }

  // Region-indexed subtyping (left <: right, i.e., left is actual/subtype, right is expected/supertype):
  // - RegionPtr r T (1) / Slice r T (3) / String r (5): covariant in r (outlives) and T
  // - RegionMutPtr r T (2) downgrades to RegionPtr r T (1); MutSlice r T (4) downgrades to Slice r T (3)
  // - RegionMutPtr r T (2) and MutSlice r T (4) are invariant in r and T
  let lp = extract_region_ptr (&left);
  let rp = extract_region_ptr (&right);
  if lp.0 != 0 && rp.0 != 0 {
    let same_family =
      (lp.0 <= 2 && rp.0 <= 2) ||
      ((lp.0 == 3 || lp.0 == 4) && (rp.0 == 3 || rp.0 == 4)) ||
      (lp.0 == 5 && rp.0 == 5);
    if same_family {
      if rp.0 == 1 || rp.0 == 3 || rp.0 == 5 {
        // Expected read-only (RegionPtr / Slice / String).
        let lr = String::from_view (ctx.mod_reg, lp.1);
        let rr = String::from_view (ctx.mod_reg, rp.1);
        if !(ctx.region_outlives (&lr, &rr)) {
          let msg = StringBuilder::mk ctx.reg;
          msg.append "region ";
          msg.append lp.1;
          msg.append " does not outlive region ";
          msg.append rp.1;
          return Result::err [(), String 'r] (msg.freeze ());
        }
        if rp.0 == 5 {
          return Result::ok [(), String 'r] ();
        }
        return subtype_check_impl (ctx, &(lp.2), &(rp.2), assumed);
      } else {
        // Expected mutable (RegionMutPtr / MutSlice): invariant in region and element.
        if lp.0 != rp.0 {
          return Result::err [(), String 'r] (String::from_view (ctx.reg, "cannot convert read-only region pointer/slice to mutable"));
        }
        if lp.1 != rp.1 {
          let msg = StringBuilder::mk ctx.reg;
          msg.append "mutable region pointer/slice is invariant: expected region ";
          msg.append rp.1;
          msg.append ", got ";
          msg.append lp.1;
          return Result::err [(), String 'r] (msg.freeze ());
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
            let err = StringBuilder::mk ctx.reg;
            err.append "mismatch in function types: ";
            err.append (e1s.view ());
            return Result::err [(), String 'r] (err.freeze ());
          }
        }
        match subtype_check_impl (ctx, la.arg.as_raw (), ra.arg.as_raw (), assumed) {
          ok _ => (),
          err e2s => {
            let err = StringBuilder::mk ctx.reg;
            err.append "mismatch in argument types: ";
            err.append (e2s.view ());
            return Result::err [(), String 'r] (err.freeze ());
          }
        }
        return Result::ok [(), String 'r] ();
      },
      _ => ()
    },
    array_t la => match right.data {
      array_t ra => {
        match subtype_check_impl (ctx, la.elem.as_raw (), ra.elem.as_raw (), assumed) {
          ok _ => (),
          err e1s => {
            let err = StringBuilder::mk ctx.reg;
            err.append "mismatch in array element types: ";
            err.append (e1s.view ());
            return Result::err [(), String 'r] (err.freeze ());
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
          return Result::err [(), String 'r] (err.freeze ());
        }
        return Result::ok [(), String 'r] ();
      },
      _ => ()
    },
    forall_t lf => match right.data {
      forall_t _ => {
        let res = ctx.add_fresh_forall_unique (&right);
        let new_ctx = res.0;
        let tvar = res.1;
        let right_body = res.2;
        let fresh_v = IrType::new_var tvar.var;

        let lbn = lf.param.bounds.size ();
        let rbn = tvar.bounds.size ();
        let bounds_ok = true;
        let i = 0;
        for i < lbn && bounds_ok {
          let lb_raw: IrType 'm = lf.param.bounds.get i;
          let lb = lb_raw.substitute_var (ctx.mod_reg, lf.param.var.view (), &fresh_v);
          let found = false;
          let j = 0;
          for j < rbn && !found {
            let rb = tvar.bounds.get j;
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
          return Result::err [(), String 'r] (String::from_view (ctx.reg, "bounds mismatch: right bounds do not satisfy left bounds"));
        }

        let left_body = IrType::substitute_var (lf.body.as_raw (), ctx.mod_reg, lf.param.var.view (), &fresh_v);
        return subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
      },
      _ => ()
    },
    lambda_t ll => match right.data {
      lambda_t _ => {
        let res = ctx.add_fresh_type (&right);
        let new_ctx = res.0;
        let tvar = res.1;
        let right_body = res.2;
        let fresh_v = IrType::new_var tvar.var;
        let left_body = IrType::substitute_var (ll.body.as_raw (), ctx.mod_reg, ll.var.view (), &fresh_v);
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
        let ln = lf.size ();
        let rn = rf.size ();
        if ln != rn {
          let err = StringBuilder::mk ctx.reg;
          err.append "expected ";
          let ls = i64_to_string ln;
          err.append (ls.view ());
          err.append " fields; got ";
          let rs = i64_to_string rn;
          err.append (rs.view ());
          return Result::err [(), String 'r] (err.freeze ());
        }
        let i = 0;
        for i < ln {
          let a = lf.get i;
          let b = rf.get i;
          if a.id != b.id {
            let msg = StringBuilder::mk ctx.reg;
            msg.append "field name mismatch: ";
            msg.append (a.id.view ());
            msg.append " != ";
            msg.append (b.id.view ());
            return Result::err [(), String 'r] (msg.freeze ());
          }
          subtype_check_impl (ctx, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
          i <- i + 1;
        }
        return Result::ok [(), String 'r] ();
      },
      _ => ()
    },
    tuple_t le => match right.data {
      tuple_t re => {
        let ln = le.size ();
        let rn = re.size ();
        if ln != rn {
          let err = StringBuilder::mk ctx.reg;
          err.append "expected ";
          let ls = i64_to_string ln;
          err.append (ls.view ());
          err.append " elements; got ";
          let rs = i64_to_string rn;
          err.append (rs.view ());
          return Result::err [(), String 'r] (err.freeze ());
        }
        let i = 0;
        for i < ln {
          let a = le.get i;
          let b = re.get i;
          subtype_check_impl (ctx, &a, &b, assumed)?;
          i <- i + 1;
        }
        return Result::ok [(), String 'r] ();
      },
      _ => ()
    },
    variant_t lt => match right.data {
      variant_t rt => {
        let ln = lt.size ();
        let rn = rt.size ();
        if ln != rn {
          let err = StringBuilder::mk ctx.reg;
          err.append "expected ";
          let ls = i64_to_string ln;
          err.append (ls.view ());
          err.append " tags; got ";
          let rs = i64_to_string rn;
          err.append (rs.view ());
          return Result::err [(), String 'r] (err.freeze ());
        }
        let i = 0;
        for i < ln {
          let a = lt.get i;
          let b = rt.get i;
          if a.id != b.id {
            let msg = StringBuilder::mk ctx.reg;
            msg.append "tag name mismatch: ";
            msg.append (a.id.view ());
            msg.append " != ";
            msg.append (b.id.view ());
            return Result::err [(), String 'r] (msg.freeze ());
          }
          subtype_check_impl (ctx, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
          i <- i + 1;
        }
        return Result::ok [(), String 'r] ();
      },
      _ => ()
    },
    var_t lv => match right.data {
      var_t rv => {
        if lv == rv { return Result::ok [(), String 'r] (); }
      },
      _ => ()
    },
    name_t ln => match right.data {
      name_t rn => {
        if ln == rn && ctx.contains_const (&ln) {
          return Result::ok [(), String 'r] ();
        }
      },
      _ => ()
    },
    _ => ()
  }

  let err = StringBuilder::mk ctx.reg;
  err.append "expected type ";
  ir_type_write ['m, 'r] (&err, &left);
  err.append "; got ";
  ir_type_write ['m, 'r] (&err, &right);
  Result::err [(), String 'r] (err.freeze ())
}

fn subtype_res(ctx: &Context 'm 'r, left: &IrType 'm, right: &IrType 'm) -> Result () (String 'r) {
  is_wellformed_type_res (ctx, left)?;
  is_wellformed_type_res (ctx, right)?;
  let assumed = Vec::mk ['r, TypePair 'm] ctx.reg;
  match subtype_check_impl (ctx, left, right, &assumed) {
    ok _ => Result::ok [(), String 'r] (),
    err msg => {
      let err = StringBuilder::mk ctx.reg;
      err.append (msg.view ());
      err.append "\n  subtyping ";
      ir_type_write ['m, 'r] (&err, left);
      err.append " and ";
      ir_type_write ['m, 'r] (&err, right);
      Result::err [(), String 'r] (err.freeze ())
    }
  }
}

pub fn subtype(ctx: &Context 'm 'r, left: &IrType 'm, right: &IrType 'm) -> Optional stl::string {
  match subtype_res (ctx, left, right) {
    ok _ => Optional::none [stl::string] (),
    err msg => Optional::make_optional [stl::string] (stl::string::from_view (msg.view ()))
  }
}
}
