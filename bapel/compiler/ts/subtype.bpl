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
          for b in tp.bounds {
            if b.equals bound {
              return Optional::none ();
            }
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
  for pair in *assumed {
    if pair.left.equals left && pair.right.equals right {
      return true;
    }
  }
  false
}

type Subtype ['m: Region, 'r: Region] = struct {
  ctx: Context 'm 'r,
  assumed: Vec 'r (TypePair 'm),
  rn: RenameContext 'm 'r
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

fn types_equal_rn ['m: Region, 'r: Region](
  rn: &RenameContext 'm 'r,
  left: &IrType 'm,
  right: &IrType 'm
) -> bool {
  if rn.is_identity () {
    return left.equals right;
  }
  match left.data {
    var_t lv => match right.data {
      var_t rv => rn.vars_equal (&lv, &rv),
      _ => false
    },
    name_t ln => match right.data {
      name_t rname => ln.name == rname.name,
      _ => false
    },
    exist_var_t le => match right.data {
      exist_var_t re => le == re,
      _ => false
    },
    app_t la => match right.data {
      app_t ra => types_equal_rn (rn, la.fun.as_raw (), ra.fun.as_raw ()) &&
                  types_equal_rn (rn, la.arg.as_raw (), ra.arg.as_raw ()),
      _ => false
    },
    array_t la => match right.data {
      array_t ra => la.size == ra.size &&
                    types_equal_rn (rn, la.elem.as_raw (), ra.elem.as_raw ()),
      _ => false
    },
    fun_t lf => match right.data {
      fun_t rf => types_equal_rn (rn, lf.arg.as_raw (), rf.arg.as_raw ()) &&
                  types_equal_rn (rn, lf.ret.as_raw (), rf.ret.as_raw ()),
      _ => false
    },
    tuple_t le => match right.data {
      tuple_t re => {
        let n = le.size ();
        if n != re.size () { return false; }
        for i in Range::mk (0, n) {
          let a = le.get i;
          let b = re.get i;
          if !(types_equal_rn (rn, &a, &b)) { return false; }
        }
        true
      },
      _ => false
    },
    struct_t lf => match right.data {
      struct_t rf => {
        let n = lf.size ();
        if n != rf.size () { return false; }
        for i in Range::mk (0, n) {
          let a = lf.get i;
          let b = rf.get i;
          if a.id != b.id || !(types_equal_rn (rn, a.typ.as_raw (), b.typ.as_raw ())) { return false; }
        }
        true
      },
      _ => false
    },
    variant_t lt => match right.data {
      variant_t rt => {
        let n = lt.size ();
        if n != rt.size () { return false; }
        for i in Range::mk (0, n) {
          let a = lt.get i;
          let b = rt.get i;
          if a.id != b.id || !(types_equal_rn (rn, a.typ.as_raw (), b.typ.as_raw ())) { return false; }
        }
        true
      },
      _ => false
    },
    forall_t lf => match right.data {
      forall_t rf => {
        let lbn = lf.param.bounds.size ();
        if lbn != rf.param.bounds.size () { return false; }
        rn.push (lf.param.var, rf.param.var);
        let ok = true;
        for i in Range::mk (0, lbn) {
          let lb = lf.param.bounds.get i;
          let rb = rf.param.bounds.get i;
          if !(types_equal_rn (rn, &lb, &rb)) {
            ok <- false;
            break;
          }
        }
        if ok {
          ok <- types_equal_rn (rn, lf.body.as_raw (), rf.body.as_raw ());
        }
        rn.pop ();
        ok
      },
      _ => false
    },
    lambda_t ll => match right.data {
      lambda_t rl => {
        rn.push (ll.var, rl.var);
        let ok = types_equal_rn (rn, ll.body.as_raw (), rl.body.as_raw ());
        rn.pop ();
        ok
      },
      _ => false
    },
    mu_t lm => match right.data {
      mu_t rm => {
        rn.push (lm.var, rm.var);
        let ok = types_equal_rn (rn, lm.body.as_raw (), rm.body.as_raw ());
        rn.pop ();
        ok
      },
      _ => false
    },
    _ => left.equals right
  }
}

impl ['m: Region, 'r: Region] Subtype 'm 'r {
  fn mk(ctx: &Context 'm 'r) -> Subtype 'm 'r {
    struct {
      ctx = *ctx,
      assumed = Vec::mk ctx.reg,
      rn = RenameContext::mk ctx.reg
    }
  }

  fn swapped(self: &Self) -> Subtype 'm 'r {
    struct {
      ctx = self.ctx,
      assumed = self.assumed,
      rn = self.rn.swapped ()
    }
  }

  fn check(self: &Self, left_in: &IrType 'm, right_in: &IrType 'm) -> Result () (String 'r) {
    if types_equal_rn (&self.rn, left_in, right_in) {
      return Result::ok ();
    }

    let left = reduce_whnf (&self.ctx, left_in);
    let right = reduce_whnf (&self.ctx, right_in);

    if types_equal_rn (&self.rn, &left, &right) {
      return Result::ok ();
    }

    if is_assumed (&self.assumed, &left, &right) {
      return Result::ok ();
    }

    match left.data {
      mu_t lm => {
        match right.data {
          mu_t rm => {
            self.assumed.push (struct { left = left, right = right });
            self.rn.push (lm.var, rm.var);
            let r = self.check (lm.body.as_raw (), rm.body.as_raw ());
            self.rn.pop ();
            self.assumed.pop_back ();
            return r;
          },
          _ => {
            self.assumed.push (struct { left = left, right = right });
            let unfolded = left.unfold_mu self.ctx.mod_reg;
            let r = self.check (&unfolded, &right);
            self.assumed.pop_back ();
            return r;
          }
        }
      },
      _ => ()
    }

    match right.data {
      mu_t _ => {
        self.assumed.push (struct { left = left, right = right });
        let unfolded = right.unfold_mu self.ctx.mod_reg;
        let r = self.check (&left, &unfolded);
        self.assumed.pop_back ();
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
      let ll = self.rn.lookup_left &lp.1;
      let rl = self.rn.lookup_right &rp.1;
      let bound_reg = ll >= 0 || rl >= 0;
      if rp.0 == 1 {
        // Expected read-only (RegionPtr).
        if bound_reg {
          if ll != rl {
            let msg = StringBuilder::mk self.ctx.reg;
            format (&msg, "region {lp.1} does not outlive region {rp.1}");
            return Result::err (msg.freeze ());
          }
        } else {
          let lr = String::from_view (self.ctx.mod_reg, lp.1);
          let rr = String::from_view (self.ctx.mod_reg, rp.1);
          if !(self.ctx.region_outlives (&lr, &rr)) {
            let msg = StringBuilder::mk self.ctx.reg;
            format (&msg, "region {lp.1} does not outlive region {rp.1}");
            return Result::err (msg.freeze ());
          }
        }
        return self.check (&lp.2, &rp.2);
      } else {
        // Expected mutable (RegionMutPtr): invariant in region and element.
        if lp.0 != rp.0 {
          return Result::err "cannot convert read-only region pointer/slice to mutable";
        }
        if !(self.rn.vars_equal (&lp.1, &rp.1)) {
          let msg = StringBuilder::mk self.ctx.reg;
          format (&msg, "mutable region pointer/slice is invariant: expected region {rp.1}, got {lp.1}");
          return Result::err (msg.freeze ());
        }
        self.check (&lp.2, &rp.2)?;
        let sw = self.swapped ();
        return sw.check (&rp.2, &lp.2);
      }
    }

    match left.data {
      app_t la => match right.data {
        app_t ra => {
          match self.check (la.fun.as_raw (), ra.fun.as_raw ()) {
            ok _ => (),
            err e1s => {
              let err = StringBuilder::mk self.ctx.reg;
              format (&err, "mismatch in function types: {e1s}");
              return Result::err (err.freeze ());
            }
          }
          match self.check (la.arg.as_raw (), ra.arg.as_raw ()) {
            ok _ => (),
            err e2s => {
              let err = StringBuilder::mk self.ctx.reg;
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
          match self.check (la.elem.as_raw (), ra.elem.as_raw ()) {
            ok _ => (),
            err e1s => {
              let err = StringBuilder::mk self.ctx.reg;
              format (&err, "mismatch in array element types: {e1s}");
              return Result::err (err.freeze ());
            }
          }
          if la.size != ra.size {
            let err = StringBuilder::mk self.ctx.reg;
            format (&err, "expected array with {la.size} elements; got {ra.size} elements");
            return Result::err (err.freeze ());
          }
          return Result::ok ();
        },
        _ => ()
      },
      forall_t lf => match right.data {
        forall_t rf => {
          self.rn.push (lf.param.var, rf.param.var);

          for lb in lf.param.bounds {
            let found = false;
            for rb in rf.param.bounds {
              if types_equal_rn (&self.rn, &lb, &rb) {
                found <- true;
                break;
              }
            }
            if !found {
              self.rn.pop ();
              return Result::err "bounds mismatch: right bounds do not satisfy left bounds";
            }
          }

          let r = self.check (lf.body.as_raw (), rf.body.as_raw ());
          self.rn.pop ();
          return r;
        },
        _ => ()
      },
      lambda_t ll => match right.data {
        lambda_t rl => {
          self.rn.push (ll.var, rl.var);
          let r = self.check (ll.body.as_raw (), rl.body.as_raw ());
          self.rn.pop ();
          return r;
        },
        _ => ()
      },
      fun_t lf => match right.data {
        fun_t rf => {
          let sw = self.swapped ();
          sw.check (rf.arg.as_raw (), lf.arg.as_raw ())?;
          return self.check (lf.ret.as_raw (), rf.ret.as_raw ());
        },
        _ => ()
      },
      struct_t lf => match right.data {
        struct_t rf => {
          let ln = lf.size ();
          let rn_sz = rf.size ();
          if ln != rn_sz {
            let err = StringBuilder::mk self.ctx.reg;
            format (&err, "expected {ln} fields; got {rn_sz}");
            return Result::err (err.freeze ());
          }
          for i in Range::mk (0, ln) {
            let a = lf.get i;
            let b = rf.get i;
            if a.id != b.id {
              let msg = StringBuilder::mk self.ctx.reg;
              format (&msg, "field name mismatch: {a.id} != {b.id}");
              return Result::err (msg.freeze ());
            }
            self.check (a.typ.as_raw (), b.typ.as_raw ())?;
          }
          return Result::ok ();
        },
        _ => ()
      },
      tuple_t le => match right.data {
        tuple_t re => {
          let ln = le.size ();
          let rn_sz = re.size ();
          if ln != rn_sz {
            let err = StringBuilder::mk self.ctx.reg;
            format (&err, "expected {ln} elements; got {rn_sz}");
            return Result::err (err.freeze ());
          }
          for i in Range::mk (0, ln) {
            let a = le.get i;
            let b = re.get i;
            self.check (&a, &b)?;
          }
          return Result::ok ();
        },
        _ => ()
      },
      variant_t lt => match right.data {
        variant_t rt => {
          let ln = lt.size ();
          let rn_sz = rt.size ();
          if ln != rn_sz {
            let err = StringBuilder::mk self.ctx.reg;
            format (&err, "expected {ln} tags; got {rn_sz}");
            return Result::err (err.freeze ());
          }
          for i in Range::mk (0, ln) {
            let a = lt.get i;
            let b = rt.get i;
            if a.id != b.id {
              let msg = StringBuilder::mk self.ctx.reg;
              format (&msg, "tag name mismatch: {a.id} != {b.id}");
              return Result::err (msg.freeze ());
            }
            self.check (a.typ.as_raw (), b.typ.as_raw ())?;
          }
          return Result::ok ();
        },
        _ => ()
      },
      var_t lv => match right.data {
        var_t rv => {
          if self.rn.vars_equal (&lv, &rv) { return Result::ok (); }
        },
        _ => ()
      },
      name_t ln => match right.data {
        name_t rname => {
          if ln.name == rname.name && self.ctx.contains_const (&ln.name) {
            return Result::ok ();
          }
        },
        _ => ()
      },
      _ => ()
    }

    let err = StringBuilder::mk self.ctx.reg;
    format (&err, "expected type {left}; got {right}");
    Result::err (err.freeze ())
  }
}

scope ['m: Region, 'r: Region] {
pub fn subtype(ctx: &Context 'm 'r, left: &IrType 'm, right: &IrType 'm) -> Result () (String 'r) {
  is_wellformed_type_res (ctx, left)?;
  is_wellformed_type_res (ctx, right)?;
  let st = Subtype::mk ctx;
  match st.check (left, right) {
    ok _ => Result::ok (),
    err msg => {
      let err = StringBuilder::mk ctx.reg;
      format (&err, "{msg}\n  subtyping {*left} and {*right}");
      Result::err (err.freeze ())
    }
  }
}
}
