implements bapel.compiler.ts

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

pub fn ts_match_type ['m: Region, 'r: Region](
  mod_reg: RegionHandle 'm,
  pattern: &IrType 'm,
  target: &IrType 'm,
  vars: &Set 'r stl::string,
  subs: &Map 'r stl::string (IrType 'm)
) -> bool {
  match pattern.data {
    var_t pv => {
      let pvs: stl::string = stl::string::from_view (pv.view ());
      if vars.contains (&pvs) {
        let opt_s: Optional (IrType 'm) = subs.get (&pvs);
        if opt_s.has_value () {
          let existing: IrType 'm = opt_s.get_value ();
          return existing.equals target;
        }
        subs.insert (pvs, *target);
        return true;
      }
      match target.data {
        var_t tv => pv == tv,
        _ => false
      }
    },
    name_t pn => match target.data {
      name_t tn => pn == tn,
      _ => false
    },
    mu_t pm => match target.data {
      mu_t tm => {
        if !ir_kind_equals (&(pm.kind), &(tm.kind)) { return false; }
        let mu_name: stl::string = stl::string::from_view "__mu";
        let mu_var: IrType 'm = IrType::new_var (String::from_view (mod_reg, "__mu"));
        let pmv: stl::string = stl::string::from_view (pm.var.view ());
        let tmv: stl::string = stl::string::from_view (tm.var.view ());
        let p_body: IrType 'm = IrType::substitute_var (pm.body.as_raw (), mod_reg, &pmv, &mu_var);
        let t_body: IrType 'm = IrType::substitute_var (tm.body.as_raw (), mod_reg, &tmv, &mu_var);
        ts_match_type ['m] (mod_reg, &p_body, &t_body, vars, subs)
      },
      _ => false
    },
    app_t pa => match target.data {
      app_t ta => {
        if !ts_match_type ['m] (mod_reg, pa.fun.as_raw (), ta.fun.as_raw (), vars, subs) { return false; }
        ts_match_type ['m] (mod_reg, pa.arg.as_raw (), ta.arg.as_raw (), vars, subs)
      },
      _ => false
    },
    tuple_t pe => match target.data {
      tuple_t te => {
        let n: i64 = pe.size ();
        if n != te.size () { return false; }
        let i: i64 = 0;
        let ok: bool = true;
        for i < n && ok {
          let a: IrType 'm = pe.get i;
          let b: IrType 'm = te.get i;
          if !ts_match_type ['m] (mod_reg, &a, &b, vars, subs) {
            ok <- false;
          }
          i <- i + 1;
        }
        ok
      },
      _ => false
    },
    struct_t pf => match target.data {
      struct_t tf => {
        let n: i64 = pf.size ();
        if n != tf.size () { return false; }
        let i: i64 = 0;
        let ok: bool = true;
        for i < n && ok {
          let a: NamedType 'm (IrType 'm) = pf.get i;
          let b: NamedType 'm (IrType 'm) = tf.get i;
          if a.id != b.id || !ts_match_type ['m] (mod_reg, a.typ.as_raw (), b.typ.as_raw (), vars, subs) {
            ok <- false;
          }
          i <- i + 1;
        }
        ok
      },
      _ => false
    },
    fun_t pf => match target.data {
      fun_t tf => {
        if !ts_match_type ['m] (mod_reg, pf.arg.as_raw (), tf.arg.as_raw (), vars, subs) { return false; }
        ts_match_type ['m] (mod_reg, pf.ret.as_raw (), tf.ret.as_raw (), vars, subs)
      },
      _ => false
    },
    _ => pattern.equals target
  }
}

pub type ContextNode ['m: Region, 'r: Region] = struct {
  bind: Binding 'm,
  next: 'r.Ptr (ContextNode 'm 'r)
}

pub type Context ['m: Region, 'r: Region] = struct {
  mod_reg: RegionHandle 'm,
  reg: RegionHandle 'r,
  head: 'r.Ptr (ContextNode 'm 'r),
  aliases: Map 'r stl::string (AliasBindData 'm),
  consts: Map 'r stl::string (ConstBindData 'm),
  traits: Map 'r stl::string (TraitBindData 'm),
  global_terms: Map 'r stl::string (IrType 'm),
  trait_impls: Vec 'r (TraitImplBindData 'm),
  mu_aliases: Vec 'r (AliasBindData 'm),
  size_val: i64,
  tvar_gen: i64
}

impl ['m: Region, 'r: Region] Context 'm 'r {
  fn empty(mod_reg: RegionHandle 'm, reg: RegionHandle 'r) -> Context 'm 'r {
    struct {
      mod_reg = mod_reg,
      reg = reg,
      head = RegionPtr::unset ['r, ContextNode 'm 'r] (),
      aliases = Map::mk ['r, stl::string, AliasBindData 'm] reg,
      consts = Map::mk ['r, stl::string, ConstBindData 'm] reg,
      traits = Map::mk ['r, stl::string, TraitBindData 'm] reg,
      global_terms = Map::mk ['r, stl::string, IrType 'm] reg,
      trait_impls = Vec::mk ['r, TraitImplBindData 'm] reg,
      mu_aliases = Vec::mk ['r, AliasBindData 'm] reg,
      size_val = 0,
      tvar_gen = 0
    }
  }

  fn is_empty(self: &Self) -> bool {
    self.size_val == 0
  }

  fn size(self: &Self) -> i64 {
    self.size_val
  }

  fn add_bind_unchecked(self: &Self, b: Binding 'm) -> Context 'm 'r {
    match b {
      alias_bind ad => {
        let m: Map 'r stl::string (AliasBindData 'm) = self.aliases;
        m.insert (ad.name, ad);
        match ad.typ.data {
          mu_t _ => {
            let mu_v: Vec 'r (AliasBindData 'm) = self.mu_aliases;
            mu_v.push ad;
            ()
          },
          _ => ()
        }
        let out: Context 'm 'r = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      const_bind cd => {
        let m: Map 'r stl::string (ConstBindData 'm) = self.consts;
        m.insert (cd.name, cd);
        let out: Context 'm 'r = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      trait_bind td => {
        let m: Map 'r stl::string (TraitBindData 'm) = self.traits;
        m.insert (td.name, td);
        let out: Context 'm 'r = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      term_decl_bind td => {
        let m: Map 'r stl::string (IrType 'm) = self.global_terms;
        m.insert (td.name, td.typ);
        let out: Context 'm 'r = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      trait_impl_bind ti => {
        let v: Vec 'r (TraitImplBindData 'm) = self.trait_impls;
        v.push ti;
        let out: Context 'm 'r = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      _ => ()
    }
    let node: ContextNode 'm 'r = struct {
      bind = b,
      next = self.head
    };
    let out: Context 'm 'r = *self;
    let ptr: 'r.MutPtr (ContextNode 'm 'r) = self.reg.alloc node;
    out.head <- ptr.as_ptr ();
    out.size_val <- self.size_val + 1;
    out
  }

  fn lookup_alias(self: &Self, name: &stl::string) -> Optional (AliasBindData 'm) {
    let m: Map 'r stl::string (AliasBindData 'm) = self.aliases;
    m.get name
  }

  fn contains_alias(self: &Self, name: &stl::string) -> bool {
    let m: Map 'r stl::string (AliasBindData 'm) = self.aliases;
    m.contains name
  }

  fn lookup_region_parent(self: &Self, name: &stl::string) -> Optional stl::string {
    let cur: 'r.Ptr (ContextNode 'm 'r) = self.head;
    for cur.is_set () {
      match cur.bind {
        region_bind rb => {
          if rb.name == *name {
            return Optional::make_optional [stl::string] rb.parent;
          }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    if name.view () == "Global" {
      return Optional::make_optional [stl::string] (stl::string::from_view "Static");
    }
    Optional::none [stl::string] ()
  }

  fn is_region_in_scope(self: &Self, name: &stl::string) -> bool {
    if name.view () == "Static" || name.view () == "Global" {
      return true;
    }
    let opt_p: Optional stl::string = self.lookup_region_parent name;
    if opt_p.has_value () { return true; }
    let opt_tp: Optional (TypeParamBindData 'm) = self.lookup_type_param name;
    if opt_tp.has_value () {
      let tp: TypeParamBindData 'm = opt_tp.get_value ();
      return tp.kind.is_region_kind ();
    }
    false
  }

  fn region_outlives(self: &Self, a: &stl::string, b: &stl::string) -> bool {
    if *a == *b || a.view () == "Static" {
      return true;
    }
    let cur: stl::string = *b;
    let steps: i64 = 0;
    for steps < 64 {
      let opt_p: Optional stl::string = self.lookup_region_parent (&cur);
      if !(opt_p.has_value ()) { return false; }
      let parent: stl::string = opt_p.get_value ();
      if parent == *a { return true; }
      cur <- parent;
      steps <- steps + 1;
    }
    false
  }

  fn region_join(self: &Self, a: &stl::string, b: &stl::string) -> Optional stl::string {
    if *a == *b {
      return Optional::make_optional [stl::string] (*a);
    }
    if self.region_outlives (a, b) {
      return Optional::make_optional [stl::string] (*b);
    }
    if self.region_outlives (b, a) {
      return Optional::make_optional [stl::string] (*a);
    }
    Optional::none [stl::string] ()
  }

  fn lookup_const(self: &Self, name: &stl::string) -> Optional (ConstBindData 'm) {
    let opt_rp: Optional stl::string = self.lookup_region_parent name;
    if opt_rp.has_value () {
      let cbd: ConstBindData 'm = struct { name = *name, kind = IrKind::new_region () };
      return Optional::make_optional [ConstBindData 'm] cbd;
    }
    let m: Map 'r stl::string (ConstBindData 'm) = self.consts;
    m.get name
  }

  fn contains_const(self: &Self, name: &stl::string) -> bool {
    let opt_rp: Optional stl::string = self.lookup_region_parent name;
    if opt_rp.has_value () { return true; }
    let m: Map 'r stl::string (ConstBindData 'm) = self.consts;
    m.contains name
  }

  fn lookup_trait(self: &Self, name: &stl::string) -> Optional (TraitBindData 'm) {
    let m: Map 'r stl::string (TraitBindData 'm) = self.traits;
    m.get name
  }

  fn contains_trait(self: &Self, name: &stl::string) -> bool {
    let m: Map 'r stl::string (TraitBindData 'm) = self.traits;
    m.contains name
  }

  fn lookup_type_param(self: &Self, tvar: &stl::string) -> Optional (TypeParamBindData 'm) {
    let res: Optional (TypeParamBindData 'm) = Optional::none [TypeParamBindData 'm] ();
    let cur: 'r.Ptr (ContextNode 'm 'r) = self.head;
    for cur.is_set () && !(res.has_value ()) {
      match cur.bind {
        type_param_bind tp => {
          if tp.name == *tvar {
            res <- Optional::make_optional [TypeParamBindData 'm] tp;
          }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    res
  }

  fn contains_type_param(self: &Self, tvar: &stl::string) -> bool {
    let opt: Optional (TypeParamBindData 'm) = self.lookup_type_param tvar;
    opt.has_value ()
  }

  fn contains_type_param_in_scope(self: &Self, tvar: &stl::string) -> bool {
    let found: bool = false;
    let done: bool = false;
    let cur: 'r.Ptr (ContextNode 'm 'r) = self.head;
    for cur.is_set () && !done {
      match cur.bind {
        scope_bind _ => { done <- true; () },
        type_param_bind tp => {
          if tp.name == *tvar {
            found <- true;
            done <- true;
          }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    found
  }

  fn lookup_term(self: &Self, name: &stl::string) -> Optional (IrType 'm) {
    let cur: 'r.Ptr (ContextNode 'm 'r) = self.head;
    for cur.is_set () {
      match cur.bind {
        term_def_bind td => {
          if td.name == *name { return Optional::make_optional [IrType 'm] td.typ; }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    let m: Map 'r stl::string (IrType 'm) = self.global_terms;
    m.get name
  }

  fn contains_term_decl_in_scope(self: &Self, name: &stl::string) -> bool {
    let m: Map 'r stl::string (IrType 'm) = self.global_terms;
    m.contains name
  }

  fn contains_term_def_in_scope(self: &Self, name: &stl::string) -> bool {
    let found: bool = false;
    let done: bool = false;
    let cur: 'r.Ptr (ContextNode 'm 'r) = self.head;
    for cur.is_set () && !done {
      match cur.bind {
        scope_bind _ => { done <- true; () },
        term_def_bind td => {
          if td.name == *name {
            found <- true;
            done <- true;
          }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    found
  }

  fn lookup_scope_level(self: &Self) -> i64 {
    let lvl: i64 = 0;
    let done: bool = false;
    let cur: 'r.Ptr (ContextNode 'm 'r) = self.head;
    for cur.is_set () && !done {
      match cur.bind {
        scope_bind s => {
          lvl <- s.level;
          done <- true;
        },
        _ => ()
      }
      cur <- cur.next;
    }
    lvl
  }

  fn lookup_trait_impl(self: &Self, trait_type: &IrType 'm, type_name: &IrType 'm) -> Optional (TraitImplBindData 'm) {
    let v: Vec 'r (TraitImplBindData 'm) = self.trait_impls;
    let idx: i64 = v.size () - 1;
    for idx >= 0 {
      let ti: TraitImplBindData 'm = v.get idx;
      let vars: Set 'r stl::string = Set::mk ['r, stl::string] self.reg;
      let n: i64 = ti.type_params.size ();
      let i: i64 = 0;
      for i < n {
        let tp: TypeParam 'm (IrType 'm) = ti.type_params.get i;
        vars.insert (stl::string::from_view (tp.var.view ()));
        i <- i + 1;
      }
      let subs: Map 'r stl::string (IrType 'm) = Map::mk ['r, stl::string, IrType 'm] self.reg;
      if ts_match_type ['m, 'r] (self.mod_reg, &(ti.trait_type), trait_type, &vars, &subs) &&
         ts_match_type ['m, 'r] (self.mod_reg, &(ti.type_name), type_name, &vars, &subs) {
        return Optional::make_optional [TraitImplBindData 'm] ti;
      }
      idx <- idx - 1;
    }
    Optional::none [TraitImplBindData 'm] ()
  }

  fn enter_scope(self: &Self) -> Context 'm 'r {
    let lvl: i64 = self.lookup_scope_level ();
    self.add_bind_unchecked (Binding::new_scope (lvl + 1))
  }

  fn add_tvar(self: &Self, name: stl::string) -> Context 'm 'r {
    self.add_bind_unchecked (Binding::new_tvar (self.mod_reg, name))
  }

  fn enter_function(self: &Self, type_params: &Vec 'm (TypeParam 'm (IrType 'm)), args: &Vec 'm (FunctionArg 'm)) -> Context 'm 'r {
    let c: Context 'm 'r = self.enter_scope ();
    let tn: i64 = type_params.size ();
    let ti: i64 = 0;
    for ti < tn {
      let tp: TypeParam 'm (IrType 'm) = type_params.get ti;
      c <- c.add_bind_unchecked (Binding::new_type_param (stl::string::from_view (tp.var.view ()), tp.kind, tp.bounds));
      ti <- ti + 1;
    }
    let an: i64 = args.size ();
    let ai: i64 = 0;
    for ai < an {
      let a: FunctionArg 'm = args.get ai;
      c <- c.add_bind_unchecked (Binding::new_term_def (stl::string::from_view (a.id.view ()), a.typ));
      ai <- ai + 1;
    }
    c
  }

  fn gen_fresh_var_name(self: &Self) -> (stl::string, i64) {
    let alphabet: stl::string = stl::string::from_view "abcdefghijklmnopqrstuvwxyz";
    let found: stl::string = stl::string::from_view "";
    let i: i64 = 0;
    for i < 26 && found.empty () {
      let cand: stl::string = alphabet.substr (i, 1);
      if !self.contains_type_param (&cand) {
        found <- cand;
      }
      i <- i + 1;
    }
    if !(found.empty ()) {
      return (found, self.tvar_gen);
    }
    let gen: i64 = self.tvar_gen;
    let name: stl::string = stl::string::from_view "ꞇ";
    let gs: stl::string = i64_to_string gen;
    name.append (gs.view ());
    (name, gen + 1)
  }

  fn add_fresh_forall_unique(self: &Self, typ: &IrType 'm) -> (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) {
    match typ.data {
      forall_t fa => {
        let gen: i64 = self.tvar_gen;
        let fresh_name: stl::string = stl::string::from_view "ꞇ";
        let gs: stl::string = i64_to_string gen;
        fresh_name.append (gs.view ());
        let fresh_var: IrType 'm = IrType::new_var (String::from_view (self.mod_reg, fresh_name.view ()));
        let fav: stl::string = stl::string::from_view (fa.param.var.view ());
        let new_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] self.mod_reg;
        let bn: i64 = fa.param.bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType 'm = fa.param.bounds.get bi;
          new_bounds.push (b.substitute_var (self.mod_reg, &fav, &fresh_var));
          bi <- bi + 1;
        }
        let tp: TypeParam 'm (IrType 'm) = struct {
          var = String::from_view (self.mod_reg, fresh_name.view ()),
          kind = fa.param.kind,
          bounds = new_bounds
        };
        let body: IrType 'm = IrType::substitute_var (fa.body.as_raw (), self.mod_reg, &fav, &fresh_var);
        let next_ctx: Context 'm 'r = self.add_bind_unchecked (Binding::new_type_param (stl::string::from_view (tp.var.view ()), tp.kind, tp.bounds));
        let next_ctx2: Context 'm 'r = next_ctx;
        next_ctx2.tvar_gen <- gen + 1;
        (next_ctx2, tp, body)
      },
      _ => self.add_fresh_type typ
    }
  }

  fn add_fresh_type(self: &Self, typ: &IrType 'm) -> (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) {
    match typ.data {
      forall_t fa => {
        let fres: (stl::string, i64) = self.gen_fresh_var_name ();
        let fresh_name: stl::string = fres.0;
        let fresh_var: IrType 'm = IrType::new_var (String::from_view (self.mod_reg, fresh_name.view ()));
        let fav: stl::string = stl::string::from_view (fa.param.var.view ());
        let new_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] self.mod_reg;
        let bn: i64 = fa.param.bounds.size ();
        let bi: i64 = 0;
        for bi < bn {
          let b: IrType 'm = fa.param.bounds.get bi;
          new_bounds.push (b.substitute_var (self.mod_reg, &fav, &fresh_var));
          bi <- bi + 1;
        }
        let tp: TypeParam 'm (IrType 'm) = struct {
          var = String::from_view (self.mod_reg, fresh_name.view ()),
          kind = fa.param.kind,
          bounds = new_bounds
        };
        let body: IrType 'm = IrType::substitute_var (fa.body.as_raw (), self.mod_reg, &fav, &fresh_var);
        let next_ctx: Context 'm 'r = self.add_bind_unchecked (Binding::new_type_param (stl::string::from_view (tp.var.view ()), tp.kind, tp.bounds));
        let next_ctx2: Context 'm 'r = next_ctx;
        next_ctx2.tvar_gen <- fres.1;
        (next_ctx2, tp, body)
      },
      lambda_t l => {
        let fres: (stl::string, i64) = self.gen_fresh_var_name ();
        let fresh_name: stl::string = fres.0;
        let fresh_var: IrType 'm = IrType::new_var (String::from_view (self.mod_reg, fresh_name.view ()));
        let tp: TypeParam 'm (IrType 'm) = struct {
          var = String::from_view (self.mod_reg, fresh_name.view ()),
          kind = l.kind,
          bounds = Vec::mk ['m, IrType 'm] self.mod_reg
        };
        let lv: stl::string = stl::string::from_view (l.var.view ());
        let body: IrType 'm = IrType::substitute_var (l.body.as_raw (), self.mod_reg, &lv, &fresh_var);
        let next_ctx: Context 'm 'r = self.add_bind_unchecked (Binding::new_type_param (stl::string::from_view (tp.var.view ()), tp.kind, tp.bounds));
        let next_ctx2: Context 'm 'r = next_ctx;
        next_ctx2.tvar_gen <- fres.1;
        (next_ctx2, tp, body)
      },
      mu_t m => {
        let fres: (stl::string, i64) = self.gen_fresh_var_name ();
        let fresh_name: stl::string = fres.0;
        let fresh_var: IrType 'm = IrType::new_var (String::from_view (self.mod_reg, fresh_name.view ()));
        let tp: TypeParam 'm (IrType 'm) = struct {
          var = String::from_view (self.mod_reg, fresh_name.view ()),
          kind = m.kind,
          bounds = Vec::mk ['m, IrType 'm] self.mod_reg
        };
        let mv: stl::string = stl::string::from_view (m.var.view ());
        let body: IrType 'm = IrType::substitute_var (m.body.as_raw (), self.mod_reg, &mv, &fresh_var);
        let next_ctx: Context 'm 'r = self.add_bind_unchecked (Binding::new_type_param (stl::string::from_view (tp.var.view ()), tp.kind, tp.bounds));
        let next_ctx2: Context 'm 'r = next_ctx;
        next_ctx2.tvar_gen <- fres.1;
        (next_ctx2, tp, body)
      },
      _ => {
        let empty_tp: TypeParam 'm (IrType 'm) = struct {
          var = String::from_view (self.mod_reg, ""),
          kind = IrKind::new_type (),
          bounds = Vec::mk ['m, IrType 'm] self.mod_reg
        };
        (*self, empty_tp, *typ)
      }
    }
  }

  fn lookup_method(self: &Self, receiver_type: &IrType 'm, method_name: &stl::string) -> (bool, stl::string, IrType 'm) {
    let empty_t: IrType 'm = IrType::new_unit ();
    let value_type: IrType 'm = *receiver_type;
    let peeling: bool = true;
    for peeling {
      let is_ptr: bool = match value_type.data {
        app_t a => {
          let bn: stl::string = value_type.base_name ();
          if bn.view () == "Ptr" {
            value_type <- *(a.arg.as_raw ());
            true
          } else {
            false
          }
        },
        _ => false
      };
      if !is_ptr { peeling <- false; }
    }

    let opt_mu: Optional stl::string = lookup_mu_alias_name (self, &value_type);
    if opt_mu.has_value () {
      let mu_n: stl::string = opt_mu.get_value ();
      value_type <- IrType::new_name (String::from_view (self.mod_reg, mu_n.view ()));
    }

    let base_name: stl::string = value_type.base_name ();
    if !(base_name.empty ()) {
      let inh_name: stl::string = stl::string::from_view (base_name.view ());
      inh_name.append "::";
      inh_name.append (method_name.view ());
      let opt_t: Optional (IrType 'm) = self.lookup_term (&inh_name);
      if opt_t.has_value () {
        return (true, inh_name, opt_t.get_value ());
      }
    }

    match value_type.data {
      var_t v => {
        let vs: stl::string = stl::string::from_view (v.view ());
        let opt_tp: Optional (TypeParamBindData 'm) = self.lookup_type_param (&vs);
        if opt_tp.has_value () {
          let tp: TypeParamBindData 'm = opt_tp.get_value ();
          let bn: i64 = tp.bounds.size ();
          let bi: i64 = 0;
          let found: bool = false;
          let found_name: stl::string = stl::string::from_view "";
          let found_type: IrType 'm = empty_t;
          for bi < bn && !found {
            let b: IrType 'm = tp.bounds.get bi;
            let tname: stl::string = b.base_name ();
            if !(tname.empty ()) {
              let tm_name: stl::string = stl::string::from_view (tname.view ());
              tm_name.append "::";
              tm_name.append (method_name.view ());
              let opt_t: Optional (IrType 'm) = self.lookup_term (&tm_name);
              if opt_t.has_value () {
                found <- true;
                found_name <- tm_name;
                found_type <- opt_t.get_value ();
              }
            }
            bi <- bi + 1;
          }
          if found {
            return (true, found_name, found_type);
          }
        }
      },
      _ => ()
    }

    let v: Vec 'r (TraitImplBindData 'm) = self.trait_impls;
    let idx: i64 = v.size () - 1;
    for idx >= 0 {
      let ti: TraitImplBindData 'm = v.get idx;
      let vars: Set 'r stl::string = Set::mk ['r, stl::string] self.reg;
      let n: i64 = ti.type_params.size ();
      let i: i64 = 0;
      for i < n {
        let tp: TypeParam 'm (IrType 'm) = ti.type_params.get i;
        vars.insert (stl::string::from_view (tp.var.view ()));
        i <- i + 1;
      }
      let subs: Map 'r stl::string (IrType 'm) = Map::mk ['r, stl::string, IrType 'm] self.reg;
      if ts_match_type ['m, 'r] (self.mod_reg, &(ti.type_name), &value_type, &vars, &subs) {
        let tname: stl::string = ti.trait_type.base_name ();
        if !(tname.empty ()) {
          let tm_name: stl::string = stl::string::from_view (tname.view ());
          tm_name.append "::";
          tm_name.append (method_name.view ());
          let opt_t: Optional (IrType 'm) = self.lookup_term (&tm_name);
          if opt_t.has_value () {
            return (true, tm_name, opt_t.get_value ());
          }
        }
      }
      idx <- idx - 1;
    }
    (false, stl::string::from_view "", empty_t)
  }

  fn add_symbol(self: &Self, d: &IrDecl 'm) -> (Optional stl::string, Context 'm 'r) {
    match d.data {
      term_decl td => (Optional::none [stl::string] (), self.add_bind_unchecked (Binding::new_term_decl (stl::string::from_view (td.id.view ()), td.typ))),
      alias_decl ad => (Optional::none [stl::string] (), self.add_bind_unchecked (Binding::new_alias (stl::string::from_view (ad.id.view ()), ad.typ))),
      name_decl nd => (Optional::none [stl::string] (), self.add_bind_unchecked (Binding::new_const (stl::string::from_view (nd.id.view ()), nd.kind))),
      trait_decl td => {
        let c: Context 'm 'r = self.add_bind_unchecked (Binding::new_trait (stl::string::from_view (td.id.view ()), td.type_params, td.methods));
        let mn: i64 = td.methods.size ();
        let mi: i64 = 0;
        for mi < mn {
          let m: IrSignature 'm = td.methods.get mi;
          let args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] self.mod_reg;
          let an: i64 = m.args.size ();
          let ai: i64 = 0;
          for ai < an {
            let a: FunctionArg 'm = m.args.get ai;
            args.push a.typ;
            ai <- ai + 1;
          }
          let arg_t: IrType 'm = if an == 1 { args.get 0 } else { IrType::new_tuple args };
          let mt: IrType 'm = IrType::new_fun (self.mod_reg, arg_t, m.ret_type);
          let tpn: i64 = td.type_params.size ();
          let tpi: i64 = tpn - 1;
          for tpi >= 0 {
            mt <- IrType::new_forall (self.mod_reg, td.type_params.get tpi, mt);
            tpi <- tpi - 1;
          }
          let self_tp: TypeParam 'm (IrType 'm) = struct {
            var = String::from_view (self.mod_reg, "Self"),
            kind = IrKind::new_type (),
            bounds = Vec::mk ['m, IrType 'm] self.mod_reg
          };
          mt <- IrType::new_forall (self.mod_reg, self_tp, mt);
          let mname: stl::string = stl::string::from_view (td.id.view ());
          mname.append "::";
          mname.append (m.id.view ());
          c <- c.add_bind_unchecked (Binding::new_term_decl (mname, mt));
          mi <- mi + 1;
        }
        (Optional::none [stl::string] (), c)
      },
      impl_decl im => {
        let is_inherent: bool = match im.case_val {
          inherent_impl _ => true,
          trait_impl _ => false
        };
        if is_inherent {
          let bn: stl::string = im.type_name.base_name ();
          if bn.empty () {
            let err: stl::string = stl::string::from_view "invalid type for inherent impl: ";
            let ts: stl::string = im.type_name.to_string ();
            err.append (ts.view ());
            return (Optional::make_optional [stl::string] err, *self);
          }
          let c: Context 'm 'r = *self;
          let mn: i64 = im.methods.size ();
          let mi: i64 = 0;
          for mi < mn {
            let m: IrSignature 'm = im.methods.get mi;
            let mname: stl::string = stl::string::from_view (bn.view ());
            mname.append "::";
            mname.append (m.id.view ());
            let args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] self.mod_reg;
            let an: i64 = m.args.size ();
            let ai: i64 = 0;
            for ai < an {
              let a: FunctionArg 'm = m.args.get ai;
              args.push a.typ;
              ai <- ai + 1;
            }
            let arg_t: IrType 'm = if an == 1 { args.get 0 } else { IrType::new_tuple args };
          let mt: IrType 'm = IrType::new_fun (self.mod_reg, arg_t, m.ret_type);
            let m_tpn: i64 = m.type_params.size ();
            let m_tpi: i64 = m_tpn - 1;
            for m_tpi >= 0 {
              mt <- IrType::new_forall (self.mod_reg, m.type_params.get m_tpi, mt);
              m_tpi <- m_tpi - 1;
            }
            let i_tpn: i64 = im.type_params.size ();
            let i_tpi: i64 = i_tpn - 1;
            for i_tpi >= 0 {
              mt <- IrType::new_forall (self.mod_reg, im.type_params.get i_tpi, mt);
              i_tpi <- i_tpi - 1;
            }
            c <- c.add_bind_unchecked (Binding::new_term_decl (mname, mt));
            mi <- mi + 1;
          }
          return (Optional::none [stl::string] (), c);
        }
        (Optional::none [stl::string] (), self.add_bind_unchecked (Binding::new_trait_impl (im.type_params, im.trait_type, im.type_name, Vec::empty ['m, IrFunction 'm] ())))
      }
    }
  }
}
