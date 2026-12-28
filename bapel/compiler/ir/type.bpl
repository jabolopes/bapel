implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
}

fn vec_contains_str(v: &Vec String, target: &String) -> bool {
  for s in *v {
    if String.eq (s, *target) {
      return true;
    }
  }
  false
}

scope ['m: Region] {
  pub type TypeParam ['t] = struct {
    var: String 'm,
    kind: IrKind 'm,
    bounds: Vec 'm 't
  }

  pub type NamedType ['t] = struct {
    id: String 'm,
    typ: 'm.MutPtr 't
  }

  pub type IrTypeData ['t] = variant {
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

  pub type IrType = struct {
    data: IrTypeData 'm (IrType 'm),
    pos: Pos 'm
  }

  pub type FunctionArg = struct {
    id: String 'm,
    typ: IrType 'm
  }

  impl IrType 'm {
    fn mk(data: IrTypeData 'm (IrType 'm), pos: Pos 'm) -> IrType 'm {
      struct IrType { data = data, pos = pos }
    }

    fn new_name(name: String 'm) -> IrType 'm {
      IrType.mk (variant { (IrTypeData 'm (IrType 'm)) name_t = IrSymbol.mk name }, Pos.empty ())
    }

    fn new_var(var: String 'm) -> IrType 'm {
      IrType.mk (variant { (IrTypeData 'm (IrType 'm)) var_t = var }, Pos.empty ())
    }

    fn new_exist_var(id: i64) -> IrType 'm {
      IrType.mk (variant { (IrTypeData 'm (IrType 'm)) exist_var_t = id }, Pos.empty ())
    }

    fn new_app(reg: RegionHandle 'm, fun: IrType 'm, arg: IrType 'm) -> IrType 'm {
      IrType.mk (
        variant {
          (IrTypeData 'm (IrType 'm)) app_t = struct IrTypeData.app_t {
            fun = reg.alloc fun,
            arg = reg.alloc arg
          }
        },
        Pos.empty ()
      )
    }

    fn new_fun(reg: RegionHandle 'm, arg: IrType 'm, ret: IrType 'm) -> IrType 'm {
      IrType.mk (
        variant {
          (IrTypeData 'm (IrType 'm)) fun_t = struct IrTypeData.fun_t {
            arg = reg.alloc arg,
            ret = reg.alloc ret
          }
        },
        Pos.empty ()
      )
    }

    fn new_tuple(elems: Vec 'm (IrType 'm)) -> IrType 'm {
      IrType.mk (variant { (IrTypeData 'm (IrType 'm)) tuple_t = elems }, Pos.empty ())
    }

    fn new_unit() -> IrType 'm {
      IrType.new_tuple (Vec.empty ())
    }

    fn new_struct(fields: Vec 'm (NamedType 'm (IrType 'm))) -> IrType 'm {
      IrType.mk (variant { (IrTypeData 'm (IrType 'm)) struct_t = fields }, Pos.empty ())
    }

    fn new_variant(tags: Vec 'm (NamedType 'm (IrType 'm))) -> IrType 'm {
      IrType.mk (variant { (IrTypeData 'm (IrType 'm)) variant_t = tags }, Pos.empty ())
    }

    fn new_lambda(reg: RegionHandle 'm, var: String 'm, kind: IrKind 'm, body: IrType 'm) -> IrType 'm {
      IrType.mk (
        variant {
          (IrTypeData 'm (IrType 'm)) lambda_t = struct IrTypeData.lambda_t {
            var = var,
            kind = kind,
            body = reg.alloc body
          }
        },
        Pos.empty ()
      )
    }

    fn new_mu(reg: RegionHandle 'm, var: String 'm, kind: IrKind 'm, body: IrType 'm) -> IrType 'm {
      IrType.mk (
        variant {
          (IrTypeData 'm (IrType 'm)) mu_t = struct IrTypeData.mu_t {
            var = var,
            kind = kind,
            body = reg.alloc body
          }
        },
        Pos.empty ()
      )
    }

    fn new_forall(reg: RegionHandle 'm, param: TypeParam 'm (IrType 'm), body: IrType 'm) -> IrType 'm {
      IrType.mk (
        variant {
          (IrTypeData 'm (IrType 'm)) forall_t = struct IrTypeData.forall_t {
            param = param,
            body = reg.alloc body
          }
        },
        Pos.empty ()
      )
    }

    fn new_array(reg: RegionHandle 'm, elem: IrType 'm, size: i64) -> IrType 'm {
      IrType.mk (
        variant {
          (IrTypeData 'm (IrType 'm)) array_t = struct IrTypeData.array_t {
            elem = reg.alloc elem,
            size = size
          }
        },
        Pos.empty ()
      )
    }

    fn app_fun(self: &Self) -> IrType 'm {
      match self.data {
        app_t a => IrType.app_fun ['m] (a.fun.as_raw ()),
        _ => *self
      }
    }

    fn app_args(self: &Self, reg: RegionHandle 'm) -> Vec 'm (IrType 'm) {
      match self.data {
        app_t a => {
          let args = IrType.app_args ['m] (a.fun.as_raw (), reg);
          args.push (a.arg.get ());
          args
        },
        _ => Vec.mk reg
      }
    }

    fn base_name(self: &Self) -> String 'm {
      match self.data {
        name_t n => n.name,
        app_t _ => {
          let fun = self.app_fun ();
          fun.base_name ()
        },
        _ => ""
      }
    }

    fn forall_vars(self: &Self, reg: RegionHandle 'm) -> Vec 'm (String 'm) {
      let out = Vec.mk reg;
      let cur = *self;
      for cur.data is forall_t fa {
        out.push fa.param.var;
        cur <- fa.body.get ();
      }
      out
    }

    fn forall_type_params(self: &Self, reg: RegionHandle 'm) -> Vec 'm (TypeParam 'm (IrType 'm)) {
      let out = Vec.mk reg;
      let cur = *self;
      for cur.data is forall_t fa {
        out.push fa.param;
        cur <- fa.body.get ();
      }
      out
    }

    fn forall_body(self: &Self) -> IrType 'm {
      match self.data {
        forall_t fa => IrType.forall_body ['m] (fa.body.as_raw ()),
        _ => *self
      }
    }

    fn lambda_vars(self: &Self, reg: RegionHandle 'm) -> Vec 'm (String 'm) {
      let out = Vec.mk reg;
      let cur = *self;
      for cur.data is lambda_t l {
        out.push l.var;
        cur <- l.body.get ();
      }
      out
    }

    fn lambda_body(self: &Self) -> IrType 'm {
      match self.data {
        lambda_t l => IrType.lambda_body ['m] (l.body.as_raw ()),
        _ => *self
      }
    }

    fn count_alias_type_vars(self: &Self) -> i64 {
      match self.data {
        lambda_t l => 1 + IrType.count_alias_type_vars ['m] (l.body.as_raw ()),
        _ => 0
      }
    }

    fn is_mu_alias(self: &Self) -> bool {
      match self.data {
        lambda_t l => IrType.is_mu_alias ['m] (l.body.as_raw ()),
        mu_t _ => true,
        _ => false
      }
    }

    fn collect_free_vars(self: &Self, bound: &Vec 'm (String 'm), out: &Set 'm (String 'm)) -> () {
      match self.data {
        var_t v => {
          if !vec_contains_str (bound, &v) {
            out.insert v;
          }
          ()
        },
        app_t a => {
          IrType.collect_free_vars ['m] (a.fun.as_raw (), bound, out);
          IrType.collect_free_vars ['m] (a.arg.as_raw (), bound, out);
        },
        array_t arr => {
          IrType.collect_free_vars ['m] (arr.elem.as_raw (), bound, out);
        },
        fun_t fn_t => {
          IrType.collect_free_vars ['m] (fn_t.arg.as_raw (), bound, out);
          IrType.collect_free_vars ['m] (fn_t.ret.as_raw (), bound, out);
        },
        forall_t fa => {
          bound.push fa.param.var;
          for b in fa.param.bounds {
            b.collect_free_vars (bound, out);
          }
          IrType.collect_free_vars ['m] (fa.body.as_raw (), bound, out);
          bound.pop_back ();
        },
        lambda_t l => {
          bound.push l.var;
          IrType.collect_free_vars ['m] (l.body.as_raw (), bound, out);
          bound.pop_back ();
        },
        mu_t m => {
          bound.push m.var;
          IrType.collect_free_vars ['m] (m.body.as_raw (), bound, out);
          bound.pop_back ();
        },
        struct_t fields => {
          for f in fields {
            IrType.collect_free_vars ['m] (f.typ.as_raw (), bound, out);
          }
        },
        tuple_t elems => {
          for e in elems {
            e.collect_free_vars (bound, out);
          }
        },
        variant_t tags => {
          for tag in tags {
            IrType.collect_free_vars ['m] (tag.typ.as_raw (), bound, out);
          }
        },
        _ => ()
      }
      ()
    }

    fn substitute_var(self: &Self, reg: RegionHandle 'm, var_name: String 'm, target: &IrType 'm) -> IrType 'm {
      let (_, res) = self.substitute_var_inner (reg, var_name, target);
      res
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
          let (f_changed, f_val) = IrType.substitute_var_inner ['m] (a.fun.as_raw (), reg, var_name, target);
          let (x_changed, x_val) = IrType.substitute_var_inner ['m] (a.arg.as_raw (), reg, var_name, target);
          if !f_changed && !x_changed {
            return (false, *self);
          }
          (true, IrType.new_app (reg, f_val, x_val))
        },
        array_t arr => {
          let (e_changed, e_val) = IrType.substitute_var_inner ['m] (arr.elem.as_raw (), reg, var_name, target);
          if !e_changed {
            return (false, *self);
          }
          (true, IrType.new_array (reg, e_val, arr.size))
        },
        fun_t fn_t => {
          let (a_changed, a_val) = IrType.substitute_var_inner ['m] (fn_t.arg.as_raw (), reg, var_name, target);
          let (r_changed, r_val) = IrType.substitute_var_inner ['m] (fn_t.ret.as_raw (), reg, var_name, target);
          if !a_changed && !r_changed {
            return (false, *self);
          }
          (true, IrType.new_fun (reg, a_val, r_val))
        },
        forall_t fa => {
          if fa.param.var == var_name {
            return (false, *self);
          }
          if target.data is var_t tv && tv == fa.param.var {
            let p_var = fa.param.var;
            let sb = StringBuilder.mk reg;
            format (&sb, "{p_var}_");
            let renamed = sb.freeze ();
            let renamed_var = IrType.new_var renamed;
            let rb = Vec.mk reg;
            for b in fa.param.bounds {
              let b1 = b.substitute_var (reg, p_var, &renamed_var);
              rb.push (b1.substitute_var (reg, var_name, target));
            }
            let body1 = IrType.substitute_var (fa.body.as_raw (), reg, p_var, &renamed_var);
            let body2 = body1.substitute_var (reg, var_name, target);
            let new_param = struct TypeParam {
              var = renamed,
              kind = fa.param.kind,
              bounds = rb
            };
            return (true, IrType.new_forall (reg, new_param, body2));
          }
          let bounds_changed = false;
          let new_bounds = fa.param.bounds;
          let bn = fa.param.bounds.size ();
          for i in Range.mk (0, bn) {
            let b = fa.param.bounds.get i;
            let (b_changed, b_val) = b.substitute_var_inner (reg, var_name, target);
            if b_changed {
              if !bounds_changed {
                bounds_changed <- true;
                new_bounds <- Vec.mk reg;
                for j in Range.mk (0, i) {
                  new_bounds.push (fa.param.bounds.get j);
                }
              }
              new_bounds.push b_val;
            } else if bounds_changed {
              new_bounds.push b;
            }
          }
          let (body_changed, body_val) = IrType.substitute_var_inner (fa.body.as_raw (), reg, var_name, target);
          if !bounds_changed && !body_changed {
            return (false, *self);
          }
          let new_param = struct TypeParam {
            var = fa.param.var,
            kind = fa.param.kind,
            bounds = new_bounds
          };
          (true, IrType.new_forall (reg, new_param, body_val))
        },
        lambda_t l => {
          if l.var == var_name {
            return (false, *self);
          }
          if target.data is var_t tv && tv == l.var {
            let sb = StringBuilder.mk reg;
            format (&sb, "{l.var}_");
            let renamed = sb.freeze ();
            let renamed_var = IrType.new_var renamed;
            let body1 = IrType.substitute_var (l.body.as_raw (), reg, l.var, &renamed_var);
            let body2 = body1.substitute_var (reg, var_name, target);
            return (true, IrType.new_lambda ['m] (reg, renamed, l.kind, body2));
          }
          let (b_changed, b_val) = IrType.substitute_var_inner (l.body.as_raw (), reg, var_name, target);
          if !b_changed {
            return (false, *self);
          }
          (true, IrType.new_lambda ['m] (reg, l.var, l.kind, b_val))
        },
        mu_t m => {
          if m.var == var_name {
            return (false, *self);
          }
          if target.data is var_t tv && tv == m.var {
            let sb = StringBuilder.mk reg;
            format (&sb, "{m.var}_");
            let renamed = sb.freeze ();
            let renamed_var = IrType.new_var renamed;
            let body1 = IrType.substitute_var (m.body.as_raw (), reg, m.var, &renamed_var);
            let body2 = body1.substitute_var (reg, var_name, target);
            return (true, IrType.new_mu ['m] (reg, renamed, m.kind, body2));
          }
          let (b_changed, b_val) = IrType.substitute_var_inner (m.body.as_raw (), reg, var_name, target);
          if !b_changed {
            return (false, *self);
          }
          (true, IrType.new_mu ['m] (reg, m.var, m.kind, b_val))
        },
        struct_t fields => {
          let changed = false;
          let new_fields = fields;
          let n = fields.size ();
          for i in Range.mk (0, n) {
            let f = fields.get i;
            let (f_changed, f_val) = IrType.substitute_var_inner ['m] (f.typ.as_raw (), reg, var_name, target);
            if f_changed {
              if !changed {
                changed <- true;
                new_fields <- Vec.mk reg;
                for j in Range.mk (0, i) {
                  new_fields.push (fields.get j);
                }
              }
              new_fields.push (struct NamedType {
                id = f.id,
                typ = reg.alloc f_val
              });
            } else if changed {
              new_fields.push f;
            }
          }
          if !changed {
            return (false, *self);
          }
          (true, IrType.new_struct new_fields)
        },
        tuple_t elems => {
          let changed = false;
          let new_elems = elems;
          let n = elems.size ();
          for i in Range.mk (0, n) {
            let e = elems.get i;
            let (e_changed, e_val) = e.substitute_var_inner (reg, var_name, target);
            if e_changed {
              if !changed {
                changed <- true;
                new_elems <- Vec.mk reg;
                for j in Range.mk (0, i) {
                  new_elems.push (elems.get j);
                }
              }
              new_elems.push e_val;
            } else if changed {
              new_elems.push e;
            }
          }
          if !changed {
            return (false, *self);
          }
          (true, IrType.new_tuple new_elems)
        },
        variant_t tags => {
          let changed = false;
          let new_tags = tags;
          let n = tags.size ();
          for i in Range.mk (0, n) {
            let tag = tags.get i;
            let (t_changed, t_val) = IrType.substitute_var_inner ['m] (tag.typ.as_raw (), reg, var_name, target);
            if t_changed {
              if !changed {
                changed <- true;
                new_tags <- Vec.mk reg;
                for j in Range.mk (0, i) {
                  new_tags.push (tags.get j);
                }
              }
              new_tags.push (struct NamedType {
                id = tag.id,
                typ = reg.alloc t_val
              });
            } else if changed {
              new_tags.push tag;
            }
          }
          if !changed {
            return (false, *self);
          }
          (true, IrType.new_variant new_tags)
        },
        _ => (false, *self)
      }
    }

    fn get_free_names(self: &Self, out: &Set (String 'm)) -> () {
      match self.data {
        name_t n => {
          out.insert n.name;
        },
        app_t a => {
          IrType.get_free_names (a.fun.as_raw (), out);
          IrType.get_free_names (a.arg.as_raw (), out);
        },
        array_t arr => {
          IrType.get_free_names (arr.elem.as_raw (), out);
        },
        fun_t fn_t => {
          IrType.get_free_names (fn_t.arg.as_raw (), out);
          IrType.get_free_names (fn_t.ret.as_raw (), out);
        },
        forall_t fa => {
          IrType.get_free_names (fa.body.as_raw (), out);
        },
        struct_t fields => {
          for f in fields {
            IrType.get_free_names (f.typ.as_raw (), out);
          }
        },
        tuple_t elems => {
          for e in elems {
            IrType.get_free_names (&e, out);
          }
        },
        variant_t tags => {
          for tag in tags {
            IrType.get_free_names (tag.typ.as_raw (), out);
          }
        },
        lambda_t l => {
          IrType.get_free_names (l.body.as_raw (), out);
        },
        mu_t m => {
          IrType.get_free_names (m.body.as_raw (), out);
        },
        _ => ()
      }
      ()
    }

    fn equals(self: &Self, other: &IrType 'm) -> bool {
      ir_type_equals ['m] (self, other)
    }

    fn write_str(self: &Self, sb: &StringBuilder) -> () {
      self.format (sb, "")
    }

    fn to_string ['r: Region](self: &Self, reg: RegionHandle 'r) -> String 'r {
      let sb = StringBuilder.mk reg;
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
        res <- IrType.new_forall (reg, p, res);
        i <- i - 1;
      }
      res
    }

    fn mk_lambda_vars(reg: RegionHandle 'm, params: &Vec 'm (TypeParam 'm (IrType 'm)), body: IrType 'm) -> IrType 'm {
      let res = body;
      let i = params.size () - 1;
      for i >= 0 {
        let p = params.get i;
        res <- IrType.new_lambda (reg, p.var, p.kind, res);
        i <- i - 1;
      }
      res
    }

    fn free_type_vars(self: &Self, reg: RegionHandle 'm) -> Vec 'm (TypeParam 'm (IrType 'm)) {
      let bound = Set.mk reg;
      let free = Set.mk reg;
      self.collect_free_type_vars (&bound, &free);
      let out: Vec 'm (TypeParam 'm (IrType 'm)) = Vec.mk reg;
      let keys = free.values ();
      keys.sort ();
      for v in keys {
        out.push (struct (TypeParam 'm (IrType 'm)) {
          var = v,
          kind = IrKind.new_type (),
          bounds = Vec.mk reg
        });
      }
      out
    }

    fn quantify(reg: RegionHandle 'm, t: IrType 'm) -> IrType 'm {
      let free_vars = t.free_type_vars reg;
      IrType.mk_forall_vars (reg, &free_vars, t)
    }

    fn unfold_mu(self: &Self, reg: RegionHandle 'm) -> IrType 'm {
      match self.data {
        mu_t m => {
          let unfolded = IrType.substitute_var (m.body.as_raw (), reg, m.var, self);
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
          for i in Range.mk (0, n) {
            let t = tags.get i;
            if t.id == *tag_name {
              return Optional.some i;
            }
          }
          Optional.none ()
        },
        _ => Optional.none ()
      }
    }

    fn is_unit_type(self: &Self) -> bool {
      if self.data is tuple_t elems {
        return elems.size () == 0;
      }
      false
    }

    fn arg_needs_parens(self: &Self) -> bool {
      match self.data {
        app_t _ => true,
        forall_t _ => true,
        fun_t _ => true,
        lambda_t _ => true,
        _ => false
      }
    }

    fn fun_arg_needs_parens(self: &Self) -> bool {
      match self.data {
        forall_t _ => true,
        fun_t _ => true,
        lambda_t _ => true,
        _ => false
      }
    }

    fn is_ptr(self: &Self) -> bool {
      self.data is app_t && self.base_name () == "Ptr"
    }

    fn unwrap_ptr(self: &Self) -> Optional (IrType 'm) {
      if self.data is app_t a && self.base_name () == "Ptr" {
        return Optional.some (a.arg.get ());
      }
      Optional.none ()
    }

    fn unwrap_region_ptr(self: &Self) -> (i64, IrType 'm, IrType 'm) {
      let unit_t = IrType.new_unit ();
      if self.data is app_t outer && (outer.fun.as_raw ()).data is app_t inner_app {
        let elem: IrType 'm = outer.arg.get ();
        let ctor: &IrType 'm = inner_app.fun.as_raw ();
        let reg: IrType 'm = inner_app.arg.get ();
        let bn = ctor.base_name ();
        if bn == "RegionPtr" { return (1, reg, elem); }
        if bn == "RegionMutPtr" { return (2, reg, elem); }
      }
      (0, unit_t, unit_t)
    }

    fn collect_free_type_vars(self: &Self, bound: &Set 'm (String 'm), out: &Set 'm (String 'm)) -> () {
      match self.data {
        var_t v => {
          if !(bound.contains &v) {
            out.insert v;
          }
        },
        app_t a => {
          IrType.collect_free_type_vars ['m] (a.fun.as_raw (), bound, out);
          IrType.collect_free_type_vars ['m] (a.arg.as_raw (), bound, out);
        },
        fun_t f => {
          IrType.collect_free_type_vars ['m] (f.arg.as_raw (), bound, out);
          IrType.collect_free_type_vars ['m] (f.ret.as_raw (), bound, out);
        },
        forall_t fa => {
          for b in fa.param.bounds {
            b.collect_free_type_vars (bound, out);
          }
          let had = bound.contains &fa.param.var;
          bound.insert fa.param.var;
          IrType.collect_free_type_vars ['m] (fa.body.as_raw (), bound, out);
          if !had { bound.remove &fa.param.var; () }
        },
        lambda_t l => {
          let had = bound.contains &l.var;
          bound.insert l.var;
          IrType.collect_free_type_vars ['m] (l.body.as_raw (), bound, out);
          if !had { bound.remove &l.var; () }
        },
        mu_t m => {
          let had = bound.contains &m.var;
          bound.insert m.var;
          IrType.collect_free_type_vars ['m] (m.body.as_raw (), bound, out);
          if !had { bound.remove &m.var; () }
        },
        struct_t fields => {
          for f in fields {
            IrType.collect_free_type_vars ['m] (f.typ.as_raw (), bound, out);
          }
        },
        tuple_t elems => {
          for e in elems {
            e.collect_free_type_vars (bound, out);
          }
        },
        variant_t tags => {
          for tag in tags {
            IrType.collect_free_type_vars ['m] (tag.typ.as_raw (), bound, out);
          }
        },
        array_t arr => { IrType.collect_free_type_vars ['m] (arr.elem.as_raw (), bound, out); },
        _ => ()
      }
    }

    fn lookup_projection_field(self: &Self, label: &String 'm) -> Optional (IrType 'm) {
      match self.data {
        struct_t fields => ir_find_named_type_by_label (&fields, label),
        tuple_t elems => {
          if parse_i64 (*label) is some idx && idx >= 0 && idx < elems.size () {
            return Optional.some (elems.get idx);
          }
          Optional.none ()
        },
        variant_t tags => ir_find_named_type_by_label (&tags, label),
        _ => Optional.none ()
      }
    }
  }

  impl FunctionArg 'm {
    fn write_str(self: &Self, sb: &StringBuilder) -> () {
      sb.append self.id;
      sb.append ": ";
      self.typ.write_str sb;
    }
  }

  impl Formatter for (IrType 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      ir_type_write_to ['m, 'W] (w, self);
    }
  }

  pub fn ir_find_named_type_by_label(items: &Vec 'm (NamedType 'm (IrType 'm)), label: &String 'm) -> Optional (IrType 'm) {
    let n = items.size ();
    for f in items {
      if f.id == *label {
        return Optional.some (f.typ.get ());
      }
    }
    if parse_i64 (*label) is some idx && idx >= 0 && idx < n {
      let f = items.get idx;
      return Optional.some (f.typ.get ());
    }
    Optional.none ()
  }

  pub fn ir_type_equals(a: &IrType 'm, b: &IrType 'm) -> bool {
    match {
      a.data is app_t aa && b.data is app_t bb =>
        ir_type_equals ['m] (aa.fun.as_raw (), bb.fun.as_raw ()) &&
        ir_type_equals ['m] (aa.arg.as_raw (), bb.arg.as_raw ()),
      a.data is array_t aa && b.data is array_t bb =>
        aa.size == bb.size &&
        ir_type_equals ['m] (aa.elem.as_raw (), bb.elem.as_raw ()),
      a.data is exist_var_t ea && b.data is exist_var_t eb => ea == eb,
      a.data is forall_t fa && b.data is forall_t fb =>
        fa.param.var == fb.param.var &&
        fa.param.kind.equals &fb.param.kind &&
        equals_type_vec ['m] (&fa.param.bounds, &fb.param.bounds) &&
        ir_type_equals ['m] (fa.body.as_raw (), fb.body.as_raw ()),
      a.data is fun_t fa && b.data is fun_t fb =>
        ir_type_equals ['m] (fa.arg.as_raw (), fb.arg.as_raw ()) &&
        ir_type_equals ['m] (fa.ret.as_raw (), fb.ret.as_raw ()),
      a.data is lambda_t la && b.data is lambda_t lb =>
        la.var == lb.var &&
        la.kind.equals &lb.kind &&
        ir_type_equals ['m] (la.body.as_raw (), lb.body.as_raw ()),
      a.data is mu_t ma && b.data is mu_t mb =>
        ma.var == mb.var &&
        ma.kind.equals &mb.kind &&
        ir_type_equals ['m] (ma.body.as_raw (), mb.body.as_raw ()),
      a.data is name_t na && b.data is name_t nb => na.equals &nb,
      a.data is struct_t sa && b.data is struct_t sb => equals_named_type_vec (&sa, &sb),
      a.data is tuple_t ta && b.data is tuple_t tb => equals_type_vec ['m] (&ta, &tb),
      a.data is variant_t va && b.data is variant_t vb => equals_named_type_vec (&va, &vb),
      a.data is var_t va && b.data is var_t vb => va == vb,
      _ => false
    }
  }

  fn ir_struct_field_write_to ['W: Writer](w: &'W, f: &NamedType 'm (IrType 'm)) -> () {
    format (w, "{f.id}: ");
    if !(f.typ.is_set ()) {
      w.write_str "()";
    } else {
      ir_type_write_to ['m, 'W] (w, f.typ.as_raw ());
    }
  }

  fn ir_variant_tag_write_to ['W: Writer](w: &'W, t: &NamedType 'm (IrType 'm)) -> () {
    format (w, "{t.id} ");
    if !(t.typ.is_set ()) {
      w.write_str "()";
    } else {
      ir_type_write_to ['m, 'W] (w, t.typ.as_raw ());
    }
  }

  fn ir_type_param_write_to ['W: Writer](w: &'W, tp: &TypeParam 'm (IrType 'm)) -> () {
    format (w, "'{tp.var}");
    let bn = tp.bounds.size ();
    if bn > 0 {
      w.write_str ": ";
      for bi in Range.mk (0, bn) {
        if bi > 0 {
          w.write_str " + ";
        }
        let b = tp.bounds.get bi;
        ir_type_write_to ['m, 'W] (w, &b);
      }
    }
  }

  fn ir_type_write_to ['W: Writer](w: &'W, t: &IrType 'm) -> () {
    match t.data {
      app_t a => {
        if a.fun.is_set () {
          ir_type_write_to ['m, 'W] (w, a.fun.as_raw ());
        }
        w.write_str " ";
        if a.arg.is_set () {
          let arg_ptr: &IrType 'm = a.arg.as_raw ();
          let needs_parens = arg_ptr.arg_needs_parens ();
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
        for cur.data is forall_t fa {
          if !first {
            w.write_str ", ";
          }
          first <- false;
          ir_type_param_write_to ['m, 'W] (w, &fa.param);
          cur <- fa.body.get ();
        }
        w.write_str "] ";
        ir_type_write_to ['m, 'W] (w, &cur);
      },
      fun_t f => {
        if f.arg.is_set () {
          let arg_ptr: &IrType 'm = f.arg.as_raw ();
          let needs_parens = arg_ptr.fun_arg_needs_parens ();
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
        for i in Range.mk (0, n) {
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
        for i in Range.mk (0, n) {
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
        for i in Range.mk (0, n) {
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

  fn equals_type_vec(a: &Vec 'm (IrType 'm), b: &Vec 'm (IrType 'm)) -> bool {
    let n = a.size ();
    if n != b.size () { return false; }
    for i in Range.mk (0, n) {
      let ta = a.get i;
      let tb = b.get i;
      if !(ta.equals &tb) { return false; }
    }
    true
  }

  fn equals_named_type_vec(a: &Vec 'm (NamedType 'm (IrType 'm)), b: &Vec 'm (NamedType 'm (IrType 'm))) -> bool {
    let n = a.size ();
    if n != b.size () {
      return false
    }
    for i in Range.mk (0, n) {
      let fa = a.get i;
      let fb = b.get i;
      if fa.id != fb.id || !(ir_type_equals ['m] (fa.typ.as_raw (), fb.typ.as_raw ())) {
        return false;
      }
    }
    true
  }

  fn pick_fresh_binder(reg: RegionHandle 'm, t: &IrType 'm, binder_var: &String 'm, source: &IrType 'm, target_free: &Set 'm (String 'm)) -> String 'm {
    let used = Set.mk reg;
    let empty_b = Set.mk reg;
    t.collect_free_type_vars (&empty_b, &used);
    used.insert (*binder_var);
    if source.data is var_t v {
      used.insert v;
    }
    let c = 'a';
    for c <= 'z' {
      let sb = StringBuilder.mk reg;
      sb.append_char c;
      let s = sb.freeze ();
      if !(used.contains &s) && !(target_free.contains &s) {
        return s;
      }
      c <- c + 1;
    }
    let idx = 0;
    for {
      let sb = StringBuilder.mk reg;
      sb.append "t";
      sb.append_i64 idx;
      let s = sb.freeze ();
      if !(used.contains &s) {
        return s;
      }
      idx <- idx + 1;
    }
    let fallback: String 'm = "t0";
    fallback
  }

  pub fn ir_substitute_type(reg: RegionHandle 'm, t: &IrType 'm, source: &IrType 'm, target: &IrType 'm) -> IrType 'm {
    if ir_type_equals ['m] (t, source) {
      return *target;
    }
    match t.data {
      forall_t fa => {
        let v = fa.param.var;
        if source.data is var_t sv && sv == v {
          let new_bounds = Vec.mk reg;
          for b in fa.param.bounds {
            new_bounds.push (ir_substitute_type ['m] (reg, &b, source, target));
          }
          let tp = struct TypeParam { var = v, kind = fa.param.kind, bounds = new_bounds };
          return IrType.new_forall ['m] (reg, tp, fa.body.get ());
        }
        let target_free = Set.mk reg;
        let empty_b = Set.mk reg;
        target.collect_free_type_vars (&empty_b, &target_free);
        if target_free.contains &v {
          let fresh = pick_fresh_binder (reg, t, &v, source, &target_free);
          let v_type = IrType.new_var v;
          let f_type = IrType.new_var fresh;
          let final_bounds = Vec.mk reg;
          for b in fa.param.bounds {
            let rb = ir_substitute_type ['m] (reg, &b, &v_type, &f_type);
            final_bounds.push (ir_substitute_type ['m] (reg, &rb, source, target));
          }
          let renamed_body = ir_substitute_type ['m] (reg, fa.body.as_raw (), &v_type, &f_type);
          let tp = struct TypeParam { var = fresh, kind = fa.param.kind, bounds = final_bounds };
          return IrType.new_forall (reg, tp, ir_substitute_type ['m] (reg, &renamed_body, source, target));
        }
        let new_bounds = Vec.mk reg;
        for b in fa.param.bounds {
          new_bounds.push (ir_substitute_type ['m] (reg, &b, source, target));
        }
        let tp = struct TypeParam { var = v, kind = fa.param.kind, bounds = new_bounds };
        IrType.new_forall ['m] (reg, tp, ir_substitute_type ['m] (reg, fa.body.as_raw (), source, target))
      },
      lambda_t l => {
        let v = l.var;
        if source.data is var_t sv && sv == v { return *t; }
        let target_free = Set.mk reg;
        let empty_b = Set.mk reg;
        target.collect_free_type_vars (&empty_b, &target_free);
        if target_free.contains &v {
          let fresh = pick_fresh_binder (reg, t, &v, source, &target_free);
          let v_type = IrType.new_var v;
          let f_type = IrType.new_var fresh;
          let renamed_body = ir_substitute_type ['m] (reg, l.body.as_raw (), &v_type, &f_type);
          return IrType.new_lambda (reg, fresh, l.kind, ir_substitute_type ['m] (reg, &renamed_body, source, target));
        }
        IrType.new_lambda ['m] (reg, v, l.kind, ir_substitute_type ['m] (reg, l.body.as_raw (), source, target))
      },
      mu_t m => {
        let v = m.var;
        if source.data is var_t sv && sv == v { return *t; }
        let target_free = Set.mk reg;
        let empty_b = Set.mk reg;
        target.collect_free_type_vars (&empty_b, &target_free);
        if target_free.contains &v {
          let fresh = pick_fresh_binder (reg, t, &v, source, &target_free);
          let v_type = IrType.new_var v;
          let f_type = IrType.new_var fresh;
          let renamed_body = ir_substitute_type ['m] (reg, m.body.as_raw (), &v_type, &f_type);
          return IrType.new_mu (reg, fresh, m.kind, ir_substitute_type ['m] (reg, &renamed_body, source, target));
        }
        IrType.new_mu ['m] (reg, v, m.kind, ir_substitute_type ['m] (reg, m.body.as_raw (), source, target))
      },
      app_t a => IrType.new_app (reg, 
        ir_substitute_type ['m] (reg, a.fun.as_raw (), source, target),
        ir_substitute_type ['m] (reg, a.arg.as_raw (), source, target)
      ),
      fun_t f => IrType.new_fun (reg, 
        ir_substitute_type ['m] (reg, f.arg.as_raw (), source, target),
        ir_substitute_type ['m] (reg, f.ret.as_raw (), source, target)
      ),
      array_t arr => IrType.new_array (reg, 
        ir_substitute_type ['m] (reg, arr.elem.as_raw (), source, target),
        arr.size
      ),
      struct_t fields => {
        let out = Vec.mk reg;
        for f in fields {
          out.push (struct NamedType {
            id = f.id,
            typ = reg.alloc (ir_substitute_type ['m] (reg, f.typ.as_raw (), source, target))
          });
        }
        IrType.new_struct out
      },
      tuple_t elems => {
        let out = Vec.mk reg;
        for e in elems {
          out.push (ir_substitute_type ['m] (reg, &e, source, target));
        }
        IrType.new_tuple out
      },
      variant_t tags => {
        let out = Vec.mk reg;
        for tag in tags {
          out.push (struct NamedType {
            id = tag.id,
            typ = reg.alloc (ir_substitute_type ['m] (reg, tag.typ.as_raw (), source, target))
          });
        }
        IrType.new_variant out
      },
      _ => *t
    }
  }

  fn ir_named_type_equals(a: &NamedType 'm (IrType 'm), b: &NamedType 'm (IrType 'm)) -> bool {
    a.id == b.id && ir_type_equals ['m] (a.typ.as_raw (), b.typ.as_raw ())
  }

  fn ir_type_param_equals(a: &TypeParam 'm (IrType 'm), b: &TypeParam 'm (IrType 'm)) -> bool {
    a.var == b.var &&
    a.kind.equals &b.kind &&
    equals_type_vec ['m] (&a.bounds, &b.bounds)
  }
}

scope ['m: Region, 'r: Region] {
  fn ir_struct_field_write(sb: &StringBuilder 'r, f: &NamedType 'm (IrType 'm)) -> () {
    ir_struct_field_write_to ['m, StringBuilder 'r] (sb, f);
  }

  fn ir_variant_tag_write(sb: &StringBuilder 'r, t: &NamedType 'm (IrType 'm)) -> () {
    ir_variant_tag_write_to ['m, StringBuilder 'r] (sb, t);
  }

  pub fn ir_type_param_write(sb: &StringBuilder 'r, tp: &TypeParam 'm (IrType 'm)) -> () {
    ir_type_param_write_to ['m, StringBuilder 'r] (sb, tp);
  }
}
