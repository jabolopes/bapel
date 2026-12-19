implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
}

pub type TypeParam ['m: Region, 't] = struct {
  var: String 'm,
  kind: IrKind 'm,
  bounds: Vec 'm 't
}

pub type NamedType ['m: Region, 't] = struct {
  id: String 'm,
  typ: 'm.MutPtr 't
}

pub type IrTypeData ['m: Region, 't] = variant {
  app_t struct {
    fun: 'm.MutPtr 't,
    arg: 'm.MutPtr 't
  },
  array_t struct {
    elem: 'm.MutPtr 't,
    size: i64
  },
  exist_var_t i64,
  forall_t struct {
    param: TypeParam 'm 't,
    body: 'm.MutPtr 't
  },
  fun_t struct {
    arg: 'm.MutPtr 't,
    ret: 'm.MutPtr 't
  },
  lambda_t struct {
    var: String 'm,
    kind: IrKind 'm,
    body: 'm.MutPtr 't
  },
  mu_t struct {
    var: String 'm,
    kind: IrKind 'm,
    body: 'm.MutPtr 't
  },
  name_t (IrSymbol 'm),
  struct_t Vec 'm (NamedType 'm 't),
  tuple_t Vec 'm 't,
  variant_t Vec 'm (NamedType 'm 't),
  var_t String 'm
}

pub type IrType ['m: Region] = struct {
  data: IrTypeData 'm (IrType 'm),
  pos: Pos 'm
}

pub type FunctionArg ['m: Region] = struct {
  id: String 'm,
  typ: IrType 'm
}

impl ['m: Region] IrType 'm {
  fn mk(data: IrTypeData 'm (IrType 'm), pos: Pos 'm) -> IrType 'm {
    struct { data = data, pos = pos }
  }

  fn new_name(name: String 'm) -> IrType 'm {
    IrType::mk (variant { (IrTypeData 'm (IrType 'm)) name_t = IrSymbol::mk name }, Pos::empty ())
  }

  fn new_var(var: String 'm) -> IrType 'm {
    IrType::mk (variant { (IrTypeData 'm (IrType 'm)) var_t = var }, Pos::empty ())
  }

  fn new_exist_var(id: i64) -> IrType 'm {
    IrType::mk (variant { (IrTypeData 'm (IrType 'm)) exist_var_t = id }, Pos::empty ())
  }

  fn new_app(reg: RegionHandle 'm, fun: IrType 'm, arg: IrType 'm) -> IrType 'm {
    IrType::mk (
      variant {
        (IrTypeData 'm (IrType 'm)) app_t = struct {
          fun = reg.alloc fun,
          arg = reg.alloc arg
        }
      },
      Pos::empty ()
    )
  }

  fn new_fun(reg: RegionHandle 'm, arg: IrType 'm, ret: IrType 'm) -> IrType 'm {
    IrType::mk (
      variant {
        (IrTypeData 'm (IrType 'm)) fun_t = struct {
          arg = reg.alloc arg,
          ret = reg.alloc ret
        }
      },
      Pos::empty ()
    )
  }

  fn new_tuple(elems: Vec 'm (IrType 'm)) -> IrType 'm {
    IrType::mk (variant { (IrTypeData 'm (IrType 'm)) tuple_t = elems }, Pos::empty ())
  }

  fn new_unit() -> IrType 'm {
    IrType::new_tuple (Vec::empty ())
  }

  fn new_struct(fields: Vec 'm (NamedType 'm (IrType 'm))) -> IrType 'm {
    IrType::mk (variant { (IrTypeData 'm (IrType 'm)) struct_t = fields }, Pos::empty ())
  }

  fn new_variant(tags: Vec 'm (NamedType 'm (IrType 'm))) -> IrType 'm {
    IrType::mk (variant { (IrTypeData 'm (IrType 'm)) variant_t = tags }, Pos::empty ())
  }

  fn new_lambda(reg: RegionHandle 'm, var: String 'm, kind: IrKind 'm, body: IrType 'm) -> IrType 'm {
    IrType::mk (
      variant {
        (IrTypeData 'm (IrType 'm)) lambda_t = struct {
          var = var,
          kind = kind,
          body = reg.alloc body
        }
      },
      Pos::empty ()
    )
  }

  fn new_mu(reg: RegionHandle 'm, var: String 'm, kind: IrKind 'm, body: IrType 'm) -> IrType 'm {
    IrType::mk (
      variant {
        (IrTypeData 'm (IrType 'm)) mu_t = struct {
          var = var,
          kind = kind,
          body = reg.alloc body
        }
      },
      Pos::empty ()
    )
  }

  fn new_forall(reg: RegionHandle 'm, param: TypeParam 'm (IrType 'm), body: IrType 'm) -> IrType 'm {
    IrType::mk (
      variant {
        (IrTypeData 'm (IrType 'm)) forall_t = struct {
          param = param,
          body = reg.alloc body
        }
      },
      Pos::empty ()
    )
  }

  fn new_array(reg: RegionHandle 'm, elem: IrType 'm, size: i64) -> IrType 'm {
    IrType::mk (
      variant {
        (IrTypeData 'm (IrType 'm)) array_t = struct {
          elem = reg.alloc elem,
          size = size
        }
      },
      Pos::empty ()
    )
  }

  fn app_fun(self: &Self) -> IrType 'm {
    match self.data {
      app_t a => IrType::app_fun ['m] (a.fun.as_raw ()),
      _ => *self
    }
  }

  fn app_args(self: &Self, reg: RegionHandle 'm) -> Vec 'm (IrType 'm) {
    match self.data {
      app_t a => {
        let args = IrType::app_args ['m] (a.fun.as_raw (), reg);
        args.push (a.arg.get ());
        args
      },
      _ => Vec::mk reg
    }
  }

  fn base_name(self: &Self) -> String 'm {
    match self.data {
      name_t n => n.name,
      app_t _ => {
        let fun = IrType::app_fun self;
        IrType::base_name (&fun)
      },
      _ => ""
    }
  }

  fn forall_vars(self: &Self, reg: RegionHandle 'm) -> Vec 'm (String 'm) {
    let out = Vec::mk reg;
    let cur = *self;
    let running = true;
    for running {
      match cur.data {
        forall_t fa => {
          out.push fa.param.var;
          let next = fa.body.get ();
          cur <- next;
        },
        _ => {
          running <- false;
        }
      }
    }
    out
  }

  fn forall_type_params(self: &Self, reg: RegionHandle 'm) -> Vec 'm (TypeParam 'm (IrType 'm)) {
    let out = Vec::mk reg;
    let cur = *self;
    let running = true;
    for running {
      match cur.data {
        forall_t fa => {
          out.push fa.param;
          let next = fa.body.get ();
          cur <- next;
        },
        _ => {
          running <- false;
        }
      }
    }
    out
  }

  fn forall_body(self: &Self) -> IrType 'm {
    match self.data {
      forall_t fa => IrType::forall_body ['m] (fa.body.as_raw ()),
      _ => *self
    }
  }

  fn lambda_vars(self: &Self, reg: RegionHandle 'm) -> Vec 'm (String 'm) {
    let out = Vec::mk reg;
    let cur = *self;
    let running = true;
    for running {
      match cur.data {
        lambda_t l => {
          out.push l.var;
          let next = l.body.get ();
          cur <- next;
        },
        _ => {
          running <- false;
        }
      }
    }
    out
  }

  fn lambda_body(self: &Self) -> IrType 'm {
    match self.data {
      lambda_t l => IrType::lambda_body ['m] (l.body.as_raw ()),
      _ => *self
    }
  }

  fn count_alias_type_vars(self: &Self) -> i64 {
    match self.data {
      lambda_t l => 1 + IrType::count_alias_type_vars ['m] (l.body.as_raw ()),
      _ => 0
    }
  }

  fn is_mu_alias(self: &Self) -> bool {
    match self.data {
      lambda_t l => IrType::is_mu_alias ['m] (l.body.as_raw ()),
      mu_t _ => true,
      _ => false
    }
  }

  fn collect_free_vars(self: &Self, bound: &Vec 'm (String 'm), out: &Set 'm (String 'm)) -> () {
    match self.data {
      var_t v => {
        if !vec_contains_str (bound, &v) {
          out.insert v;
          ()
        }
        ()
      },
      app_t a => {
        IrType::collect_free_vars ['m] (a.fun.as_raw (), bound, out);
        IrType::collect_free_vars ['m] (a.arg.as_raw (), bound, out);
      },
      array_t arr => {
        IrType::collect_free_vars ['m] (arr.elem.as_raw (), bound, out);
      },
      fun_t fn_t => {
        IrType::collect_free_vars ['m] (fn_t.arg.as_raw (), bound, out);
        IrType::collect_free_vars ['m] (fn_t.ret.as_raw (), bound, out);
      },
      forall_t fa => {
        bound.push fa.param.var;
        for b in fa.param.bounds {
          IrType::collect_free_vars (&b, bound, out);
        }
        IrType::collect_free_vars ['m] (fa.body.as_raw (), bound, out);
        bound.pop_back ();
      },
      lambda_t l => {
        bound.push l.var;
        IrType::collect_free_vars ['m] (l.body.as_raw (), bound, out);
        bound.pop_back ();
      },
      mu_t m => {
        bound.push m.var;
        IrType::collect_free_vars ['m] (m.body.as_raw (), bound, out);
        bound.pop_back ();
      },
      struct_t fields => {
        for f in fields {
          IrType::collect_free_vars ['m] (f.typ.as_raw (), bound, out);
        }
      },
      tuple_t elems => {
        for e in elems {
          IrType::collect_free_vars (&e, bound, out);
        }
      },
      variant_t tags => {
        for tag in tags {
          IrType::collect_free_vars ['m] (tag.typ.as_raw (), bound, out);
        }
      },
      _ => ()
    }
    ()
  }

  fn substitute_var(self: &Self, reg: RegionHandle 'm, var_name: String 'm, target: &IrType 'm) -> IrType 'm {
    let res = self.substitute_var_inner (reg, var_name, target);
    res.1
  }

  fn substitute_var_inner(self: &Self, reg: RegionHandle 'm, var_name: String 'm, target: &IrType 'm) -> (bool, IrType 'm) {
    match self.data {
      var_t v => {
        if v == var_name {
          return (true, *target);
        }
        (false, *self)
      },
      app_t a => {
        let f = IrType::substitute_var_inner ['m] (a.fun.as_raw (), reg, var_name, target);
        let x = IrType::substitute_var_inner ['m] (a.arg.as_raw (), reg, var_name, target);
        if !f.0 && !x.0 {
          return (false, *self);
        }
        (true, IrType::new_app (reg, f.1, x.1))
      },
      array_t arr => {
        let e = IrType::substitute_var_inner ['m] (arr.elem.as_raw (), reg, var_name, target);
        if !e.0 {
          return (false, *self);
        }
        (true, IrType::new_array (reg, e.1, arr.size))
      },
      fun_t fn_t => {
        let a = IrType::substitute_var_inner ['m] (fn_t.arg.as_raw (), reg, var_name, target);
        let r = IrType::substitute_var_inner ['m] (fn_t.ret.as_raw (), reg, var_name, target);
        if !a.0 && !r.0 {
          return (false, *self);
        }
        (true, IrType::new_fun (reg, a.1, r.1))
      },
      forall_t fa => {
        if fa.param.var == var_name {
          return (false, *self);
        }
        let target_captures = match target.data {
          var_t tv => tv == fa.param.var,
          _ => false
        };
        if target_captures {
          let p_var = fa.param.var;
          let sb = StringBuilder::mk reg;
          format (&sb, "{p_var}_");
          let renamed = sb.freeze ();
          let renamed_var = IrType::new_var renamed;
          let rb = Vec::mk reg;
          for b in fa.param.bounds {
            let b1 = IrType::substitute_var (&b, reg, p_var, &renamed_var);
            rb.push (IrType::substitute_var (&b1, reg, var_name, target));
          }
          let body1 = IrType::substitute_var (fa.body.as_raw (), reg, p_var, &renamed_var);
          let body2 = IrType::substitute_var (&body1, reg, var_name, target);
          let new_param = struct {
            var = renamed,
            kind = fa.param.kind,
            bounds = rb
          };
          return (true, IrType::new_forall (reg, new_param, body2));
        }
        let bounds_changed = false;
        let new_bounds = fa.param.bounds;
        let bn = fa.param.bounds.size ();
        if bn > 0 {
          let i = 0;
          for i < bn {
            let b = fa.param.bounds.get i;
            let br = IrType::substitute_var_inner (&b, reg, var_name, target);
            if br.0 {
              if !bounds_changed {
                bounds_changed <- true;
                new_bounds <- Vec::mk reg;
                let j = 0;
                for j < i {
                  new_bounds.push (fa.param.bounds.get j);
                  j <- j + 1;
                }
              }
              new_bounds.push br.1;
            } else if bounds_changed {
              new_bounds.push b;
            }
            i <- i + 1;
          }
        }
        let body_res = IrType::substitute_var_inner (fa.body.as_raw (), reg, var_name, target);
        if !bounds_changed && !body_res.0 {
          return (false, *self);
        }
        let new_param = struct {
          var = fa.param.var,
          kind = fa.param.kind,
          bounds = new_bounds
        };
        (true, IrType::new_forall (reg, new_param, body_res.1))
      },
      lambda_t l => {
        if l.var == var_name {
          return (false, *self);
        }
        let target_captures = match target.data {
          var_t tv => tv == l.var,
          _ => false
        };
        if target_captures {
          let sb = StringBuilder::mk reg;
          format (&sb, "{l.var}_");
          let renamed = sb.freeze ();
          let renamed_var = IrType::new_var renamed;
          let body1 = IrType::substitute_var (l.body.as_raw (), reg, l.var, &renamed_var);
          let body2 = IrType::substitute_var (&body1, reg, var_name, target);
          return (true, IrType::new_lambda ['m] (reg, renamed, l.kind, body2));
        }
        let b = IrType::substitute_var_inner (l.body.as_raw (), reg, var_name, target);
        if !b.0 {
          return (false, *self);
        }
        (true, IrType::new_lambda ['m] (reg, l.var, l.kind, b.1))
      },
      mu_t m => {
        if m.var == var_name {
          return (false, *self);
        }
        let target_captures = match target.data {
          var_t tv => tv == m.var,
          _ => false
        };
        if target_captures {
          let sb = StringBuilder::mk reg;
          format (&sb, "{m.var}_");
          let renamed = sb.freeze ();
          let renamed_var = IrType::new_var renamed;
          let body1 = IrType::substitute_var (m.body.as_raw (), reg, m.var, &renamed_var);
          let body2 = IrType::substitute_var (&body1, reg, var_name, target);
          return (true, IrType::new_mu ['m] (reg, renamed, m.kind, body2));
        }
        let b = IrType::substitute_var_inner (m.body.as_raw (), reg, var_name, target);
        if !b.0 {
          return (false, *self);
        }
        (true, IrType::new_mu ['m] (reg, m.var, m.kind, b.1))
      },
      struct_t fields => {
        let changed = false;
        let new_fields = fields;
        let n = fields.size ();
        let i = 0;
        for i < n {
          let f = fields.get i;
          let fr = IrType::substitute_var_inner ['m] (f.typ.as_raw (), reg, var_name, target);
          if fr.0 {
            if !changed {
              changed <- true;
              new_fields <- Vec::mk reg;
              let j = 0;
              for j < i {
                new_fields.push (fields.get j);
                j <- j + 1;
              }
            }
            new_fields.push (struct {
              id = f.id,
              typ = reg.alloc fr.1
            });
          } else if changed {
            new_fields.push f;
          }
          i <- i + 1;
        }
        if !changed {
          return (false, *self);
        }
        (true, IrType::new_struct new_fields)
      },
      tuple_t elems => {
        let changed = false;
        let new_elems = elems;
        let n = elems.size ();
        let i = 0;
        for i < n {
          let e = elems.get i;
          let er = IrType::substitute_var_inner (&e, reg, var_name, target);
          if er.0 {
            if !changed {
              changed <- true;
              new_elems <- Vec::mk reg;
              let j = 0;
              for j < i {
                new_elems.push (elems.get j);
                j <- j + 1;
              }
            }
            new_elems.push er.1;
          } else if changed {
            new_elems.push e;
          }
          i <- i + 1;
        }
        if !changed {
          return (false, *self);
        }
        (true, IrType::new_tuple new_elems)
      },
      variant_t tags => {
        let changed = false;
        let new_tags = tags;
        let n = tags.size ();
        let i = 0;
        for i < n {
          let tag = tags.get i;
          let tr = IrType::substitute_var_inner ['m] (tag.typ.as_raw (), reg, var_name, target);
          if tr.0 {
            if !changed {
              changed <- true;
              new_tags <- Vec::mk reg;
              let j = 0;
              for j < i {
                new_tags.push (tags.get j);
                j <- j + 1;
              }
            }
            new_tags.push (struct {
              id = tag.id,
              typ = reg.alloc tr.1
            });
          } else if changed {
            new_tags.push tag;
          }
          i <- i + 1;
        }
        if !changed {
          return (false, *self);
        }
        (true, IrType::new_variant new_tags)
      },
      _ => (false, *self)
    }
  }

  fn get_free_names ['r: Region](self: &Self, out: &Set 'r (String 'm)) -> () {
    match self.data {
      name_t n => {
        out.insert n.name;
        ()
      },
      app_t a => {
        IrType::get_free_names ['m, 'r] (a.fun.as_raw (), out);
        IrType::get_free_names ['m, 'r] (a.arg.as_raw (), out);
      },
      array_t arr => {
        IrType::get_free_names ['m, 'r] (arr.elem.as_raw (), out);
      },
      fun_t fn_t => {
        IrType::get_free_names ['m, 'r] (fn_t.arg.as_raw (), out);
        IrType::get_free_names ['m, 'r] (fn_t.ret.as_raw (), out);
      },
      forall_t fa => {
        IrType::get_free_names ['m, 'r] (fa.body.as_raw (), out);
      },
      struct_t fields => {
        for f in fields {
          IrType::get_free_names ['m, 'r] (f.typ.as_raw (), out);
        }
      },
      tuple_t elems => {
        for e in elems {
          IrType::get_free_names ['m, 'r] (&e, out);
        }
      },
      variant_t tags => {
        for tag in tags {
          IrType::get_free_names ['m, 'r] (tag.typ.as_raw (), out);
        }
      },
      lambda_t l => {
        IrType::get_free_names ['m, 'r] (l.body.as_raw (), out);
      },
      mu_t m => {
        IrType::get_free_names ['m, 'r] (m.body.as_raw (), out);
      },
      _ => ()
    }
    ()
  }

  fn equals(self: &Self, other: &IrType 'm) -> bool {
    ir_type_equals ['m] (self, other)
  }

  fn write_str ['r: Region](self: &Self, sb: &StringBuilder 'r) -> () {
    self.format (sb, "")
  }

  fn to_string ['r: Region](self: &Self, reg: RegionHandle 'r) -> String 'r {
    let sb = StringBuilder::mk reg;
    self.write_str &sb;
    sb.freeze ()
  }

  fn substitute(self: &Self, reg: RegionHandle 'm, source: &IrType 'm, target: &IrType 'm) -> IrType 'm {
    ir_substitute_type ['m] (reg, self, source, target)
  }

  fn mk_forall_vars(reg: RegionHandle 'm, params: &Vec 'm (TypeParam 'm (IrType 'm)), body: IrType 'm) -> IrType 'm {
    let res = body;
    let i = params.size () - 1;
    for i >= 0 {
      let p = params.get i;
      res <- IrType::new_forall (reg, p, res);
      i <- i - 1;
    }
    res
  }

  fn mk_lambda_vars(reg: RegionHandle 'm, params: &Vec 'm (TypeParam 'm (IrType 'm)), body: IrType 'm) -> IrType 'm {
    let res = body;
    let i = params.size () - 1;
    for i >= 0 {
      let p = params.get i;
      res <- IrType::new_lambda (reg, p.var, p.kind, res);
      i <- i - 1;
    }
    res
  }

  fn free_type_vars(self: &Self, reg: RegionHandle 'm) -> Vec 'm (TypeParam 'm (IrType 'm)) {
    let bound = Set::mk reg;
    let free = Set::mk reg;
    collect_free_type_vars ['m] (self, &bound, &free);
    let out = Vec::mk ['m, TypeParam 'm (IrType 'm)] reg;
    let keys = free.values ();
    keys.sort ();
    for v in keys {
      out.push (struct {
        var = v,
        kind = IrKind::new_type (),
        bounds = Vec::mk reg
      });
    }
    out
  }

  fn quantify(reg: RegionHandle 'm, t: IrType 'm) -> IrType 'm {
    let free_vars = t.free_type_vars reg;
    IrType::mk_forall_vars (reg, &free_vars, t)
  }

  fn unfold_mu(self: &Self, reg: RegionHandle 'm) -> IrType 'm {
    match self.data {
      mu_t m => {
        let unfolded = IrType::substitute_var (m.body.as_raw (), reg, m.var, self);
        unfolded.pos <- self.pos;
        unfolded
      },
      _ => *self
    }
  }

  fn find_tag_idx(self: &Self, tag_name: &String 'm) -> Optional i64 {
    match self.data {
      variant_t tags => {
        let n = tags.size ();
        for i in Range::mk (0, n) {
          let t = tags.get i;
          if t.id == *tag_name {
            return Optional::some i;
          }
        }
        Optional::none ()
      },
      _ => Optional::none ()
    }
  }

  fn is_ptr(self: &Self) -> bool {
    match self.data {
      app_t _ => self.base_name () == "Ptr",
      _ => false
    }
  }

  fn unwrap_ptr(self: &Self) -> Optional (IrType 'm) {
    match self.data {
      app_t a => {
        if self.base_name () == "Ptr" {
          return Optional::some (a.arg.get ());
        }
        Optional::none ()
      },
      _ => Optional::none ()
    }
  }

  fn unwrap_region_ptr(self: &Self) -> (i64, IrType 'm, IrType 'm) {
    let unit_t = IrType::new_unit ();
    match self.data {
      app_t outer => {
        let inner_fun = outer.fun.as_raw ();
        let elem: IrType 'm = outer.arg.get ();
        match inner_fun.data {
          app_t inner_app => {
            let ctor: &IrType 'm = inner_app.fun.as_raw ();
            let reg: IrType 'm = inner_app.arg.get ();
            let bn = ctor.base_name ();
            if bn == "RegionPtr" { return (1, reg, elem); }
            if bn == "RegionMutPtr" { return (2, reg, elem); }
            (0, unit_t, unit_t)
          },
          _ => (0, unit_t, unit_t)
        }
      },
      _ => (0, unit_t, unit_t)
    }
  }

  fn lookup_projection_field(self: &Self, label: &String 'm) -> Optional (IrType 'm) {
    match self.data {
      struct_t fields => ir_find_named_type_by_label (&fields, label),
      tuple_t elems => {
        let opt_idx = parse_i64 (*label);
        match opt_idx {
          some idx => {
            if idx >= 0 && idx < elems.size () {
              return Optional::some (elems.get idx);
            }
          },
          none _ => ()
        }
        Optional::none ()
      },
      variant_t tags => ir_find_named_type_by_label (&tags, label),
      _ => Optional::none ()
    }
  }
}

pub fn ir_find_named_type_by_label ['m: Region](items: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> Optional (IrType 'm) {
  let n = items.size ();
  for f in items {
    if f.id == *label {
      return Optional::some (f.typ.get ());
    }
  }
  let opt_idx = parse_i64 (*label);
  match opt_idx {
    some idx => {
      if idx >= 0 && idx < n {
        let f = items.get idx;
        return Optional::some (f.typ.get ());
      }
    },
    none _ => ()
  }
  Optional::none ()
}

pub fn ir_type_equals ['m: Region](a: &IrType 'm, b: &IrType 'm) -> bool {
  match a.data {
    app_t aa => match b.data {
      app_t bb =>
        ir_type_equals ['m] (aa.fun.as_raw (), bb.fun.as_raw ()) &&
        ir_type_equals ['m] (aa.arg.as_raw (), bb.arg.as_raw ()),
      _ => false
    },
    array_t aa => match b.data {
      array_t bb =>
        aa.size == bb.size &&
        ir_type_equals ['m] (aa.elem.as_raw (), bb.elem.as_raw ()),
      _ => false
    },
    exist_var_t ea => match b.data {
      exist_var_t eb => ea == eb,
      _ => false
    },
    forall_t fa => match b.data {
      forall_t fb =>
        fa.param.var == fb.param.var &&
        fa.param.kind.equals (&fb.param.kind) &&
        equals_type_vec ['m] (&fa.param.bounds, &fb.param.bounds) &&
        ir_type_equals ['m] (fa.body.as_raw (), fb.body.as_raw ()),
      _ => false
    },
    fun_t fa => match b.data {
      fun_t fb =>
        ir_type_equals ['m] (fa.arg.as_raw (), fb.arg.as_raw ()) &&
        ir_type_equals ['m] (fa.ret.as_raw (), fb.ret.as_raw ()),
      _ => false
    },
    lambda_t la => match b.data {
      lambda_t lb =>
        la.var == lb.var &&
        la.kind.equals (&lb.kind) &&
        ir_type_equals ['m] (la.body.as_raw (), lb.body.as_raw ()),
      _ => false
    },
    mu_t ma => match b.data {
      mu_t mb =>
        ma.var == mb.var &&
        ma.kind.equals (&mb.kind) &&
        ir_type_equals ['m] (ma.body.as_raw (), mb.body.as_raw ()),
      _ => false
    },
    name_t na => match b.data {
      name_t nb => na.equals (&nb),
      _ => false
    },
    struct_t sa => match b.data {
      struct_t sb => equals_named_type_vec (&sa, &sb),
      _ => false
    },
    tuple_t ta => match b.data {
      tuple_t tb => equals_type_vec ['m] (&ta, &tb),
      _ => false
    },
    variant_t va => match b.data {
      variant_t vb => equals_named_type_vec (&va, &vb),
      _ => false
    },
    var_t va => match b.data {
      var_t vb => va == vb,
      _ => false
    }
  }
}

pub fn arg_needs_parens ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    app_t _ => true,
    forall_t _ => true,
    fun_t _ => true,
    lambda_t _ => true,
    _ => false
  }
}

pub fn fun_arg_needs_parens ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    forall_t _ => true,
    fun_t _ => true,
    lambda_t _ => true,
    _ => false
  }
}

pub fn ir_struct_field_write_to ['m: Region, 'W: Writer](w: &'W, f: &NamedType 'm (IrType 'm)) -> () {
  format (w, "{f.id}: ");
  if !(f.typ.is_set ()) {
    w.write_str "()";
  } else {
    ir_type_write_to ['m, 'W] (w, f.typ.as_raw ());
  }
}

pub fn ir_struct_field_write ['m: Region, 'r: Region](sb: &StringBuilder 'r, f: &NamedType 'm (IrType 'm)) -> () {
  ir_struct_field_write_to ['m, StringBuilder 'r] (sb, f);
}

pub fn ir_variant_tag_write_to ['m: Region, 'W: Writer](w: &'W, t: &NamedType 'm (IrType 'm)) -> () {
  format (w, "{t.id} ");
  if !(t.typ.is_set ()) {
    w.write_str "()";
  } else {
    ir_type_write_to ['m, 'W] (w, t.typ.as_raw ());
  }
}

pub fn ir_variant_tag_write ['m: Region, 'r: Region](sb: &StringBuilder 'r, t: &NamedType 'm (IrType 'm)) -> () {
  ir_variant_tag_write_to ['m, StringBuilder 'r] (sb, t);
}

impl ['m: Region] FunctionArg 'm {
  fn write_str ['r: Region](self: &Self, sb: &StringBuilder 'r) -> () {
    sb.append self.id;
    sb.append ": ";
    self.typ.write_str sb;
  }
}

pub fn ir_type_param_write_to ['m: Region, 'W: Writer](w: &'W, tp: &TypeParam 'm (IrType 'm)) -> () {
  format (w, "'{tp.var}");
  let bn = tp.bounds.size ();
  if bn > 0 {
    w.write_str ": ";
    for bi in Range::mk (0, bn) {
      if bi > 0 {
        w.write_str " + ";
      }
      let b = tp.bounds.get bi;
      ir_type_write_to ['m, 'W] (w, &b);
    }
  }
}

pub fn ir_type_param_write ['m: Region, 'r: Region](sb: &StringBuilder 'r, tp: &TypeParam 'm (IrType 'm)) -> () {
  ir_type_param_write_to ['m, StringBuilder 'r] (sb, tp);
}

pub fn ir_type_write_to ['m: Region, 'W: Writer](w: &'W, t: &IrType 'm) -> () {
  match t.data {
    app_t a => {
      if a.fun.is_set () {
        ir_type_write_to ['m, 'W] (w, a.fun.as_raw ());
      }
      w.write_str " ";
      if a.arg.is_set () {
        let arg_ptr: &IrType 'm = a.arg.as_raw ();
        let needs_parens = arg_needs_parens arg_ptr;
        if needs_parens {
          w.write_str "(";
        }
        ir_type_write_to ['m, 'W] (w, arg_ptr);
        if needs_parens {
          w.write_str ")";
        }
      }
    },
    array_t a => {
      w.write_str "[";
      if a.elem.is_set () {
        ir_type_write_to ['m, 'W] (w, a.elem.as_raw ());
      }
      format (w, ", {a.size}]");
    },
    exist_var_t id => {
      format (w, "^{id}");
    },
    forall_t _ => {
      w.write_str "forall [";
      let cur = *t;
      let first = true;
      let running = true;
      for running {
        match cur.data {
          forall_t fa => {
            if !first {
              w.write_str ", ";
            }
            first <- false;
            ir_type_param_write_to ['m, 'W] (w, &fa.param);
            cur <- fa.body.get ();
          },
          _ => {
            running <- false;
          }
        }
      }
      w.write_str "] ";
      ir_type_write_to ['m, 'W] (w, &cur);
    },
    fun_t f => {
      if f.arg.is_set () {
        let arg_ptr: &IrType 'm = f.arg.as_raw ();
        let needs_parens = fun_arg_needs_parens arg_ptr;
        if needs_parens {
          w.write_str "(";
        }
        ir_type_write_to ['m, 'W] (w, arg_ptr);
        if needs_parens {
          w.write_str ")";
        }
      }
      w.write_str " -> ";
      if f.ret.is_set () {
        ir_type_write_to ['m, 'W] (w, f.ret.as_raw ());
      }
    },
    lambda_t l => {
      format (w, "fun ({l.var}) (");
      if l.body.is_set () {
        ir_type_write_to ['m, 'W] (w, l.body.as_raw ());
      }
      w.write_str ")";
    },
    mu_t m => {
      format (w, "mu '{m.var}. ");
      if m.body.is_set () {
        ir_type_write_to ['m, 'W] (w, m.body.as_raw ());
      }
    },
    name_t n => {
      w.write_str n.name;
    },
    struct_t fields => {
      w.write_str "struct{";
      let n = fields.size ();
      for i in Range::mk (0, n) {
        if i > 0 {
          w.write_str ", ";
        }
        let f = fields.get i;
        ir_struct_field_write_to ['m, 'W] (w, &f);
      }
      w.write_str "}";
    },
    tuple_t elems => {
      w.write_str "(";
      let n = elems.size ();
      for i in Range::mk (0, n) {
        if i > 0 {
          w.write_str ", ";
        }
        let e = elems.get i;
        ir_type_write_to ['m, 'W] (w, &e);
      }
      w.write_str ")";
    },
    variant_t tags => {
      w.write_str "variant{";
      let n = tags.size ();
      for i in Range::mk (0, n) {
        if i > 0 {
          w.write_str ", ";
        }
        let tag = tags.get i;
        ir_variant_tag_write_to ['m, 'W] (w, &tag);
      }
      w.write_str "}";
    },
    var_t v => {
      if v.empty () || v.starts_with "'" {
        w.write_str v;
      } else {
        format (w, "'{v}");
      }
    }
  }
}

impl ['m: Region] Formatter for (IrType 'm) {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    ir_type_write_to ['m, 'W] (w, self);
  }
}

pub fn equals_type_vec ['m: Region](a: &Vec 'm (IrType 'm), b: &Vec 'm (IrType 'm)) -> bool {
  let n = a.size ();
  if n != b.size () { return false; }
  for i in Range::mk (0, n) {
    let ta = a.get i;
    let tb = b.get i;
    if !(ta.equals (&tb)) { return false; }
  }
  true
}

pub fn equals_named_type_vec ['m: Region](a: &Vec 'm (NamedType 'm (IrType 'm)), b: &Vec 'm (NamedType 'm (IrType 'm))) -> bool {
  let n = a.size ();
  if n != b.size () {
    return false
  }
  let ok = true;
  let i = 0;
  for i < n && ok {
    let fa = a.get i;
    let fb = b.get i;
    if fa.id != fb.id || !(ir_type_equals ['m] (fa.typ.as_raw (), fb.typ.as_raw ())) {
      ok <- false;
    }
    i <- i + 1;
  }
  ok
}

pub fn vec_contains_str ['r: Region, 'm: Region](v: &Vec 'r (String 'm), target: &String 'm) -> bool {
  let n = v.size ();
  let i = 0;
  let found = false;
  for i < n && !found {
    let s = v.get i;
    if s == *target {
      found <- true;
    }
    i <- i + 1;
  }
  found
}

pub fn collect_free_type_vars ['m: Region](t: &IrType 'm, bound: &Set 'm (String 'm), out: &Set 'm (String 'm)) -> () {
  match t.data {
    var_t v => {
      if !(bound.contains (&v)) {
        out.insert v;
        ()
      }
    },
    app_t a => {
      collect_free_type_vars ['m] (a.fun.as_raw (), bound, out);
      collect_free_type_vars ['m] (a.arg.as_raw (), bound, out);
    },
    fun_t f => {
      collect_free_type_vars ['m] (f.arg.as_raw (), bound, out);
      collect_free_type_vars ['m] (f.ret.as_raw (), bound, out);
    },
    forall_t fa => {
      for b in fa.param.bounds {
        collect_free_type_vars ['m] (&b, bound, out);
      }
      let had = bound.contains &fa.param.var;
      bound.insert fa.param.var;
      collect_free_type_vars ['m] (fa.body.as_raw (), bound, out);
      if !had { bound.remove &fa.param.var; () }
    },
    lambda_t l => {
      let had = bound.contains &l.var;
      bound.insert l.var;
      collect_free_type_vars ['m] (l.body.as_raw (), bound, out);
      if !had { bound.remove &l.var; () }
    },
    mu_t m => {
      let had = bound.contains &m.var;
      bound.insert m.var;
      collect_free_type_vars ['m] (m.body.as_raw (), bound, out);
      if !had { bound.remove &m.var; () }
    },
    struct_t fields => {
      for f in fields {
        collect_free_type_vars ['m] (f.typ.as_raw (), bound, out);
      }
    },
    tuple_t elems => {
      for e in elems {
        collect_free_type_vars ['m] (&e, bound, out);
      }
    },
    variant_t tags => {
      for tag in tags {
        collect_free_type_vars ['m] (tag.typ.as_raw (), bound, out);
      }
    },
    array_t arr => { collect_free_type_vars ['m] (arr.elem.as_raw (), bound, out); },
    _ => ()
  }
}

fn pick_fresh_binder ['m: Region](reg: RegionHandle 'm, t: &IrType 'm, binder_var: &String 'm, source: &IrType 'm, target_free: &Set 'm (String 'm)) -> String 'm {
  let used = Set::mk reg;
  let empty_b = Set::mk reg;
  collect_free_type_vars ['m] (t, &empty_b, &used);
  used.insert (*binder_var);
  match source.data {
    var_t v => {
      used.insert v;
      ()
    },
    _ => ()
  }
  let c = 'a';
  for c <= 'z' {
    let sb = StringBuilder::mk reg;
    sb.append_char c;
    let s = sb.freeze ();
    if !(used.contains &s) && !(target_free.contains &s) {
      return s;
    }
    c <- c + 1;
  }
  let idx = 0;
  for true {
    let sb = StringBuilder::mk reg;
    sb.append "t";
    sb.append_i64 idx;
    let s = sb.freeze ();
    if !(used.contains (&s)) {
      return s;
    }
    idx <- idx + 1;
  }
  let fallback: String 'm = "t0";
  fallback
}

pub fn ir_substitute_type ['m: Region](reg: RegionHandle 'm, t: &IrType 'm, source: &IrType 'm, target: &IrType 'm) -> IrType 'm {
  if ir_type_equals ['m] (t, source) {
    return *target;
  }
  match t.data {
    forall_t fa => {
      let v = fa.param.var;
      let is_same = match source.data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same {
        let new_bounds = Vec::mk reg;
        for b in fa.param.bounds {
          new_bounds.push (ir_substitute_type ['m] (reg, &b, source, target));
        }
        let tp = struct { var = v, kind = fa.param.kind, bounds = new_bounds };
        return IrType::new_forall ['m] (reg, tp, fa.body.get ());
      }
      let target_free = Set::mk reg;
      let empty_b = Set::mk reg;
      collect_free_type_vars ['m] (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh = pick_fresh_binder (reg, t, &v, source, &target_free);
        let v_type = IrType::new_var v;
        let f_type = IrType::new_var fresh;
        let final_bounds = Vec::mk reg;
        for b in fa.param.bounds {
          let rb = ir_substitute_type ['m] (reg, &b, &v_type, &f_type);
          final_bounds.push (ir_substitute_type ['m] (reg, &rb, source, target));
        }
        let renamed_body = ir_substitute_type ['m] (reg, fa.body.as_raw (), &v_type, &f_type);
        let tp = struct { var = fresh, kind = fa.param.kind, bounds = final_bounds };
        return IrType::new_forall (reg, tp, ir_substitute_type ['m] (reg, &renamed_body, source, target));
      }
      let new_bounds = Vec::mk reg;
      for b in fa.param.bounds {
        new_bounds.push (ir_substitute_type ['m] (reg, &b, source, target));
      }
      let tp = struct { var = v, kind = fa.param.kind, bounds = new_bounds };
      IrType::new_forall ['m] (reg, tp, ir_substitute_type ['m] (reg, fa.body.as_raw (), source, target))
    },
    lambda_t l => {
      let v = l.var;
      let is_same = match source.data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same { return *t; }
      let target_free = Set::mk reg;
      let empty_b = Set::mk reg;
      collect_free_type_vars ['m] (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh = pick_fresh_binder (reg, t, &v, source, &target_free);
        let v_type = IrType::new_var v;
        let f_type = IrType::new_var fresh;
        let renamed_body = ir_substitute_type ['m] (reg, l.body.as_raw (), &v_type, &f_type);
        return IrType::new_lambda (reg, fresh, l.kind, ir_substitute_type ['m] (reg, &renamed_body, source, target));
      }
      IrType::new_lambda ['m] (reg, v, l.kind, ir_substitute_type ['m] (reg, l.body.as_raw (), source, target))
    },
    mu_t m => {
      let v = m.var;
      let is_same = match source.data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same { return *t; }
      let target_free = Set::mk reg;
      let empty_b = Set::mk reg;
      collect_free_type_vars ['m] (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh = pick_fresh_binder (reg, t, &v, source, &target_free);
        let v_type = IrType::new_var v;
        let f_type = IrType::new_var fresh;
        let renamed_body = ir_substitute_type ['m] (reg, m.body.as_raw (), &v_type, &f_type);
        return IrType::new_mu (reg, fresh, m.kind, ir_substitute_type ['m] (reg, &renamed_body, source, target));
      }
      IrType::new_mu ['m] (reg, v, m.kind, ir_substitute_type ['m] (reg, m.body.as_raw (), source, target))
    },
    app_t a => IrType::new_app (reg, 
      ir_substitute_type ['m] (reg, a.fun.as_raw (), source, target),
      ir_substitute_type ['m] (reg, a.arg.as_raw (), source, target)
    ),
    fun_t f => IrType::new_fun (reg, 
      ir_substitute_type ['m] (reg, f.arg.as_raw (), source, target),
      ir_substitute_type ['m] (reg, f.ret.as_raw (), source, target)
    ),
    array_t arr => IrType::new_array (reg, 
      ir_substitute_type ['m] (reg, arr.elem.as_raw (), source, target),
      arr.size
    ),
    struct_t fields => {
      let out = Vec::mk reg;
      for f in fields {
        out.push (struct {
          id = f.id,
          typ = reg.alloc (ir_substitute_type ['m] (reg, f.typ.as_raw (), source, target))
        });
      }
      IrType::new_struct out
    },
    tuple_t elems => {
      let out = Vec::mk reg;
      for e in elems {
        out.push (ir_substitute_type ['m] (reg, &e, source, target));
      }
      IrType::new_tuple out
    },
    variant_t tags => {
      let out = Vec::mk reg;
      for tag in tags {
        out.push (struct {
          id = tag.id,
          typ = reg.alloc (ir_substitute_type ['m] (reg, tag.typ.as_raw (), source, target))
        });
      }
      IrType::new_variant out
    },
    _ => *t
  }
}

pub fn ir_named_type_equals ['m: Region](a: &NamedType 'm (IrType 'm), b: &NamedType 'm (IrType 'm)) -> bool {
  a.id == b.id && ir_type_equals ['m] (a.typ.as_raw (), b.typ.as_raw ())
}

pub fn ir_type_param_equals ['m: Region](a: &TypeParam 'm (IrType 'm), b: &TypeParam 'm (IrType 'm)) -> bool {
  a.var == b.var &&
  a.kind.equals (&b.kind) &&
  equals_type_vec ['m] (&a.bounds, &b.bounds)
}
