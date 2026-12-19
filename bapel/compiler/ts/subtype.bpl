implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}


scope ['m: Region, 'r: Region] {
pub fn satisfies_bound(ctx: &Context 'm 'r, self_type: &IrType 'm, bound: &IrType 'm) -> Optional (String 'r) {
  match self_type.data {
    var_t v => {
      match ctx.lookup_type_param (&v) {
        some tp => {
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
            return Optional::none ();
          }
        },
        none _ => ()
      }
    },
    _ => ()
  }

  match ctx.lookup_trait_impl (bound, self_type) {
    some _ => return Optional::none (),
    none _ => ()
  }

  match ctx.lookup_mu_alias_name self_type {
    some alias_name => {
      let alias_type = IrType::new_name alias_name;
      match ctx.lookup_trait_impl (bound, &alias_type) {
        some _ => return Optional::none (),
        none _ => ()
      }
    },
    none _ => ()
  }

  let err = StringBuilder::mk ctx.reg;
  format (&err, "type {*self_type} does not implement trait {*bound}");
  Optional::some (err.freeze ())
}

pub fn satisfies_bounds(ctx: &Context 'm 'r, self_type: &IrType 'm, bounds: &Vec 'm (IrType 'm)) -> Optional (String 'r) {
  for b in bounds {
    match satisfies_bound (ctx, self_type, &b) {
      some e => return Optional::some e,
      none _ => ()
    }
  }
  Optional::none ()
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

fn extract_region_ptr ['m: Region](t: &IrType 'm) -> (i64, String 'm, IrType 'm) {
  let empty: String 'm = "";
  let unit_t = IrType::new_unit ();
  match t.data {
    app_t outer => {
      let inner = outer.fun.as_raw ();
      let elem = outer.arg.get ();
      match inner.data {
        app_t inner_app => {
          let ctor = inner_app.fun.as_raw ();
          let reg = inner_app.arg.as_raw ();
          let kind_id = match ctor.data {
            name_t cn => {
              if cn.name == "RegionPtr" { 1 }
              else if cn.name == "RegionMutPtr" { 2 }
              else { 0 }
            },
            _ => 0
          };
          if kind_id == 0 { return (0, empty, unit_t); }
          let reg_name: String 'm = match reg.data {
            name_t rn => rn.name,
            var_t rv => rv,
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
    return Result::ok ();
  }

  let left = reduce_whnf (ctx, left_in);
  let right = reduce_whnf (ctx, right_in);

  if left.equals (&right) {
    return Result::ok ();
  }

  if is_assumed (assumed, &left, &right) {
    return Result::ok ();
  }

  match left.data {
    mu_t lm => {
      match right.data {
        mu_t rm => {
          assumed.push (struct { left = left, right = right });
          let r = if !(ctx.contains_type_param (&rm.var)) {
            let empty_bounds = Vec::mk ['m, IrType 'm] ctx.mod_reg;
            let new_ctx = ctx.add_bind_unchecked (Binding::new_type_param (rm.var, rm.kind, empty_bounds));
            let right_body = rm.body.get ();
            let left_body = if lm.var == rm.var {
              lm.body.get ()
            } else {
              let v = IrType::new_var rm.var;
              IrType::substitute_var (lm.body.as_raw (), ctx.mod_reg, lm.var, &v)
            };
            subtype_check_impl (&new_ctx, &left_body, &right_body, assumed)
          } else {
            let res = ctx.add_fresh_type (&right);
            let new_ctx = res.0;
            let tvar = res.1;
            let right_body = res.2;
            let fresh_v = IrType::new_var tvar.var;
            let left_body = IrType::substitute_var (lm.body.as_raw (), ctx.mod_reg, lm.var, &fresh_v);
            subtype_check_impl (&new_ctx, &left_body, &right_body, assumed)
          };
          assumed.pop_back ();
          return r;
        },
        _ => {
          assumed.push (struct { left = left, right = right });
          let unfolded = left.unfold_mu ctx.mod_reg;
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
      let unfolded = right.unfold_mu ctx.mod_reg;
      let r = subtype_check_impl (ctx, &left, &unfolded, assumed);
      assumed.pop_back ();
      return r;
    },
    _ => ()
  }

  // Region-indexed subtyping (left <: right, i.e., left is actual/subtype, right is expected/supertype):
  // - RegionPtr r T (1): covariant in r (outlives) and T
  // - RegionMutPtr r T (2) downgrades to RegionPtr r T (1); invariant in r and T
  let lp = extract_region_ptr (&left);
  let rp = extract_region_ptr (&right);
  if lp.0 != 0 && rp.0 != 0 {
    if rp.0 == 1 {
      // Expected read-only (RegionPtr).
      let lr = String::from_view (ctx.mod_reg, lp.1);
      let rr = String::from_view (ctx.mod_reg, rp.1);
      if !(ctx.region_outlives (&lr, &rr)) {
        let msg = StringBuilder::mk ctx.reg;
        format (&msg, "region {lp.1} does not outlive region {rp.1}");
        return Result::err (msg.freeze ());
      }
      return subtype_check_impl (ctx, &(lp.2), &(rp.2), assumed);
    } else {
      // Expected mutable (RegionMutPtr): invariant in region and element.
      if lp.0 != rp.0 {
        return Result::err "cannot convert read-only region pointer/slice to mutable";
      }
      if lp.1 != rp.1 {
        let msg = StringBuilder::mk ctx.reg;
        format (&msg, "mutable region pointer/slice is invariant: expected region {rp.1}, got {lp.1}");
        return Result::err (msg.freeze ());
      }
      subtype_check_impl (ctx, &(lp.2), &(rp.2), assumed)?;
      return subtype_check_impl (ctx, &(rp.2), &(lp.2), assumed);
    }
  }

  match left.data {
    app_t la => match right.data {
      app_t ra => {
        match subtype_check_impl (ctx, la.fun.as_raw (), ra.fun.as_raw (), assumed) {
          ok _ => (),
          err e1s => {
            let err = StringBuilder::mk ctx.reg;
            format (&err, "mismatch in function types: {e1s}");
            return Result::err (err.freeze ());
          }
        }
        match subtype_check_impl (ctx, la.arg.as_raw (), ra.arg.as_raw (), assumed) {
          ok _ => (),
          err e2s => {
            let err = StringBuilder::mk ctx.reg;
            format (&err, "mismatch in argument types: {e2s}");
            return Result::err (err.freeze ());
          }
        }
        return Result::ok ();
      },
      _ => ()
    },
    array_t la => match right.data {
      array_t ra => {
        match subtype_check_impl (ctx, la.elem.as_raw (), ra.elem.as_raw (), assumed) {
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
      },
      _ => ()
    },
    forall_t lf => match right.data {
      forall_t rf => {
        let res = if !(ctx.contains_type_param (&rf.param.var)) {
          let new_ctx = ctx.add_bind_unchecked (Binding::new_type_param (rf.param.var, rf.param.kind, rf.param.bounds));
          (new_ctx, rf.param, rf.body.get ())
        } else {
          ctx.add_fresh_forall_unique (&right)
        };
        let new_ctx = res.0;
        let tvar = res.1;
        let right_body = res.2;
        let same_var = lf.param.var == tvar.var;
        let fresh_v = IrType::new_var tvar.var;

        let lbn = lf.param.bounds.size ();
        let rbn = tvar.bounds.size ();
        let bounds_ok = true;
        let i = 0;
        for i < lbn && bounds_ok {
          let lb_raw: IrType 'm = lf.param.bounds.get i;
          let lb = if same_var {
            lb_raw
          } else {
            lb_raw.substitute_var (ctx.mod_reg, lf.param.var, &fresh_v)
          };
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
          return Result::err "bounds mismatch: right bounds do not satisfy left bounds";
        }

        let left_body = if same_var {
          lf.body.get ()
        } else {
          IrType::substitute_var (lf.body.as_raw (), ctx.mod_reg, lf.param.var, &fresh_v)
        };
        return subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
      },
      _ => ()
    },
    lambda_t ll => match right.data {
      lambda_t rl => {
        if !(ctx.contains_type_param (&rl.var)) {
          let empty_bounds = Vec::mk ['m, IrType 'm] ctx.mod_reg;
          let new_ctx = ctx.add_bind_unchecked (Binding::new_type_param (rl.var, rl.kind, empty_bounds));
          let right_body = rl.body.get ();
          let left_body = if ll.var == rl.var {
            ll.body.get ()
          } else {
            let v = IrType::new_var rl.var;
            IrType::substitute_var (ll.body.as_raw (), ctx.mod_reg, ll.var, &v)
          };
          return subtype_check_impl (&new_ctx, &left_body, &right_body, assumed);
        }
        let res = ctx.add_fresh_type (&right);
        let new_ctx = res.0;
        let tvar = res.1;
        let right_body = res.2;
        let fresh_v = IrType::new_var tvar.var;
        let left_body = IrType::substitute_var (ll.body.as_raw (), ctx.mod_reg, ll.var, &fresh_v);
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
          format (&err, "expected {ln} fields; got {rn}");
          return Result::err (err.freeze ());
        }
        for i in Range::mk (0, ln) {
          let a = lf.get i;
          let b = rf.get i;
          if a.id != b.id {
            let msg = StringBuilder::mk ctx.reg;
            format (&msg, "field name mismatch: {a.id} != {b.id}");
            return Result::err (msg.freeze ());
          }
          subtype_check_impl (ctx, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
        }
        return Result::ok ();
      },
      _ => ()
    },
    tuple_t le => match right.data {
      tuple_t re => {
        let ln = le.size ();
        let rn = re.size ();
        if ln != rn {
          let err = StringBuilder::mk ctx.reg;
          format (&err, "expected {ln} elements; got {rn}");
          return Result::err (err.freeze ());
        }
        for i in Range::mk (0, ln) {
          let a = le.get i;
          let b = re.get i;
          subtype_check_impl (ctx, &a, &b, assumed)?;
        }
        return Result::ok ();
      },
      _ => ()
    },
    variant_t lt => match right.data {
      variant_t rt => {
        let ln = lt.size ();
        let rn = rt.size ();
        if ln != rn {
          let err = StringBuilder::mk ctx.reg;
          format (&err, "expected {ln} tags; got {rn}");
          return Result::err (err.freeze ());
        }
        for i in Range::mk (0, ln) {
          let a = lt.get i;
          let b = rt.get i;
          if a.id != b.id {
            let msg = StringBuilder::mk ctx.reg;
            format (&msg, "tag name mismatch: {a.id} != {b.id}");
            return Result::err (msg.freeze ());
          }
          subtype_check_impl (ctx, a.typ.as_raw (), b.typ.as_raw (), assumed)?;
        }
        return Result::ok ();
      },
      _ => ()
    },
    var_t lv => match right.data {
      var_t rv => {
        if lv == rv { return Result::ok (); }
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
    _ => ()
  }

  let err = StringBuilder::mk ctx.reg;
  format (&err, "expected type {left}; got {right}");
  Result::err (err.freeze ())
}

fn subtype_res(ctx: &Context 'm 'r, left: &IrType 'm, right: &IrType 'm) -> Result () (String 'r) {
  is_wellformed_type_res (ctx, left)?;
  is_wellformed_type_res (ctx, right)?;
  let assumed = Vec::mk ctx.reg;
  match subtype_check_impl (ctx, left, right, &assumed) {
    ok _ => Result::ok (),
    err msg => {
      let err = StringBuilder::mk ctx.reg;
      format (&err, "{msg}\n  subtyping {*left} and {*right}");
      Result::err (err.freeze ())
    }
  }
}

pub fn subtype(ctx: &Context 'm 'r, left: &IrType 'm, right: &IrType 'm) -> Optional (String 'r) {
  match subtype_res (ctx, left, right) {
    ok _ => Optional::none (),
    err msg => Optional::some msg
  }
}
}
