implements bapel.compiler.ir

imports {
  bapel.core
  bapel.stl
}

pub type TypeParam ['t] = struct {
  var: String,
  kind: IrKind,
  bounds: Vector 't
}

pub type NamedType ['t] = struct {
  id: String,
  typ: SharedPtr 't
}

pub type IrTypeData ['t] = variant {
  app_t struct {
    fun: SharedPtr 't,
    arg: SharedPtr 't
  },
  array_t struct {
    elem: SharedPtr 't,
    size: i64
  },
  exist_var_t i64,
  forall_t struct {
    param: TypeParam 't,
    body: SharedPtr 't
  },
  fun_t struct {
    arg: SharedPtr 't,
    ret: SharedPtr 't
  },
  lambda_t struct {
    var: String,
    kind: IrKind,
    body: SharedPtr 't
  },
  mu_t struct {
    var: String,
    kind: IrKind,
    body: SharedPtr 't
  },
  name_t String,
  struct_t Vector (NamedType 't),
  tuple_t Vector 't,
  variant_t Vector (NamedType 't),
  var_t String
}

pub type IrType = struct {
  data: IrTypeData IrType,
  pos: Pos
}

pub type FunctionArg = struct {
  id: String,
  typ: IrType
}

impl IrType {
  fn mk(data: IrTypeData IrType, pos: Pos) -> IrType {
    struct { data = data, pos = pos }
  }

  fn new_name(name: String) -> IrType {
    IrType::mk (variant { (IrTypeData IrType) name_t = name }, Pos::empty ())
  }

  fn new_var(var: String) -> IrType {
    IrType::mk (variant { (IrTypeData IrType) var_t = var }, Pos::empty ())
  }

  fn new_exist_var(id: i64) -> IrType {
    IrType::mk (variant { (IrTypeData IrType) exist_var_t = id }, Pos::empty ())
  }

  fn new_app(fun: IrType, arg: IrType) -> IrType {
    IrType::mk (
      variant {
        (IrTypeData IrType) app_t = struct {
          fun = SharedPtr::make_shared [IrType] fun,
          arg = SharedPtr::make_shared [IrType] arg
        }
      },
      Pos::empty ()
    )
  }

  fn new_fun(arg: IrType, ret: IrType) -> IrType {
    IrType::mk (
      variant {
        (IrTypeData IrType) fun_t = struct {
          arg = SharedPtr::make_shared [IrType] arg,
          ret = SharedPtr::make_shared [IrType] ret
        }
      },
      Pos::empty ()
    )
  }

  fn new_tuple(elems: Vector IrType) -> IrType {
    IrType::mk (variant { (IrTypeData IrType) tuple_t = elems }, Pos::empty ())
  }

  fn new_unit() -> IrType {
    IrType::new_tuple (Vector::mk [IrType] ())
  }

  fn new_struct(fields: Vector (NamedType IrType)) -> IrType {
    IrType::mk (variant { (IrTypeData IrType) struct_t = fields }, Pos::empty ())
  }

  fn new_variant(tags: Vector (NamedType IrType)) -> IrType {
    IrType::mk (variant { (IrTypeData IrType) variant_t = tags }, Pos::empty ())
  }

  fn new_lambda(var: String, kind: IrKind, body: IrType) -> IrType {
    IrType::mk (
      variant {
        (IrTypeData IrType) lambda_t = struct {
          var = var,
          kind = kind,
          body = SharedPtr::make_shared [IrType] body
        }
      },
      Pos::empty ()
    )
  }

  fn new_mu(var: String, kind: IrKind, body: IrType) -> IrType {
    IrType::mk (
      variant {
        (IrTypeData IrType) mu_t = struct {
          var = var,
          kind = kind,
          body = SharedPtr::make_shared [IrType] body
        }
      },
      Pos::empty ()
    )
  }

  fn new_forall(param: TypeParam IrType, body: IrType) -> IrType {
    IrType::mk (
      variant {
        (IrTypeData IrType) forall_t = struct {
          param = param,
          body = SharedPtr::make_shared [IrType] body
        }
      },
      Pos::empty ()
    )
  }

  fn new_array(elem: IrType, size: i64) -> IrType {
    IrType::mk (
      variant {
        (IrTypeData IrType) array_t = struct {
          elem = SharedPtr::make_shared [IrType] elem,
          size = size
        }
      },
      Pos::empty ()
    )
  }

  fn app_fun(self: &Self) -> IrType {
    match (*self).data {
      app_t a => IrType::app_fun (a.fun.get ()),
      _ => *self
    }
  }

  fn app_args(self: &Self) -> Vector IrType {
    match (*self).data {
      app_t a => {
        let args: Vector IrType = IrType::app_args (a.fun.get ());
        args.push_back (*(a.arg.get ()));
        args
      },
      _ => Vector::mk [IrType] ()
    }
  }

  fn base_name(self: &Self) -> String {
    match (*self).data {
      name_t n => n,
      app_t _ => {
        let fun: IrType = IrType::app_fun self;
        IrType::base_name (&fun)
      },
      _ => String::from_view ""
    }
  }

  fn forall_vars(self: &Self) -> Vector String {
    let out: Vector String = Vector::mk [String] ();
    let cur: IrType = *self;
    let running: bool = true;
    for running {
      match cur.data {
        forall_t fa => {
          out.push_back fa.param.var;
          let next: IrType = *(fa.body.get ());
          cur <- next;
          ()
        },
        _ => {
          running <- false;
          ()
        }
      }
    }
    out
  }

  fn forall_type_params(self: &Self) -> Vector (TypeParam IrType) {
    let out: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
    let cur: IrType = *self;
    let running: bool = true;
    for running {
      match cur.data {
        forall_t fa => {
          out.push_back fa.param;
          let next: IrType = *(fa.body.get ());
          cur <- next;
          ()
        },
        _ => {
          running <- false;
          ()
        }
      }
    }
    out
  }

  fn forall_body(self: &Self) -> IrType {
    match (*self).data {
      forall_t fa => IrType::forall_body (fa.body.get ()),
      _ => *self
    }
  }

  fn lambda_vars(self: &Self) -> Vector String {
    let out: Vector String = Vector::mk [String] ();
    let cur: IrType = *self;
    let running: bool = true;
    for running {
      match cur.data {
        lambda_t l => {
          out.push_back l.var;
          let next: IrType = *(l.body.get ());
          cur <- next;
          ()
        },
        _ => {
          running <- false;
          ()
        }
      }
    }
    out
  }

  fn lambda_body(self: &Self) -> IrType {
    match (*self).data {
      lambda_t l => IrType::lambda_body (l.body.get ()),
      _ => *self
    }
  }

  fn count_alias_type_vars(self: &Self) -> i64 {
    match (*self).data {
      lambda_t l => 1 + IrType::count_alias_type_vars (l.body.get ()),
      _ => 0
    }
  }

  fn is_mu_alias(self: &Self) -> bool {
    match (*self).data {
      lambda_t l => IrType::is_mu_alias (l.body.get ()),
      mu_t _ => true,
      _ => false
    }
  }

  fn collect_free_vars(self: &Self, bound: &Vector String, out: &Set String) -> () {
    match (*self).data {
      var_t v => {
        if !ir_vec_contains_str (bound, &v) {
          let _: bool = out.insert v;
          ()
        }
        ()
      },
      app_t a => {
        IrType::collect_free_vars (a.fun.get (), bound, out);
        IrType::collect_free_vars (a.arg.get (), bound, out);
      },
      array_t arr => {
        IrType::collect_free_vars (arr.elem.get (), bound, out);
      },
      fun_t fn_t => {
        IrType::collect_free_vars (fn_t.arg.get (), bound, out);
        IrType::collect_free_vars (fn_t.ret.get (), bound, out);
      },
      forall_t fa => {
        let next_bound: Vector String = *bound;
        next_bound.push_back fa.param.var;
        let bn: i64 = fa.param.bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType = fa.param.bounds.get bi;
          IrType::collect_free_vars (&b, &next_bound, out);
          bi <- bi + 1;
        }
        IrType::collect_free_vars (fa.body.get (), &next_bound, out);
      },
      lambda_t l => {
        let next_bound: Vector String = *bound;
        next_bound.push_back l.var;
        IrType::collect_free_vars (l.body.get (), &next_bound, out);
      },
      mu_t m => {
        let next_bound: Vector String = *bound;
        next_bound.push_back m.var;
        IrType::collect_free_vars (m.body.get (), &next_bound, out);
      },
      struct_t fields => {
        let n: i64 = fields.size ();
        let i: i64 = 0;
        for i < n {
          let f: NamedType IrType = fields.get i;
          IrType::collect_free_vars (f.typ.get (), bound, out);
          i <- i + 1;
        }
      },
      tuple_t elems => {
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          let e: IrType = elems.get i;
          IrType::collect_free_vars (&e, bound, out);
          i <- i + 1;
        }
      },
      variant_t tags => {
        let n: i64 = tags.size ();
        let i: i64 = 0;
        for i < n {
          let tag: NamedType IrType = tags.get i;
          IrType::collect_free_vars (tag.typ.get (), bound, out);
          i <- i + 1;
        }
      },
      _ => ()
    }
    ()
  }

  fn substitute_var(self: &Self, var_name: &String, target: &IrType) -> IrType {
    match (*self).data {
      var_t v => {
        if v == *var_name {
          return *target;
        }
        *self
      },
      app_t a => IrType::new_app (
        IrType::substitute_var (a.fun.get (), var_name, target),
        IrType::substitute_var (a.arg.get (), var_name, target)
      ),
      array_t arr => IrType::new_array (
        IrType::substitute_var (arr.elem.get (), var_name, target),
        arr.size
      ),
      fun_t fn_t => IrType::new_fun (
        IrType::substitute_var (fn_t.arg.get (), var_name, target),
        IrType::substitute_var (fn_t.ret.get (), var_name, target)
      ),
      forall_t fa => {
        if fa.param.var == *var_name {
          return *self;
        }
        let target_captures: bool = match (*target).data {
          var_t tv => tv == fa.param.var,
          _ => false
        };
        let p_var: String = fa.param.var;
        let p_bounds: Vector IrType = fa.param.bounds;
        let body_t: IrType = *(fa.body.get ());
        if target_captures {
          let renamed: String = String::from_view (p_var.view ());
          renamed.append "_";
          let renamed_var: IrType = IrType::new_var renamed;
          let rb: Vector IrType = Vector::mk [IrType] ();
          let rbn: i64 = p_bounds.size ();
          let rbi: i64 = 0;
          for rbi < rbn {
            let b: IrType = p_bounds.get rbi;
            rb.push_back (IrType::substitute_var (&b, &p_var, &renamed_var));
            rbi <- rbi + 1;
          }
          body_t <- IrType::substitute_var (&body_t, &p_var, &renamed_var);
          p_var <- renamed;
          p_bounds <- rb;
        }
        let new_bounds: Vector IrType = Vector::mk [IrType] ();
        let bn: i64 = p_bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType = p_bounds.get bi;
          new_bounds.push_back (IrType::substitute_var (&b, var_name, target));
          bi <- bi + 1;
        }
        let new_param: TypeParam IrType = struct {
          var = p_var,
          kind = fa.param.kind,
          bounds = new_bounds
        };
        IrType::new_forall (new_param, IrType::substitute_var (&body_t, var_name, target))
      },
      lambda_t l => {
        if l.var == *var_name {
          return *self;
        }
        IrType::new_lambda (l.var, l.kind, IrType::substitute_var (l.body.get (), var_name, target))
      },
      mu_t m => {
        if m.var == *var_name {
          return *self;
        }
        IrType::new_mu (m.var, m.kind, IrType::substitute_var (m.body.get (), var_name, target))
      },
      struct_t fields => {
        let new_fields: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
        let n: i64 = fields.size ();
        let i: i64 = 0;
        for i < n {
          let f: NamedType IrType = fields.get i;
          new_fields.push_back (struct {
            id = f.id,
            typ = SharedPtr::make_shared [IrType] (IrType::substitute_var (f.typ.get (), var_name, target))
          });
          i <- i + 1;
        }
        IrType::new_struct new_fields
      },
      tuple_t elems => {
        let new_elems: Vector IrType = Vector::mk [IrType] ();
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          let e: IrType = elems.get i;
          new_elems.push_back (IrType::substitute_var (&e, var_name, target));
          i <- i + 1;
        }
        IrType::new_tuple new_elems
      },
      variant_t tags => {
        let new_tags: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
        let n: i64 = tags.size ();
        let i: i64 = 0;
        for i < n {
          let tag: NamedType IrType = tags.get i;
          new_tags.push_back (struct {
            id = tag.id,
            typ = SharedPtr::make_shared [IrType] (IrType::substitute_var (tag.typ.get (), var_name, target))
          });
          i <- i + 1;
        }
        IrType::new_variant new_tags
      },
      _ => *self
    }
  }

  fn get_free_names(self: &Self, out: &Set String) -> () {
    match (*self).data {
      name_t n => {
        let _: bool = out.insert n;
        ()
      },
      app_t a => {
        IrType::get_free_names (a.fun.get (), out);
        IrType::get_free_names (a.arg.get (), out);
      },
      array_t arr => {
        IrType::get_free_names (arr.elem.get (), out);
      },
      fun_t fn_t => {
        IrType::get_free_names (fn_t.arg.get (), out);
        IrType::get_free_names (fn_t.ret.get (), out);
      },
      struct_t fields => {
        let n: i64 = fields.size ();
        let i: i64 = 0;
        for i < n {
          let f: NamedType IrType = fields.get i;
          IrType::get_free_names (f.typ.get (), out);
          i <- i + 1;
        }
      },
      tuple_t elems => {
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          let e: IrType = elems.get i;
          IrType::get_free_names (&e, out);
          i <- i + 1;
        }
      },
      variant_t tags => {
        let n: i64 = tags.size ();
        let i: i64 = 0;
        for i < n {
          let tag: NamedType IrType = tags.get i;
          IrType::get_free_names (tag.typ.get (), out);
          i <- i + 1;
        }
      },
      lambda_t l => {
        IrType::get_free_names (l.body.get (), out);
      },
      mu_t m => {
        IrType::get_free_names (m.body.get (), out);
      },
      _ => ()
    }
    ()
  }

  fn equals(self: &Self, other: &IrType) -> bool {
    ir_type_equals (self, other)
  }

  fn to_string(self: &Self) -> String {
    ir_type_to_string self
  }
}

pub fn ir_type_equals(a: &IrType, b: &IrType) -> bool {
  match (*a).data {
    app_t aa => match (*b).data {
      app_t bb =>
        ir_type_equals (aa.fun.get(), bb.fun.get()) &&
        ir_type_equals (aa.arg.get(), bb.arg.get()),
      _ => false
    },
    array_t aa => match (*b).data {
      array_t bb =>
        aa.size == bb.size &&
        ir_type_equals (aa.elem.get(), bb.elem.get()),
      _ => false
    },
    exist_var_t ea => match (*b).data {
      exist_var_t eb => ea == eb,
      _ => false
    },
    forall_t fa => match (*b).data {
      forall_t fb =>
        fa.param.var == fb.param.var &&
        ir_kind_equals (&fa.param.kind, &fb.param.kind) &&
        equals_type_vec (&fa.param.bounds, &fb.param.bounds) &&
        ir_type_equals (fa.body.get(), fb.body.get()),
      _ => false
    },
    fun_t fa => match (*b).data {
      fun_t fb =>
        ir_type_equals (fa.arg.get(), fb.arg.get()) &&
        ir_type_equals (fa.ret.get(), fb.ret.get()),
      _ => false
    },
    lambda_t la => match (*b).data {
      lambda_t lb =>
        la.var == lb.var &&
        ir_kind_equals (&la.kind, &lb.kind) &&
        ir_type_equals (la.body.get(), lb.body.get()),
      _ => false
    },
    mu_t ma => match (*b).data {
      mu_t mb =>
        ma.var == mb.var &&
        ir_kind_equals (&ma.kind, &mb.kind) &&
        ir_type_equals (ma.body.get(), mb.body.get()),
      _ => false
    },
    name_t na => match (*b).data {
      name_t nb => na == nb,
      _ => false
    },
    struct_t sa => match (*b).data {
      struct_t sb => equals_named_type_vec (&sa, &sb),
      _ => false
    },
    tuple_t ta => match (*b).data {
      tuple_t tb => equals_type_vec (&ta, &tb),
      _ => false
    },
    variant_t va => match (*b).data {
      variant_t vb => equals_named_type_vec (&va, &vb),
      _ => false
    },
    var_t va => match (*b).data {
      var_t vb => va == vb,
      _ => false
    }
  }
}

fn arg_needs_parens(t: &IrType) -> bool {
  match (*t).data {
    app_t _ => true,
    forall_t _ => true,
    fun_t _ => true,
    lambda_t _ => true,
    _ => false
  }
}

fn fun_arg_needs_parens(t: &IrType) -> bool {
  match (*t).data {
    forall_t _ => true,
    fun_t _ => true,
    lambda_t _ => true,
    _ => false
  }
}

pub fn ir_struct_field_to_string(f: &NamedType IrType) -> String {
  let s: String = (*f).id;
  s.append ": ";
  if (*f).typ.is_null () {
    s.append "()";
  } else {
    let ts: String = ir_type_to_string ((*f).typ.get ());
    s.append (ts.view ());
  }
  s
}

pub fn ir_variant_tag_to_string(t: &NamedType IrType) -> String {
  let s: String = (*t).id;
  s.append " ";
  if (*t).typ.is_null () {
    s.append "()";
  } else {
    let ts: String = ir_type_to_string ((*t).typ.get ());
    s.append (ts.view ());
  }
  s
}

pub fn ir_function_arg_to_string(a: &FunctionArg) -> String {
  let s: String = (*a).id;
  s.append ": ";
  let ts: String = ir_type_to_string (&(*a).typ);
  s.append (ts.view ());
  s
}

pub fn ir_type_param_to_string(tp: &TypeParam IrType) -> String {
  let s: String = String::from_view "'";
  s.append ((*tp).var.view ());
  let bn: i64 = (*tp).bounds.size ();
  if bn > 0 {
    s.append ": ";
    let bi: i64 = 0;
    for bi < bn {
      if bi > 0 {
        s.append " + ";
      }
      let b: IrType = (*tp).bounds.get bi;
      let bs: String = ir_type_to_string (&b);
      s.append (bs.view ());
      bi <- bi + 1;
    }
  }
  s
}

pub fn ir_type_to_string(t: &IrType) -> String {
  match (*t).data {
    app_t a => {
      let s: String = if a.fun.is_null () {
        String::from_view ""
      } else {
        ir_type_to_string (a.fun.get ())
      };
      s.append " ";
      if !(a.arg.is_null ()) {
        let arg_ptr: &IrType = a.arg.get ();
        let needs_parens: bool = arg_needs_parens arg_ptr;
        if needs_parens {
          s.append "(";
        }
        let as_: String = ir_type_to_string arg_ptr;
        s.append (as_.view ());
        if needs_parens {
          s.append ")";
        }
      }
      s
    },
    array_t a => {
      let s: String = String::from_view "[";
      if !(a.elem.is_null ()) {
        let es: String = ir_type_to_string (a.elem.get());
        s.append (es.view ());
      }
      s.append ", ";
      let ns: String = i64_to_string a.size;
      s.append (ns.view ());
      s.append "]";
      s
    },
    exist_var_t id => {
      let s: String = String::from_view "^";
      let ns: String = i64_to_string id;
      s.append (ns.view ());
      s
    },
    forall_t _ => {
      let s: String = String::from_view "forall [";
      let tps: Vector (TypeParam IrType) = IrType::forall_type_params t;
      let n: i64 = tps.size ();
      let i: i64 = 0;
      for i < n {
        if i > 0 {
          s.append ", ";
        }
        let tp: TypeParam IrType = tps.get i;
        let tps_str: String = ir_type_param_to_string (&tp);
        s.append (tps_str.view ());
        i <- i + 1;
      }
      s.append "] ";
      let body: IrType = IrType::forall_body t;
      let bs: String = ir_type_to_string (&body);
      s.append (bs.view ());
      s
    },
    fun_t f => {
      let s: String = String::from_view "";
      if !(f.arg.is_null ()) {
        let arg_ptr: &IrType = f.arg.get ();
        let needs_parens: bool = fun_arg_needs_parens arg_ptr;
        if needs_parens {
          s.append "(";
        }
        let as_: String = ir_type_to_string arg_ptr;
        s.append (as_.view ());
        if needs_parens {
          s.append ")";
        }
      }
      s.append " -> ";
      if !(f.ret.is_null ()) {
        let rs: String = ir_type_to_string (f.ret.get());
        s.append (rs.view ());
      }
      s
    },
    lambda_t l => {
      let s: String = String::from_view "fun (";
      s.append (l.var.view ());
      s.append ") (";
      if !(l.body.is_null ()) {
        let bs: String = ir_type_to_string (l.body.get());
        s.append (bs.view ());
      }
      s.append ")";
      s
    },
    mu_t m => {
      let s: String = String::from_view "mu '";
      s.append (m.var.view ());
      s.append ". ";
      if !(m.body.is_null ()) {
        let bs: String = ir_type_to_string (m.body.get());
        s.append (bs.view ());
      }
      s
    },
    name_t n => n,
    struct_t fields => {
      let s: String = String::from_view "struct{";
      let i: i64 = 0;
      let n: i64 = fields.size ();
      for i < n {
        if i > 0 {
          s.append ", ";
        }
        let f: NamedType IrType = fields.get i;
        let fs: String = ir_struct_field_to_string (&f);
        s.append (fs.view ());
        i <- i + 1;
      }
      s.append "}";
      s
    },
    tuple_t elems => {
      let s: String = String::from_view "(";
      let i: i64 = 0;
      let n: i64 = elems.size ();
      for i < n {
        if i > 0 {
          s.append ", ";
        }
        let e: IrType = elems.get i;
        let es: String = ir_type_to_string (&e);
        s.append (es.view ());
        i <- i + 1;
      }
      s.append ")";
      s
    },
    variant_t tags => {
      let s: String = String::from_view "variant{";
      let i: i64 = 0;
      let n: i64 = tags.size ();
      for i < n {
        if i > 0 {
          s.append ", ";
        }
        let tag: NamedType IrType = tags.get i;
        let ts: String = ir_variant_tag_to_string (&tag);
        s.append (ts.view ());
        i <- i + 1;
      }
      s.append "}";
      s
    },
    var_t v => {
      let tick: String = String::from_view "'";
      if v.empty () || v.starts_with (&tick) {
        v
      } else {
        let s: String = String::from_view "'";
        s.append (v.view ());
        s
      }
    }
  }
}

pub fn equals_type_vec(a: &Vector IrType, b: &Vector IrType) -> bool {
  let n: i64 = a.size ();
  if n != b.size () {
    return false
  }
  let ok: bool = true;
  let i: i64 = 0;
  for i < n && ok {
    let ea: IrType = a.get i;
    let eb: IrType = b.get i;
    if !(ir_type_equals (&ea, &eb)) {
      ok <- false;
    }
    i <- i + 1;
  }
  ok
}

pub fn equals_named_type_vec(a: &Vector (NamedType IrType), b: &Vector (NamedType IrType)) -> bool {
  let n: i64 = a.size ();
  if n != b.size () {
    return false
  }
  let ok: bool = true;
  let i: i64 = 0;
  for i < n && ok {
    let fa: NamedType IrType = a.get i;
    let fb: NamedType IrType = b.get i;
    if fa.id != fb.id || !(ir_type_equals (fa.typ.get(), fb.typ.get())) {
      ok <- false;
    }
    i <- i + 1;
  }
  ok
}

pub fn count_type_vars(kind: &IrKind) -> i64 {
  match *kind {
    arrow_kind ak => 1 + count_type_vars (ak.right.get ()),
    type_kind _ => 0
  }
}

pub fn ir_vec_contains_str(v: &Vector String, target: &String) -> bool {
  let n: i64 = v.size ();
  let i: i64 = 0;
  let found: bool = false;
  for i < n && !found {
    let s: String = v.get i;
    if s == *target {
      found <- true;
    }
    i <- i + 1;
  }
  found
}

fn collect_free_type_vars(t: &IrType, bound: &Set String, out: &Set String) -> () {
  match (*t).data {
    var_t v => {
      if !(bound.contains (&v)) {
        let _: bool = out.insert v;
        ()
      }
    },
    app_t a => {
      collect_free_type_vars (a.fun.get (), bound, out);
      collect_free_type_vars (a.arg.get (), bound, out);
    },
    fun_t f => {
      collect_free_type_vars (f.arg.get (), bound, out);
      collect_free_type_vars (f.ret.get (), bound, out);
    },
    forall_t fa => {
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      for bi < bn {
        let b: IrType = fa.param.bounds.get bi;
        collect_free_type_vars (&b, bound, out);
        bi <- bi + 1;
      }
      let next_bound: Set String = *bound;
      let _: bool = next_bound.insert fa.param.var;
      collect_free_type_vars (fa.body.get (), &next_bound, out);
    },
    lambda_t l => {
      let next_bound: Set String = *bound;
      let _: bool = next_bound.insert l.var;
      collect_free_type_vars (l.body.get (), &next_bound, out);
    },
    mu_t m => {
      let next_bound: Set String = *bound;
      let _: bool = next_bound.insert m.var;
      collect_free_type_vars (m.body.get (), &next_bound, out);
    },
    struct_t fields => {
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType IrType = fields.get i;
        collect_free_type_vars (f.typ.get (), bound, out);
        i <- i + 1;
      }
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType = elems.get i;
        collect_free_type_vars (&e, bound, out);
        i <- i + 1;
      }
    },
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType IrType = tags.get i;
        collect_free_type_vars (tag.typ.get (), bound, out);
        i <- i + 1;
      }
    },
    array_t arr => { collect_free_type_vars (arr.elem.get (), bound, out); },
    _ => ()
  }
}

fn pick_fresh_binder(t: &IrType, binder_var: &String, source: &IrType, target_free: &Set String) -> String {
  let used: Set String = *target_free;
  let empty_b: Set String = Set::mk [String] ();
  collect_free_type_vars (t, &empty_b, &used);
  let _: bool = used.insert (*binder_var);
  match (*source).data {
    var_t v => {
      let _: bool = used.insert v;
      ()
    },
    _ => ()
  }
  let c: i8 = 'a';
  for c <= 'z' {
    let s: String = String::from_char c;
    if !(used.contains (&s)) {
      return s;
    }
    c <- c + 1;
  }
  let idx: i64 = 0;
  for true {
    let s: String = String::from_view "t";
    let is: String = i64_to_string idx;
    s.append (is.view ());
    if !(used.contains (&s)) {
      return s;
    }
    idx <- idx + 1;
  }
  String::from_view "t0"
}

pub fn ir_substitute_type(t: &IrType, source: &IrType, target: &IrType) -> IrType {
  if ir_type_equals (t, source) {
    return *target;
  }
  match (*t).data {
    forall_t fa => {
      let v: String = fa.param.var;
      let is_same: bool = match (*source).data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same {
        let new_bounds: Vector IrType = Vector::mk [IrType] ();
        let bn: i64 = fa.param.bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType = fa.param.bounds.get bi;
          new_bounds.push_back (ir_substitute_type (&b, source, target));
          bi <- bi + 1;
        }
        let tp: TypeParam IrType = struct { var = v, kind = fa.param.kind, bounds = new_bounds };
        return IrType::new_forall (tp, *(fa.body.get ()));
      }
      let target_free: Set String = Set::mk [String] ();
      let empty_b: Set String = Set::mk [String] ();
      collect_free_type_vars (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh: String = pick_fresh_binder (t, &v, source, &target_free);
        let v_type: IrType = IrType::new_var v;
        let f_type: IrType = IrType::new_var fresh;
        let final_bounds: Vector IrType = Vector::mk [IrType] ();
        let bn: i64 = fa.param.bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType = fa.param.bounds.get bi;
          let rb: IrType = ir_substitute_type (&b, &v_type, &f_type);
          final_bounds.push_back (ir_substitute_type (&rb, source, target));
          bi <- bi + 1;
        }
        let renamed_body: IrType = ir_substitute_type (fa.body.get (), &v_type, &f_type);
        let tp: TypeParam IrType = struct { var = fresh, kind = fa.param.kind, bounds = final_bounds };
        return IrType::new_forall (tp, ir_substitute_type (&renamed_body, source, target));
      }
      let new_bounds: Vector IrType = Vector::mk [IrType] ();
      let bn: i64 = fa.param.bounds.size ();
      let bi: i64 = 0;
      for bi < bn {
        let b: IrType = fa.param.bounds.get bi;
        new_bounds.push_back (ir_substitute_type (&b, source, target));
        bi <- bi + 1;
      }
      let tp: TypeParam IrType = struct { var = v, kind = fa.param.kind, bounds = new_bounds };
      IrType::new_forall (tp, ir_substitute_type (fa.body.get (), source, target))
    },
    lambda_t l => {
      let v: String = l.var;
      let is_same: bool = match (*source).data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same { return *t; }
      let target_free: Set String = Set::mk [String] ();
      let empty_b: Set String = Set::mk [String] ();
      collect_free_type_vars (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh: String = pick_fresh_binder (t, &v, source, &target_free);
        let v_type: IrType = IrType::new_var v;
        let f_type: IrType = IrType::new_var fresh;
        let renamed_body: IrType = ir_substitute_type (l.body.get (), &v_type, &f_type);
        return IrType::new_lambda (fresh, l.kind, ir_substitute_type (&renamed_body, source, target));
      }
      IrType::new_lambda (v, l.kind, ir_substitute_type (l.body.get (), source, target))
    },
    mu_t m => {
      let v: String = m.var;
      let is_same: bool = match (*source).data {
        var_t sv => sv == v,
        _ => false
      };
      if is_same { return *t; }
      let target_free: Set String = Set::mk [String] ();
      let empty_b: Set String = Set::mk [String] ();
      collect_free_type_vars (target, &empty_b, &target_free);
      if target_free.contains (&v) {
        let fresh: String = pick_fresh_binder (t, &v, source, &target_free);
        let v_type: IrType = IrType::new_var v;
        let f_type: IrType = IrType::new_var fresh;
        let renamed_body: IrType = ir_substitute_type (m.body.get (), &v_type, &f_type);
        return IrType::new_mu (fresh, m.kind, ir_substitute_type (&renamed_body, source, target));
      }
      IrType::new_mu (v, m.kind, ir_substitute_type (m.body.get (), source, target))
    },
    app_t a => IrType::new_app (
      ir_substitute_type (a.fun.get (), source, target),
      ir_substitute_type (a.arg.get (), source, target)
    ),
    fun_t f => IrType::new_fun (
      ir_substitute_type (f.arg.get (), source, target),
      ir_substitute_type (f.ret.get (), source, target)
    ),
    array_t arr => IrType::new_array (
      ir_substitute_type (arr.elem.get (), source, target),
      arr.size
    ),
    struct_t fields => {
      let out: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType IrType = fields.get i;
        out.push_back (struct {
          id = f.id,
          typ = SharedPtr::make_shared [IrType] (ir_substitute_type (f.typ.get (), source, target))
        });
        i <- i + 1;
      }
      IrType::new_struct out
    },
    tuple_t elems => {
      let out: Vector IrType = Vector::mk [IrType] ();
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType = elems.get i;
        out.push_back (ir_substitute_type (&e, source, target));
        i <- i + 1;
      }
      IrType::new_tuple out
    },
    variant_t tags => {
      let out: Vector (NamedType IrType) = Vector::mk [NamedType IrType] ();
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType IrType = tags.get i;
        out.push_back (struct {
          id = tag.id,
          typ = SharedPtr::make_shared [IrType] (ir_substitute_type (tag.typ.get (), source, target))
        });
        i <- i + 1;
      }
      IrType::new_variant out
    },
    _ => *t
  }
}

pub fn ir_named_type_equals(a: &NamedType IrType, b: &NamedType IrType) -> bool {
  (*a).id == (*b).id && ir_type_equals ((*a).typ.get (), (*b).typ.get ())
}

pub fn ir_type_param_equals(a: &TypeParam IrType, b: &TypeParam IrType) -> bool {
  (*a).var == (*b).var &&
  ir_kind_equals (&(*a).kind, &(*b).kind) &&
  equals_type_vec (&(*a).bounds, &(*b).bounds)
}

pub fn ir_type_fields(t: &IrType) -> Vector (NamedType IrType) {
  match (*t).data {
    struct_t fields => fields,
    _ => Vector::mk [NamedType IrType] ()
  }
}

pub fn ir_type_elems(t: &IrType) -> Vector IrType {
  match (*t).data {
    tuple_t elems => elems,
    _ => Vector::mk [IrType] ()
  }
}

pub fn ir_type_tags(t: &IrType) -> Vector (NamedType IrType) {
  match (*t).data {
    variant_t tags => tags,
    _ => Vector::mk [NamedType IrType] ()
  }
}

pub fn ir_type_field_ids(t: &IrType) -> Vector String {
  let fields: Vector (NamedType IrType) = ir_type_fields t;
  let out: Vector String = Vector::mk [String] ();
  let n: i64 = fields.size ();
  let i: i64 = 0;
  for i < n {
    let f: NamedType IrType = fields.get i;
    out.push_back f.id;
    i <- i + 1;
  }
  out
}

pub fn ir_type_tag_ids(t: &IrType) -> Vector String {
  let tags: Vector (NamedType IrType) = ir_type_tags t;
  let out: Vector String = Vector::mk [String] ();
  let n: i64 = tags.size ();
  let i: i64 = 0;
  for i < n {
    let tag: NamedType IrType = tags.get i;
    out.push_back tag.id;
    i <- i + 1;
  }
  out
}

pub fn ir_apply_types(fun: IrType, args: &Vector IrType) -> IrType {
  let res: IrType = fun;
  let n: i64 = args.size ();
  let i: i64 = 0;
  for i < n {
    let arg: IrType = args.get i;
    res <- IrType::new_app (res, arg);
    i <- i + 1;
  }
  res
}

pub fn ir_forall_vars(params: &Vector (TypeParam IrType), body: IrType) -> IrType {
  let res: IrType = body;
  let i: i64 = params.size () - 1;
  for i >= 0 {
    let p: TypeParam IrType = params.get i;
    res <- IrType::new_forall (p, res);
    i <- i - 1;
  }
  res
}

pub fn ir_lambda_vars(params: &Vector (TypeParam IrType), body: IrType) -> IrType {
  let res: IrType = body;
  let i: i64 = params.size () - 1;
  for i >= 0 {
    let p: TypeParam IrType = params.get i;
    res <- IrType::new_lambda (p.var, p.kind, res);
    i <- i - 1;
  }
  res
}

pub fn ir_get_free_type_vars(t: &IrType) -> Vector (TypeParam IrType) {
  let bound: Set String = Set::mk [String] ();
  let free: Set String = Set::mk [String] ();
  collect_free_type_vars (t, &bound, &free);
  let out: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
  let keys: Vector String = free.values ();
  let n: i64 = keys.size ();
  let i: i64 = 0;
  for i < n {
    let v: String = keys.get i;
    out.push_back (struct {
      var = v,
      kind = IrKind::new_type (),
      bounds = Vector::mk [IrType] ()
    });
    i <- i + 1;
  }
  out
}

pub fn ir_quantify_type(t: IrType) -> IrType {
  let free_vars: Vector (TypeParam IrType) = ir_get_free_type_vars (&t);
  ir_forall_vars (&free_vars, t)
}

pub fn ir_operator_type(id: &String) -> IrType {
  let tv_a: IrType = IrType::new_var (String::from_view "a");
  let tp_a: TypeParam IrType = struct {
    var = String::from_view "a",
    kind = IrKind::new_type (),
    bounds = Vector::mk [IrType] ()
  };
  let bool_t: IrType = IrType::new_name (String::from_view "bool");
  let pair_a: Vector IrType = Vector::mk [IrType] ();
  pair_a.push_back tv_a;
  pair_a.push_back tv_a;
  let pair_bool: Vector IrType = Vector::mk [IrType] ();
  pair_bool.push_back bool_t;
  pair_bool.push_back bool_t;

  if *id == String::from_view "||" || *id == String::from_view "&&" {
    return IrType::new_fun (IrType::new_tuple pair_bool, bool_t)
  }
  if *id == String::from_view "!=" || *id == String::from_view "==" ||
     *id == String::from_view ">" || *id == String::from_view ">=" ||
     *id == String::from_view "<" || *id == String::from_view "<=" {
    return IrType::new_forall (tp_a, IrType::new_fun (IrType::new_tuple pair_a, bool_t))
  }
  if *id == String::from_view "+" || *id == String::from_view "-" ||
     *id == String::from_view "*" || *id == String::from_view "/" {
    return IrType::new_forall (tp_a, IrType::new_fun (IrType::new_tuple pair_a, tv_a))
  }
  if *id == String::from_view "!" {
    return IrType::new_fun (bool_t, bool_t)
  }
  IrType::new_tuple (Vector::mk [IrType] ())
}
