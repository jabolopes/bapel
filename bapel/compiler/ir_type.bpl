implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
  bapel.stl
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
  name_t String 'm,
  struct_t Vec 'm (NamedType 'm 't),
  tuple_t Vec 'm 't,
  variant_t Vec 'm (NamedType 'm 't),
  var_t String 'm
}

pub type IrType ['m: Region] = struct {
  data: IrTypeData 'm (IrType 'm),
  pos: Pos
}

pub type FunctionArg ['m: Region] = struct {
  id: String 'm,
  typ: IrType 'm
}

impl ['m: Region] IrType 'm {
  fn mk(data: IrTypeData 'm (IrType 'm), pos: Pos) -> IrType 'm {
    struct { data = data, pos = pos }
  }

  fn new_name(name: String 'm) -> IrType 'm {
    IrType::mk (variant { (IrTypeData 'm (IrType 'm)) name_t = name }, Pos::empty ())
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
    IrType::new_tuple (Vec::empty ['m, IrType 'm] ())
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
        let args: Vec 'm (IrType 'm) = IrType::app_args ['m] (a.fun.as_raw (), reg);
        args.push (*(a.arg.as_raw ()));
        args
      },
      _ => Vec::mk ['m, IrType 'm] reg
    }
  }

  fn base_name(self: &Self) -> stl::string {
    match self.data {
      name_t n => stl::string::from_view (n.view ()),
      app_t _ => {
        let fun: IrType 'm = IrType::app_fun self;
        IrType::base_name (&fun)
      },
      _ => stl::string::from_view ""
    }
  }

  fn forall_vars(self: &Self, reg: RegionHandle 'm) -> Vec 'm stl::string {
    let out: Vec 'm stl::string = Vec::mk ['m, stl::string] reg;
    let cur: IrType 'm = *self;
    let running: bool = true;
    for running {
      match cur.data {
        forall_t fa => {
          out.push (stl::string::from_view (fa.param.var.view ()));
          let next: IrType 'm = *(fa.body.as_raw ());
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
    let out: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] reg;
    let cur: IrType 'm = *self;
    let running: bool = true;
    for running {
      match cur.data {
        forall_t fa => {
          out.push fa.param;
          let next: IrType 'm = *(fa.body.as_raw ());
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

  fn lambda_vars(self: &Self, reg: RegionHandle 'm) -> Vec 'm stl::string {
    let out: Vec 'm stl::string = Vec::mk ['m, stl::string] reg;
    let cur: IrType 'm = *self;
    let running: bool = true;
    for running {
      match cur.data {
        lambda_t l => {
          out.push (stl::string::from_view (l.var.view ()));
          let next: IrType 'm = *(l.body.as_raw ());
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

  fn collect_free_vars(self: &Self, bound: &Vec 'm stl::string, out: &Set 'm stl::string) -> () {
    match self.data {
      var_t v => {
        let vs: stl::string = stl::string::from_view (v.view ());
        if !ir_vec_contains_str (bound, &vs) {
          out.insert vs;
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
        bound.push (stl::string::from_view (fa.param.var.view ()));
        let bn: i64 = fa.param.bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType 'm = fa.param.bounds.get bi;
          IrType::collect_free_vars (&b, bound, out);
          bi <- bi + 1;
        }
        IrType::collect_free_vars ['m] (fa.body.as_raw (), bound, out);
        bound.pop_back ();
      },
      lambda_t l => {
        bound.push (stl::string::from_view (l.var.view ()));
        IrType::collect_free_vars ['m] (l.body.as_raw (), bound, out);
        bound.pop_back ();
      },
      mu_t m => {
        bound.push (stl::string::from_view (m.var.view ()));
        IrType::collect_free_vars ['m] (m.body.as_raw (), bound, out);
        bound.pop_back ();
      },
      struct_t fields => {
        let n: i64 = fields.size ();
        let i: i64 = 0;
        for i < n {
          let f: NamedType 'm (IrType 'm) = fields.get i;
          IrType::collect_free_vars ['m] (f.typ.as_raw (), bound, out);
          i <- i + 1;
        }
      },
      tuple_t elems => {
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          let e: IrType 'm = elems.get i;
          IrType::collect_free_vars (&e, bound, out);
          i <- i + 1;
        }
      },
      variant_t tags => {
        let n: i64 = tags.size ();
        let i: i64 = 0;
        for i < n {
          let tag: NamedType 'm (IrType 'm) = tags.get i;
          IrType::collect_free_vars ['m] (tag.typ.as_raw (), bound, out);
          i <- i + 1;
        }
      },
      _ => ()
    }
    ()
  }

  fn substitute_var(self: &Self, reg: RegionHandle 'm, var_name: &stl::string, target: &IrType 'm) -> IrType 'm {
    match self.data {
      var_t v => {
        if v.view () == var_name.view () {
          return *target;
        }
        *self
      },
      app_t a => IrType::new_app (reg, 
        IrType::substitute_var ['m] (a.fun.as_raw (), reg, var_name, target),
        IrType::substitute_var ['m] (a.arg.as_raw (), reg, var_name, target)
      ),
      array_t arr => IrType::new_array (reg, 
        IrType::substitute_var ['m] (arr.elem.as_raw (), reg, var_name, target),
        arr.size
      ),
      fun_t fn_t => IrType::new_fun (reg, 
        IrType::substitute_var ['m] (fn_t.arg.as_raw (), reg, var_name, target),
        IrType::substitute_var ['m] (fn_t.ret.as_raw (), reg, var_name, target)
      ),
      forall_t fa => {
        if fa.param.var.view () == var_name.view () {
          return *self;
        }
        let target_captures: bool = match target.data {
          var_t tv => tv.view () == fa.param.var.view (),
          _ => false
        };
        let p_var: stl::string = stl::string::from_view (fa.param.var.view ());
        let p_bounds: Vec 'm (IrType 'm) = fa.param.bounds;
        let body_t: IrType 'm = *(fa.body.as_raw ());
        if target_captures {
          let renamed: stl::string = stl::string::from_view (p_var.view ());
          renamed.append "_";
          let renamed_var: IrType 'm = IrType::new_var (String::from_view (reg, renamed.view ()));
          let rb: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
          let rbn: i64 = p_bounds.size ();
          let rbi: i64 = 0;
          for rbi < rbn {
            let b: IrType 'm = p_bounds.get rbi;
            rb.push (IrType::substitute_var (&b, reg, &p_var, &renamed_var));
            rbi <- rbi + 1;
          }
          body_t <- IrType::substitute_var (&body_t, reg, &p_var, &renamed_var);
          p_var <- renamed;
          p_bounds <- rb;
        }
        let new_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
        let bn: i64 = p_bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType 'm = p_bounds.get bi;
          new_bounds.push (IrType::substitute_var (&b, reg, var_name, target));
          bi <- bi + 1;
        }
        let new_param: TypeParam 'm (IrType 'm) = struct {
          var = String::from_view (reg, p_var.view ()),
          kind = fa.param.kind,
          bounds = new_bounds
        };
        IrType::new_forall (reg, new_param, IrType::substitute_var (&body_t, reg, var_name, target))
      },
      lambda_t l => {
        if l.var.view () == var_name.view () {
          return *self;
        }
        IrType::new_lambda ['m] (reg, l.var, l.kind, IrType::substitute_var (l.body.as_raw (), reg, var_name, target))
      },
      mu_t m => {
        if m.var.view () == var_name.view () {
          return *self;
        }
        IrType::new_mu ['m] (reg, m.var, m.kind, IrType::substitute_var (m.body.as_raw (), reg, var_name, target))
      },
      struct_t fields => {
        let new_fields: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] reg;
        let n: i64 = fields.size ();
        let i: i64 = 0;
        for i < n {
          let f: NamedType 'm (IrType 'm) = fields.get i;
          new_fields.push (struct {
            id = f.id,
            typ = reg.alloc (IrType::substitute_var ['m] (f.typ.as_raw (), reg, var_name, target))
          });
          i <- i + 1;
        }
        IrType::new_struct new_fields
      },
      tuple_t elems => {
        let new_elems: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          let e: IrType 'm = elems.get i;
          new_elems.push (IrType::substitute_var (&e, reg, var_name, target));
          i <- i + 1;
        }
        IrType::new_tuple new_elems
      },
      variant_t tags => {
        let new_tags: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] reg;
        let n: i64 = tags.size ();
        let i: i64 = 0;
        for i < n {
          let tag: NamedType 'm (IrType 'm) = tags.get i;
          new_tags.push (struct {
            id = tag.id,
            typ = reg.alloc (IrType::substitute_var ['m] (tag.typ.as_raw (), reg, var_name, target))
          });
          i <- i + 1;
        }
        IrType::new_variant new_tags
      },
      _ => *self
    }
  }

  fn get_free_names(self: &Self, out: &Set 'm stl::string) -> () {
    match self.data {
      name_t n => {
        out.insert (stl::string::from_view (n.view ()));
        ()
      },
      app_t a => {
        IrType::get_free_names ['m] (a.fun.as_raw (), out);
        IrType::get_free_names ['m] (a.arg.as_raw (), out);
      },
      array_t arr => {
        IrType::get_free_names ['m] (arr.elem.as_raw (), out);
      },
      fun_t fn_t => {
        IrType::get_free_names ['m] (fn_t.arg.as_raw (), out);
        IrType::get_free_names ['m] (fn_t.ret.as_raw (), out);
      },
      struct_t fields => {
        let n: i64 = fields.size ();
        let i: i64 = 0;
        for i < n {
          let f: NamedType 'm (IrType 'm) = fields.get i;
          IrType::get_free_names ['m] (f.typ.as_raw (), out);
          i <- i + 1;
        }
      },
      tuple_t elems => {
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          let e: IrType 'm = elems.get i;
          IrType::get_free_names (&e, out);
          i <- i + 1;
        }
      },
      variant_t tags => {
        let n: i64 = tags.size ();
        let i: i64 = 0;
        for i < n {
          let tag: NamedType 'm (IrType 'm) = tags.get i;
          IrType::get_free_names ['m] (tag.typ.as_raw (), out);
          i <- i + 1;
        }
      },
      lambda_t l => {
        IrType::get_free_names ['m] (l.body.as_raw (), out);
      },
      mu_t m => {
        IrType::get_free_names ['m] (m.body.as_raw (), out);
      },
      _ => ()
    }
    ()
  }

  fn equals(self: &Self, other: &IrType 'm) -> bool {
    ir_type_equals ['m] (self, other)
  }

  fn to_string(self: &Self) -> stl::string {
    ir_type_to_string self
  }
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
        ir_kind_equals ['m] (&fa.param.kind, &fb.param.kind) &&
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
        ir_kind_equals ['m] (&la.kind, &lb.kind) &&
        ir_type_equals ['m] (la.body.as_raw (), lb.body.as_raw ()),
      _ => false
    },
    mu_t ma => match b.data {
      mu_t mb =>
        ma.var == mb.var &&
        ir_kind_equals ['m] (&ma.kind, &mb.kind) &&
        ir_type_equals ['m] (ma.body.as_raw (), mb.body.as_raw ()),
      _ => false
    },
    name_t na => match b.data {
      name_t nb => na == nb,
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

fn arg_needs_parens ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    app_t _ => true,
    forall_t _ => true,
    fun_t _ => true,
    lambda_t _ => true,
    _ => false
  }
}

fn fun_arg_needs_parens ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    forall_t _ => true,
    fun_t _ => true,
    lambda_t _ => true,
    _ => false
  }
}

pub fn ir_struct_field_write ['m: Region, 'r: Region](sb: &StringBuilder 'r, f: &NamedType 'm (IrType 'm)) -> () {
  sb.append (f.id.view ());
  sb.append ": ";
  if !(f.typ.is_set ()) {
    sb.append "()";
    ()
  } else {
    ir_type_write ['m, 'r] (sb, f.typ.as_raw ());
  }
}

pub fn ir_struct_field_to_string ['m: Region](f: &NamedType 'm (IrType 'm)) -> stl::string {
  region tmp : Global {
    let sb: StringBuilder tmp = StringBuilder::mk tmp;
    ir_struct_field_write ['m, tmp] (&sb, f);
    sb.to_string ()
  }
}

pub fn ir_variant_tag_write ['m: Region, 'r: Region](sb: &StringBuilder 'r, t: &NamedType 'm (IrType 'm)) -> () {
  sb.append (t.id.view ());
  sb.append " ";
  if !(t.typ.is_set ()) {
    sb.append "()";
    ()
  } else {
    ir_type_write ['m, 'r] (sb, t.typ.as_raw ());
  }
}

pub fn ir_variant_tag_to_string ['m: Region](t: &NamedType 'm (IrType 'm)) -> stl::string {
  region tmp : Global {
    let sb: StringBuilder tmp = StringBuilder::mk tmp;
    ir_variant_tag_write ['m, tmp] (&sb, t);
    sb.to_string ()
  }
}

pub fn ir_function_arg_write ['m: Region, 'r: Region](sb: &StringBuilder 'r, a: &FunctionArg 'm) -> () {
  sb.append (a.id.view ());
  sb.append ": ";
  ir_type_write ['m, 'r] (sb, &a.typ);
}

pub fn ir_function_arg_to_string ['m: Region](a: &FunctionArg 'm) -> stl::string {
  region tmp : Global {
    let sb: StringBuilder tmp = StringBuilder::mk tmp;
    ir_function_arg_write ['m, tmp] (&sb, a);
    sb.to_string ()
  }
}

pub fn ir_type_param_write ['m: Region, 'r: Region](sb: &StringBuilder 'r, tp: &TypeParam 'm (IrType 'm)) -> () {
  sb.append "'";
  sb.append (tp.var.view ());
  let bn: i64 = tp.bounds.size ();
  if bn > 0 {
    sb.append ": ";
    let bi: i64 = 0;
    for bi < bn {
      if bi > 0 {
        sb.append " + ";
        ()
      }
      let b: IrType 'm = tp.bounds.get bi;
      ir_type_write ['m, 'r] (sb, &b);
      bi <- bi + 1;
    }
  }
  ()
}

pub fn ir_type_param_to_string ['m: Region](tp: &TypeParam 'm (IrType 'm)) -> stl::string {
  region tmp : Global {
    let sb: StringBuilder tmp = StringBuilder::mk tmp;
    ir_type_param_write ['m, tmp] (&sb, tp);
    sb.to_string ()
  }
}

pub fn ir_type_write ['m: Region, 'r: Region](sb: &StringBuilder 'r, t: &IrType 'm) -> () {
  match t.data {
    app_t a => {
      if a.fun.is_set () {
        ir_type_write ['m, 'r] (sb, a.fun.as_raw ());
      }
      sb.append " ";
      if a.arg.is_set () {
        let arg_ptr: &IrType 'm = a.arg.as_raw ();
        let needs_parens: bool = arg_needs_parens arg_ptr;
        if needs_parens {
          sb.append "(";
          ()
        }
        ir_type_write ['m, 'r] (sb, arg_ptr);
        if needs_parens {
          sb.append ")";
          ()
        }
      }
      ()
    },
    array_t a => {
      sb.append "[";
      if a.elem.is_set () {
        ir_type_write ['m, 'r] (sb, a.elem.as_raw ());
      }
      sb.append ", ";
      let ns: stl::string = i64_to_string a.size;
      sb.append (ns.view ());
      sb.append "]";
      ()
    },
    exist_var_t id => {
      sb.append "^";
      let ns: stl::string = i64_to_string id;
      sb.append (ns.view ());
      ()
    },
    forall_t _ => {
      sb.append "forall [";
      let cur: IrType 'm = *t;
      let first: bool = true;
      let running: bool = true;
      for running {
        match cur.data {
          forall_t fa => {
            if !first {
              sb.append ", ";
              ()
            }
            first <- false;
            ir_type_param_write ['m, 'r] (sb, &fa.param);
            cur <- *(fa.body.as_raw ());
          },
          _ => {
            running <- false;
          }
        }
      }
      sb.append "] ";
      ir_type_write ['m, 'r] (sb, &cur);
    },
    fun_t f => {
      if f.arg.is_set () {
        let arg_ptr: &IrType 'm = f.arg.as_raw ();
        let needs_parens: bool = fun_arg_needs_parens arg_ptr;
        if needs_parens {
          sb.append "(";
          ()
        }
        ir_type_write ['m, 'r] (sb, arg_ptr);
        if needs_parens {
          sb.append ")";
          ()
        }
      }
      sb.append " -> ";
      if f.ret.is_set () {
        ir_type_write ['m, 'r] (sb, f.ret.as_raw ());
      }
      ()
    },
    lambda_t l => {
      sb.append "fun (";
      sb.append (l.var.view ());
      sb.append ") (";
      if l.body.is_set () {
        ir_type_write ['m, 'r] (sb, l.body.as_raw ());
      }
      sb.append ")";
      ()
    },
    mu_t m => {
      sb.append "mu '";
      sb.append (m.var.view ());
      sb.append ". ";
      if m.body.is_set () {
        ir_type_write ['m, 'r] (sb, m.body.as_raw ());
      }
      ()
    },
    name_t n => {
      sb.append (n.view ());
      ()
    },
    struct_t fields => {
      sb.append "struct{";
      let i: i64 = 0;
      let n: i64 = fields.size ();
      for i < n {
        if i > 0 {
          sb.append ", ";
          ()
        }
        let f: NamedType 'm (IrType 'm) = fields.get i;
        ir_struct_field_write ['m, 'r] (sb, &f);
        i <- i + 1;
      }
      sb.append "}";
      ()
    },
    tuple_t elems => {
      sb.append "(";
      let i: i64 = 0;
      let n: i64 = elems.size ();
      for i < n {
        if i > 0 {
          sb.append ", ";
          ()
        }
        let e: IrType 'm = elems.get i;
        ir_type_write ['m, 'r] (sb, &e);
        i <- i + 1;
      }
      sb.append ")";
      ()
    },
    variant_t tags => {
      sb.append "variant{";
      let i: i64 = 0;
      let n: i64 = tags.size ();
      for i < n {
        if i > 0 {
          sb.append ", ";
          ()
        }
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        ir_variant_tag_write ['m, 'r] (sb, &tag);
        i <- i + 1;
      }
      sb.append "}";
      ()
    },
    var_t v => {
      if v.empty () || v.starts_with "'" {
        sb.append (v.view ());
        ()
      } else {
        sb.append "'";
        sb.append (v.view ());
        ()
      }
    }
  }
}

pub fn ir_type_to_string ['m: Region](t: &IrType 'm) -> stl::string {
  region tmp : Global {
    let sb: StringBuilder tmp = StringBuilder::mk tmp;
    ir_type_write ['m, tmp] (&sb, t);
    sb.to_string ()
  }
}

pub fn equals_type_vec ['m: Region](a: &Vec 'm (IrType 'm), b: &Vec 'm (IrType 'm)) -> bool {
  let n: i64 = a.size ();
  if n != b.size () { return false; }
  let i: i64 = 0;
  for i < n {
    let ta: IrType 'm = a.get i;
    let tb: IrType 'm = b.get i;
    if !(ta.equals (&tb)) { return false; }
    i <- i + 1;
  }
  true
}

pub fn equals_named_type_vec ['m: Region](a: &Vec 'm (NamedType 'm (IrType 'm)), b: &Vec 'm (NamedType 'm (IrType 'm))) -> bool {
  let n: i64 = a.size ();
  if n != b.size () {
    return false
  }
  let ok: bool = true;
  let i: i64 = 0;
  for i < n && ok {
    let fa: NamedType 'm (IrType 'm) = a.get i;
    let fb: NamedType 'm (IrType 'm) = b.get i;
    if fa.id != fb.id || !(ir_type_equals ['m] (fa.typ.as_raw (), fb.typ.as_raw ())) {
      ok <- false;
    }
    i <- i + 1;
  }
  ok
}

pub fn count_type_vars ['m: Region](kind: &IrKind 'm) -> i64 {
  match *kind {
    arrow_kind ak => {
      let rk: IrKind 'm = ak.right.get ();
      1 + count_type_vars (&rk)
    },
    type_kind _ => 0,
    region_kind _ => 0
  }
}

pub fn ir_vec_contains_str ['r: Region](v: &Vec 'r stl::string, target: &stl::string) -> bool {
  let n: i64 = v.size ();
  let i: i64 = 0;
  let found: bool = false;
  for i < n && !found {
    let s: stl::string = v.get i;
    if s == *target {
      found <- true;
    }
    i <- i + 1;
  }
  found
}

fn collect_free_type_vars ['m: Region](t: &IrType 'm, bound: &Set 'm (String 'm), out: &Set 'm (String 'm)) -> () {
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
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      for bi < bn {
        let b: IrType 'm = fa.param.bounds.get bi;
        collect_free_type_vars ['m] (&b, bound, out);
        bi <- bi + 1;
      }
      let had: bool = bound.contains &fa.param.var;
      bound.insert fa.param.var;
      collect_free_type_vars ['m] (fa.body.as_raw (), bound, out);
      if !had { bound.remove &fa.param.var; () }
    },
    lambda_t l => {
      let had: bool = bound.contains &l.var;
      bound.insert l.var;
      collect_free_type_vars ['m] (l.body.as_raw (), bound, out);
      if !had { bound.remove &l.var; () }
    },
    mu_t m => {
      let had: bool = bound.contains &m.var;
      bound.insert m.var;
      collect_free_type_vars ['m] (m.body.as_raw (), bound, out);
      if !had { bound.remove &m.var; () }
    },
    struct_t fields => {
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        collect_free_type_vars ['m] (f.typ.as_raw (), bound, out);
        i <- i + 1;
      }
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        collect_free_type_vars ['m] (&e, bound, out);
        i <- i + 1;
      }
    },
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        collect_free_type_vars ['m] (tag.typ.as_raw (), bound, out);
        i <- i + 1;
      }
    },
    array_t arr => { collect_free_type_vars ['m] (arr.elem.as_raw (), bound, out); },
    _ => ()
  }
}

fn pick_fresh_binder ['m: Region](reg: RegionHandle 'm, t: &IrType 'm, binder_var: &String 'm, source: &IrType 'm, target_free: &Set 'm (String 'm)) -> String 'm {
  let used: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
  let empty_b: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
  collect_free_type_vars ['m] (t, &empty_b, &used);
  used.insert (*binder_var);
  match source.data {
    var_t v => {
      used.insert v;
      ()
    },
    _ => ()
  }
  let c: i8 = 'a';
  for c <= 'z' {
    let cs: stl::string = stl::string::from_char c;
    let s: String 'm = String::from_view (reg, cs.view ());
    if !(used.contains &s) && !(target_free.contains &s) {
      return s;
    }
    c <- c + 1;
  }
  let idx: i64 = 0;
  for true {
    let sb: StringBuilder 'm = StringBuilder::mk reg;
    sb.append "t";
    let is: stl::string = i64_to_string idx;
    sb.append (is.view ());
    let s: String 'm = sb.freeze ();
    if !(used.contains (&s)) {
      return s;
    }
    idx <- idx + 1;
  }
  String::from_view (reg, "t0")
}

pub fn ir_substitute_type ['m: Region](reg: RegionHandle 'm, t: &IrType 'm, source: &IrType 'm, target: &IrType 'm) -> IrType 'm {
  if ir_type_equals ['m] (t, source) {
    return *target;
  }
  match t.data {
    forall_t fa => {
      let v: String 'm = fa.param.var;
      let is_same: bool = match source.data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same {
        let new_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
        let bn: i64 = fa.param.bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType 'm = fa.param.bounds.get bi;
          new_bounds.push (ir_substitute_type ['m] (reg, &b, source, target));
          bi <- bi + 1;
        }
        let tp: TypeParam 'm (IrType 'm) = struct { var = v, kind = fa.param.kind, bounds = new_bounds };
        return IrType::new_forall ['m] (reg, tp, *(fa.body.as_raw ()));
      }
      let target_free: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
      let empty_b: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
      collect_free_type_vars ['m] (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh: String 'm = pick_fresh_binder (reg, t, &v, source, &target_free);
        let v_type: IrType 'm = IrType::new_var v;
        let f_type: IrType 'm = IrType::new_var fresh;
        let final_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
        let bn: i64 = fa.param.bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType 'm = fa.param.bounds.get bi;
          let rb: IrType 'm = ir_substitute_type ['m] (reg, &b, &v_type, &f_type);
          final_bounds.push (ir_substitute_type ['m] (reg, &rb, source, target));
          bi <- bi + 1;
        }
        let renamed_body: IrType 'm = ir_substitute_type ['m] (reg, fa.body.as_raw (), &v_type, &f_type);
        let tp: TypeParam 'm (IrType 'm) = struct { var = fresh, kind = fa.param.kind, bounds = final_bounds };
        return IrType::new_forall (reg, tp, ir_substitute_type ['m] (reg, &renamed_body, source, target));
      }
      let new_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      for bi < bn {
        let b: IrType 'm = fa.param.bounds.get bi;
        new_bounds.push (ir_substitute_type ['m] (reg, &b, source, target));
        bi <- bi + 1;
      }
      let tp: TypeParam 'm (IrType 'm) = struct { var = v, kind = fa.param.kind, bounds = new_bounds };
      IrType::new_forall ['m] (reg, tp, ir_substitute_type ['m] (reg, fa.body.as_raw (), source, target))
    },
    lambda_t l => {
      let v: String 'm = l.var;
      let is_same: bool = match source.data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same { return *t; }
      let target_free: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
      let empty_b: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
      collect_free_type_vars ['m] (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh: String 'm = pick_fresh_binder (reg, t, &v, source, &target_free);
        let v_type: IrType 'm = IrType::new_var v;
        let f_type: IrType 'm = IrType::new_var fresh;
        let renamed_body: IrType 'm = ir_substitute_type ['m] (reg, l.body.as_raw (), &v_type, &f_type);
        return IrType::new_lambda (reg, fresh, l.kind, ir_substitute_type ['m] (reg, &renamed_body, source, target));
      }
      IrType::new_lambda ['m] (reg, v, l.kind, ir_substitute_type ['m] (reg, l.body.as_raw (), source, target))
    },
    mu_t m => {
      let v: String 'm = m.var;
      let is_same: bool = match source.data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same { return *t; }
      let target_free: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
      let empty_b: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
      collect_free_type_vars ['m] (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh: String 'm = pick_fresh_binder (reg, t, &v, source, &target_free);
        let v_type: IrType 'm = IrType::new_var v;
        let f_type: IrType 'm = IrType::new_var fresh;
        let renamed_body: IrType 'm = ir_substitute_type ['m] (reg, m.body.as_raw (), &v_type, &f_type);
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
      let out: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] reg;
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        out.push (struct {
          id = f.id,
          typ = reg.alloc (ir_substitute_type ['m] (reg, f.typ.as_raw (), source, target))
        });
        i <- i + 1;
      }
      IrType::new_struct out
    },
    tuple_t elems => {
      let out: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        out.push (ir_substitute_type ['m] (reg, &e, source, target));
        i <- i + 1;
      }
      IrType::new_tuple out
    },
    variant_t tags => {
      let out: Vec 'm (NamedType 'm (IrType 'm)) = Vec::mk ['m, NamedType 'm (IrType 'm)] reg;
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        out.push (struct {
          id = tag.id,
          typ = reg.alloc (ir_substitute_type ['m] (reg, tag.typ.as_raw (), source, target))
        });
        i <- i + 1;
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
  ir_kind_equals ['m] (&a.kind, &b.kind) &&
  equals_type_vec ['m] (&a.bounds, &b.bounds)
}

pub fn ir_type_fields ['m: Region](t: &IrType 'm) -> Vec 'm (NamedType 'm (IrType 'm)) {
  match t.data {
    struct_t fields => fields,
    _ => Vec::empty ['m, NamedType 'm (IrType 'm)] ()
  }
}

pub fn ir_type_elems ['m: Region](t: &IrType 'm) -> Vec 'm (IrType 'm) {
  match t.data {
    tuple_t elems => elems,
    _ => Vec::empty ['m, IrType 'm] ()
  }
}

pub fn ir_type_tags ['m: Region](t: &IrType 'm) -> Vec 'm (NamedType 'm (IrType 'm)) {
  match t.data {
    variant_t tags => tags,
    _ => Vec::empty ['m, NamedType 'm (IrType 'm)] ()
  }
}

pub fn ir_type_field_ids ['m: Region](reg: RegionHandle 'm, t: &IrType 'm) -> Vec 'm (String 'm) {
  let fields: Vec 'm (NamedType 'm (IrType 'm)) = ir_type_fields t;
  let out: Vec 'm (String 'm) = Vec::mk ['m, String 'm] reg;
  let n: i64 = fields.size ();
  let i: i64 = 0;
  for i < n {
    let f: NamedType 'm (IrType 'm) = fields.get i;
    out.push f.id;
    i <- i + 1;
  }
  out
}

pub fn ir_type_tag_ids ['m: Region](reg: RegionHandle 'm, t: &IrType 'm) -> Vec 'm (String 'm) {
  let tags: Vec 'm (NamedType 'm (IrType 'm)) = ir_type_tags t;
  let out: Vec 'm (String 'm) = Vec::mk ['m, String 'm] reg;
  let n: i64 = tags.size ();
  let i: i64 = 0;
  for i < n {
    let tag: NamedType 'm (IrType 'm) = tags.get i;
    out.push tag.id;
    i <- i + 1;
  }
  out
}

pub fn ir_apply_types ['m: Region](reg: RegionHandle 'm, fun: IrType 'm, args: &Vec 'm (IrType 'm)) -> IrType 'm {
  let res: IrType 'm = fun;
  let n: i64 = args.size ();
  let i: i64 = 0;
  for i < n {
    let arg: IrType 'm = args.get i;
    res <- IrType::new_app (reg, res, arg);
    i <- i + 1;
  }
  res
}

pub fn ir_forall_vars ['m: Region](reg: RegionHandle 'm, params: &Vec 'm (TypeParam 'm (IrType 'm)), body: IrType 'm) -> IrType 'm {
  let res: IrType 'm = body;
  let i: i64 = params.size () - 1;
  for i >= 0 {
    let p: TypeParam 'm (IrType 'm) = params.get i;
    res <- IrType::new_forall (reg, p, res);
    i <- i - 1;
  }
  res
}

pub fn ir_lambda_vars ['m: Region](reg: RegionHandle 'm, params: &Vec 'm (TypeParam 'm (IrType 'm)), body: IrType 'm) -> IrType 'm {
  let res: IrType 'm = body;
  let i: i64 = params.size () - 1;
  for i >= 0 {
    let p: TypeParam 'm (IrType 'm) = params.get i;
    res <- IrType::new_lambda (reg, p.var, p.kind, res);
    i <- i - 1;
  }
  res
}

pub fn ir_get_free_type_vars ['m: Region](reg: RegionHandle 'm, t: &IrType 'm) -> Vec 'm (TypeParam 'm (IrType 'm)) {
  let bound: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
  let free: Set 'm (String 'm) = Set::mk ['m, String 'm] reg;
  collect_free_type_vars ['m] (t, &bound, &free);
  let out: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] reg;
  let keys: Vec 'm (String 'm) = free.values ();
  keys.sort ();
  let n: i64 = keys.size ();
  let i: i64 = 0;
  for i < n {
    let v: String 'm = keys.get i;
    out.push (struct {
      var = v,
      kind = IrKind::new_type (),
      bounds = Vec::mk ['m, IrType 'm] reg
    });
    i <- i + 1;
  }
  out
}

pub fn ir_quantify_type ['m: Region](reg: RegionHandle 'm, t: IrType 'm) -> IrType 'm {
  let free_vars: Vec 'm (TypeParam 'm (IrType 'm)) = ir_get_free_type_vars (reg, &t);
  ir_forall_vars (reg, &free_vars, t)
}

pub fn ir_operator_type ['m: Region](reg: RegionHandle 'm, id: &stl::string) -> IrType 'm {
  let tv_a: IrType 'm = IrType::new_var (String::from_view (reg, "a"));
  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = String::from_view (reg, "a"),
    kind = IrKind::new_type (),
    bounds = Vec::mk ['m, IrType 'm] reg
  };
  let bool_t: IrType 'm = IrType::new_name (String::from_view (reg, "bool"));
  let pair_a: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
  pair_a.push tv_a;
  pair_a.push tv_a;
  let pair_bool: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
  pair_bool.push bool_t;
  pair_bool.push bool_t;

  if *id == stl::string::from_view "||" || *id == stl::string::from_view "&&" {
    return IrType::new_fun (reg, IrType::new_tuple pair_bool, bool_t)
  }
  if *id == stl::string::from_view "!=" || *id == stl::string::from_view "==" ||
     *id == stl::string::from_view ">" || *id == stl::string::from_view ">=" ||
     *id == stl::string::from_view "<" || *id == stl::string::from_view "<=" {
    return IrType::new_forall (reg, tp_a, IrType::new_fun (reg, IrType::new_tuple pair_a, bool_t))
  }
  if *id == stl::string::from_view "+" || *id == stl::string::from_view "-" ||
     *id == stl::string::from_view "*" || *id == stl::string::from_view "/" {
    return IrType::new_forall (reg, tp_a, IrType::new_fun (reg, IrType::new_tuple pair_a, tv_a))
  }
  if *id == stl::string::from_view "!" {
    return IrType::new_fun (reg, bool_t, bool_t)
  }
  IrType::new_unit ()
}
