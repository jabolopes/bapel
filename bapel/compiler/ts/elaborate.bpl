implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}

scope ['m: Region] {
fn operator_type(mod_reg: RegionHandle 'm, op: String) -> IrType 'm {
  let bool_t: IrType 'm = IrType.new_name "bool";
  let a_var: IrType 'm = IrType.new_var "a";
  let tp_a = struct (TypeParam 'm (IrType 'm)) {
    var = "a",
    kind = IrKind.new_type (),
    bounds = Vec.mk mod_reg
  };
  if op == "||" || op == "&&" {
    let args = Vec.mk mod_reg;
    args.push bool_t;
    args.push bool_t;
    return IrType.new_fun (mod_reg, IrType.new_tuple args, bool_t);
  }
  if op == "!" {
    return IrType.new_fun (mod_reg, bool_t, bool_t);
  }
  if op == "!=" || op == "==" {
    tp_a.bounds.push (IrType.new_app (mod_reg, IrType.new_name "Eq", a_var));
    let args = Vec.mk mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType.new_forall (mod_reg, tp_a, IrType.new_fun (mod_reg, IrType.new_tuple args, bool_t));
  }
  if op == ">" || op == ">=" || op == "<" || op == "<=" {
    tp_a.bounds.push (IrType.new_app (mod_reg, IrType.new_name "Ord", a_var));
    let args = Vec.mk mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType.new_forall (mod_reg, tp_a, IrType.new_fun (mod_reg, IrType.new_tuple args, bool_t));
  }
  if op == "+" || op == "-" || op == "*" || op == "/" {
    tp_a.bounds.push (IrType.new_name "Numeric");
    let args = Vec.mk mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType.new_forall (mod_reg, tp_a, IrType.new_fun (mod_reg, IrType.new_tuple args, a_var));
  }
  if op == "%" {
    tp_a.bounds.push (IrType.new_name "Integer");
    let args = Vec.mk mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType.new_forall (mod_reg, tp_a, IrType.new_fun (mod_reg, IrType.new_tuple args, a_var));
  }
  IrType.new_unit ()
}

fn alias_body_kind(reg: RegionHandle 'm, typ: &IrType 'm) -> IrKind 'm {
  match typ.data {
    lambda_t l => IrKind.new_arrow (reg, l.kind, alias_body_kind (reg, l.body.as_raw ())),
    _ => IrKind.new_type ()
  }
}
}

scope ['m: Region, 'r: Region] {
pub fn new_default_context(mod_reg: RegionHandle 'm, reg: RegionHandle 'r) -> Context 'm 'r {
  let ctx = Context.empty ['m, 'r] (mod_reg, reg);
  let k = IrKind.new_type ();

  let unit_t: IrType 'm = IrType.new_unit ();
  let bool_tags = Vec.mk mod_reg;
  let false_tag = struct (NamedType 'm (IrType 'm)) { id = "false_t", typ = mod_reg.alloc unit_t };
  let true_tag = struct (NamedType 'm (IrType 'm)) { id = "true_t", typ = mod_reg.alloc unit_t };
  bool_tags.push false_tag;
  bool_tags.push true_tag;
  ctx <- ctx.add_bind_unchecked (Binding.new_alias ("bool", IrType.new_variant bool_tags));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("i8", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("i16", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("i32", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("i64", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("u8", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("u16", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("u32", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("u64", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("f32", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("f64", k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("void", k));

  // Built-in numeric and comparison trait impls so literals and operators work
  // even in standalone modules that do not import bapel.core.
  let no_tp: Vec 'm (TypeParam 'm (IrType 'm)) = Vec.empty ();
  let no_m: Vec 'm (IrFunction 'm) = Vec.empty ();
  let num_t: IrType 'm = IrType.new_name "Numeric";
  let int_t: IrType 'm = IrType.new_name "Integer";
  let flt_t: IrType 'm = IrType.new_name "Float";
  let eq_t: IrType 'm = IrType.new_name "Eq";
  let ord_t: IrType 'm = IrType.new_name "Ord";
  let int_names = Vec.mk mod_reg;
  int_names.push "i8";
  int_names.push "i16";
  int_names.push "i32";
  int_names.push "i64";
  int_names.push "u8";
  int_names.push "u16";
  int_names.push "u32";
  int_names.push "u64";
  for nm in int_names {
    let t: IrType 'm = IrType.new_name nm;
    ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, num_t, t, no_m));
    ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, int_t, t, no_m));
    ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, IrType.new_app (mod_reg, eq_t, t), t, no_m));
    ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, IrType.new_app (mod_reg, ord_t, t), t, no_m));
  }
  let flt_names = Vec.mk mod_reg;
  flt_names.push "f32";
  flt_names.push "f64";
  for nm in flt_names {
    let t: IrType 'm = IrType.new_name nm;
    ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, num_t, t, no_m));
    ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, flt_t, t, no_m));
    ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, IrType.new_app (mod_reg, eq_t, t), t, no_m));
    ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, IrType.new_app (mod_reg, ord_t, t), t, no_m));
  }
  let bool_t: IrType 'm = IrType.new_name "bool";
  ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (no_tp, IrType.new_app (mod_reg, eq_t, bool_t), bool_t, no_m));
  let str_tp = Vec.mk mod_reg;
  str_tp.push (struct (TypeParam 'm (IrType 'm)) { var = "r", kind = IrKind.new_region (), bounds = Vec.mk mod_reg });
  str_tp.push (struct (TypeParam 'm (IrType 'm)) { var = "s", kind = IrKind.new_region (), bounds = Vec.mk mod_reg });
  let str_r = IrType.new_app (mod_reg, IrType.new_name "String", IrType.new_var "r");
  let str_s = IrType.new_app (mod_reg, IrType.new_name "String", IrType.new_var "s");
  ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (str_tp, IrType.new_app (mod_reg, eq_t, str_s), str_r, no_m));
  ctx <- ctx.add_bind_unchecked (Binding.new_trait_impl (str_tp, IrType.new_app (mod_reg, ord_t, str_s), str_r, no_m));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("true", bool_t));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("false", bool_t));

  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("||", operator_type (mod_reg, "||")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("&&", operator_type (mod_reg, "&&")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("!=", operator_type (mod_reg, "!=")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("==", operator_type (mod_reg, "==")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl (">", operator_type (mod_reg, ">")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl (">=", operator_type (mod_reg, ">=")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("<", operator_type (mod_reg, "<")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("<=", operator_type (mod_reg, "<=")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("+", operator_type (mod_reg, "+")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("-", operator_type (mod_reg, "-")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("*", operator_type (mod_reg, "*")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("/", operator_type (mod_reg, "/")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("%", operator_type (mod_reg, "%")));
  ctx <- ctx.add_bind_unchecked (Binding.new_term_decl ("!", operator_type (mod_reg, "!")));

  // Built-in region types: Static, Global :: Region; RegionHandle :: Region -> *; RegionPtr, RegionMutPtr :: Region -> * -> *
  let rk = IrKind.new_region ();
  let rhandle_k = IrKind.new_arrow (mod_reg, rk, k);
  let rptr_k = IrKind.new_arrow (mod_reg, rk, IrKind.new_arrow (mod_reg, k, k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("Static", rk));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("Global", rk));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("RegionHandle", rhandle_k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("String", rhandle_k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("RegionPtr", rptr_k));
  ctx <- ctx.add_bind_unchecked (Binding.new_const ("RegionMutPtr", rptr_k));

  ctx
}

fn is_region_arg(ctx: &Context 'm 'r, typ: &IrType 'm) -> bool {
  match typ.data {
    name_t n => {
      if n.name == "Static" || n.name == "Global" { return true; }
      match lookup_type_head_kind (ctx, typ) {
        some k => k.is_region_kind (),
        none _ => false
      }
    },
    var_t _ => match lookup_type_head_kind (ctx, typ) {
      some k => k.is_region_kind (),
      none _ => false
    },
    _ => false
  }
}

fn lookup_type_head_kind(ctx: &Context 'm 'r, head: &IrType 'm) -> Optional (IrKind 'm) {
  match head.data {
    name_t n => {
      if ctx.lookup_const &n.name is some cd {
        return Optional.some cd.kind;
      }
      if ctx.lookup_alias &n.name is some ad {
        return Optional.some (alias_body_kind (ctx.mod_reg, &ad.typ));
      }
      Optional.none ()
    },
    var_t v => {
      if ctx.lookup_type_param &v is some tp {
        return Optional.some tp.kind;
      }
      Optional.none ()
    },
    _ => Optional.none ()
  }
}

fn elaborate_param_type(
  ctx: &Context 'm 'r,
  typ: &IrType 'm,
  out_params: &Vec 'm (TypeParam 'm (IrType 'm)),
  counter: &i64
) -> IrType 'm {
  match typ.data {
    tuple_t elems => {
      let ne = Vec.mk ctx.mod_reg;
      for e in elems {
        ne.push (elaborate_param_type (ctx, &e, out_params, counter));
      }
      let out = IrType.new_tuple ne;
      out.pos <- typ.pos;
      return out;
    },
    fun_t f => {
      let a = elaborate_param_type (ctx, f.arg.as_raw (), out_params, counter);
      let r = elaborate_param_type (ctx, f.ret.as_raw (), out_params, counter);
      let out = IrType.new_fun (ctx.mod_reg, a, r);
      out.pos <- typ.pos;
      return out;
    },
    array_t arr => {
      let e = elaborate_param_type (ctx, arr.elem.as_raw (), out_params, counter);
      let out = IrType.new_array (ctx.mod_reg, e, arr.size);
      out.pos <- typ.pos;
      return out;
    },
    _ => ()
  }

  // Flatten app_t spine: head + args
  let args_rev = Vec.mk ctx.mod_reg;
  let cur = *typ;
  for cur.data is app_t a {
    args_rev.push (a.arg.get ());
    cur <- a.fun.get ();
  }
  let head = cur;
  let head_kind = match lookup_type_head_kind (ctx, &head) {
    some k => k,
    none _ => return *typ
  };
  let n_args = args_rev.size ();
  let args = Vec.mk ctx.mod_reg;
  let ri = n_args - 1;
  for ri >= 0 {
    args.push (args_rev.get ri);
    ri <- ri - 1;
  }

  let res = head;
  let ai = 0;
  let k = head_kind;
  for k is arrow_kind ak {
    let lk: IrKind 'm = ak.left.get ();
    let rk: IrKind 'm = ak.right.get ();
    if lk.is_region_kind () {
      if ai < n_args {
        let cand = args.get ai;
        if is_region_arg (ctx, &cand) {
          res <- IrType.new_app (ctx.mod_reg, res, cand);
          ai <- ai + 1;
        } else {
          let idx = *counter;
          *counter <- idx + 1;
          let sb = StringBuilder.mk ctx.mod_reg;
          format (&sb, "$r{idx}");
          let rname = sb.freeze ();
          let tp = struct (TypeParam 'm (IrType 'm)) {
            var = rname,
            kind = IrKind.new_region (),
            bounds = Vec.mk ctx.mod_reg
          };
          out_params.push tp;
          res <- IrType.new_app (ctx.mod_reg, res, IrType.new_var rname);
        }
      } else {
        let idx = *counter;
        *counter <- idx + 1;
        let sb = StringBuilder.mk ctx.mod_reg;
        format (&sb, "$r{idx}");
        let rname = sb.freeze ();
        let tp = struct (TypeParam 'm (IrType 'm)) {
          var = rname,
          kind = IrKind.new_region (),
          bounds = Vec.mk ctx.mod_reg
        };
        out_params.push tp;
        res <- IrType.new_app (ctx.mod_reg, res, IrType.new_var rname);
      }
    } else {
      if ai < n_args {
        let a_val = args.get ai;
        let elab_a = if lk.is_type_kind () {
          elaborate_param_type (ctx, &a_val, out_params, counter)
        } else {
          a_val
        };
        res <- IrType.new_app (ctx.mod_reg, res, elab_a);
        ai <- ai + 1;
      } else {
        break;
      }
    }
    k <- rk;
  }
  for ai < n_args {
    res <- IrType.new_app (ctx.mod_reg, res, args.get ai);
    ai <- ai + 1;
  }
  res.pos <- typ.pos;
  res
}

fn elaborate_term_decl_regions(ctx: &Context 'm 'r, typ: &IrType 'm) -> IrType 'm {
  let tps = Vec.mk ctx.mod_reg;
  let cur = *typ;
  let inner_ctx = *ctx;
  for cur.data is forall_t fa {
    tps.push fa.param;
    inner_ctx <- inner_ctx.add_bind_unchecked (Binding.new_type_param (fa.param.var, fa.param.kind, fa.param.bounds));
    cur <- fa.body.get ();
  }
  if cur.data is fun_t ft {
    let added = Vec.mk ctx.mod_reg;
    let counter = 0;
    let new_arg = elaborate_param_type (&inner_ctx, ft.arg.as_raw (), &added, &counter);
    if added.size () == 0 {
      return *typ;
    }
    for tp in added {
      tps.push tp;
    }
    let new_fun = IrType.new_fun (ctx.mod_reg, new_arg, ft.ret.get ());
    new_fun.pos <- cur.pos;
    return IrType.mk_forall_vars (ctx.mod_reg, &tps, new_fun);
  }
  *typ
}

pub fn elaborate_fn_regions(ctx: &Context 'm 'r, fn_val: &IrFunction 'm) -> IrFunction 'm {
  let inner_ctx = *ctx;
  for tp in fn_val.type_params {
    inner_ctx <- inner_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
  }
  let added = Vec.mk ctx.mod_reg;
  let counter = 0;
  let new_args = Vec.mk ctx.mod_reg;
  for a in fn_val.args {
    let new_t = elaborate_param_type (&inner_ctx, &a.typ, &added, &counter);
    new_args.push (struct FunctionArg { id = a.id, typ = new_t });
  }
  if added.size () == 0 {
    return *fn_val;
  }
  let new_tps = Vec.mk ctx.mod_reg;
  for tp in fn_val.type_params {
    new_tps.push tp;
  }
  for tp in added {
    new_tps.push tp;
  }
  let out = *fn_val;
  out.type_params <- new_tps;
  out.args <- new_args;
  out
}

fn elaborate_trait_decl_regions(
  ctx: &Context 'm 'r,
  trait_tps: &Vec 'm (TypeParam 'm (IrType 'm)),
  methods: &Vec 'm (IrSignature 'm)
) -> Vec 'm (IrSignature 'm) {
  let trait_ctx = *ctx;
  trait_ctx <- trait_ctx.add_bind_unchecked (Binding.new_type_param ("Self", IrKind.new_type (), Vec.mk ctx.mod_reg));
  for tp in trait_tps {
    trait_ctx <- trait_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
  }
  let out_methods = Vec.mk ctx.mod_reg;
  for m in methods {
    let inner_ctx = trait_ctx;
    for tp in m.type_params {
      inner_ctx <- inner_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
    }
    let added = Vec.mk ctx.mod_reg;
    let counter = 0;
    let new_args = Vec.mk ctx.mod_reg;
    for a in m.args {
      let new_t = elaborate_param_type (&inner_ctx, &a.typ, &added, &counter);
      new_args.push (struct FunctionArg { id = a.id, typ = new_t });
    }
    if added.size () == 0 {
      out_methods.push m;
    } else {
      let new_tps = Vec.mk ctx.mod_reg;
      for tp in m.type_params {
        new_tps.push tp;
      }
      for tp in added {
        new_tps.push tp;
      }
      let nm = m;
      nm.type_params <- new_tps;
      nm.args <- new_args;
      out_methods.push nm;
    }
  }
  out_methods
}

pub fn elaborate_decl_regions(ctx: &Context 'm 'r, d: &IrDecl 'm) -> IrDecl 'm {
  match d.data {
    term_decl td => {
      let etyp = elaborate_term_decl_regions (ctx, &td.typ);
      let nd = IrDecl.new_term (td.id, etyp, d.export_flag, d.pos);
      nd.is_extern <- d.is_extern;
      nd.module_id <- d.module_id;
      nd
    },
    trait_decl tr => {
      let emethods = elaborate_trait_decl_regions (ctx, &tr.type_params, &tr.methods);
      let nd = IrDecl.new_trait (tr.id, tr.type_params, emethods, d.export_flag, d.pos);
      nd.is_extern <- d.is_extern;
      nd.module_id <- d.module_id;
      nd
    },
    impl_decl im => {
      let emethods = elaborate_trait_decl_regions (ctx, &im.type_params, &im.methods);
      let nd = IrDecl.new_impl (im.case_val, im.type_params, im.trait_type, im.type_name, emethods, d.pos);
      nd.export_flag <- d.export_flag;
      nd.is_extern <- d.is_extern;
      nd.module_id <- d.module_id;
      nd
    },
    _ => *d
  }
}

pub fn elaborate_trait_impl_regions(ctx: &Context 'm 'r, ti: &IrTraitImpl 'm) -> IrTraitImpl 'm {
  let impl_ctx = *ctx;
  for tp in ti.type_params {
    impl_ctx <- impl_ctx.add_bind_unchecked (Binding.new_type_param (tp.var, tp.kind, tp.bounds));
  }
  let new_methods = Vec.mk ctx.mod_reg;
  let changed = false;
  for m in ti.methods {
    let em = elaborate_fn_regions (&impl_ctx, &m);
    if em.type_params.size () != m.type_params.size () {
      changed <- true;
    }
    new_methods.push em;
  }
  if !changed {
    return *ti;
  }
  let out = *ti;
  out.methods <- new_methods;
  out
}
}
