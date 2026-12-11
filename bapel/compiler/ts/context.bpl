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
  vars: &Set 'r (String 'm),
  subs: &Map 'r (String 'm) (IrType 'm)
) -> bool {
  match pattern.data {
    var_t pv => {
      if vars.contains (&pv) {
        let opt_s = subs.get (&pv);
        if opt_s.has_value () {
          let existing = opt_s.get_value ();
          return existing.equals target;
        }
        subs.insert (pv, *target);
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
        let mu_name = stl::string::from_view "__mu";
        let mu_var = IrType::new_var (String::from_view (mod_reg, "__mu"));
        let p_body = IrType::substitute_var (pm.body.as_raw (), mod_reg, pm.var.view (), &mu_var);
        let t_body = IrType::substitute_var (tm.body.as_raw (), mod_reg, tm.var.view (), &mu_var);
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
        let n = pe.size ();
        if n != te.size () { return false; }
        let i = 0;
        let ok = true;
        for i < n && ok {
          let a = pe.get i;
          let b = te.get i;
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
        let n = pf.size ();
        if n != tf.size () { return false; }
        let i = 0;
        let ok = true;
        for i < n && ok {
          let a = pf.get i;
          let b = tf.get i;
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
  aliases: Map 'r (String 'm) (AliasBindData 'm),
  consts: Map 'r (String 'm) (ConstBindData 'm),
  traits: Map 'r (String 'm) (TraitBindData 'm),
  global_terms: Map 'r (String 'm) (IrType 'm),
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
      aliases = Map::mk ['r, String 'm, AliasBindData 'm] reg,
      consts = Map::mk ['r, String 'm, ConstBindData 'm] reg,
      traits = Map::mk ['r, String 'm, TraitBindData 'm] reg,
      global_terms = Map::mk ['r, String 'm, IrType 'm] reg,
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
        let m = self.aliases;
        m.insert (ad.name, ad);
        match ad.typ.data {
          mu_t _ => {
            let mu_v = self.mu_aliases;
            mu_v.push ad;
            ()
          },
          _ => ()
        }
        let out = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      const_bind cd => {
        let m = self.consts;
        m.insert (cd.name, cd);
        let out = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      trait_bind td => {
        let m = self.traits;
        m.insert (td.name, td);
        let out = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      term_decl_bind td => {
        let m = self.global_terms;
        m.insert (td.name, td.typ);
        let out = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      trait_impl_bind ti => {
        let v = self.trait_impls;
        v.push ti;
        let out = *self;
        out.size_val <- self.size_val + 1;
        return out;
      },
      _ => ()
    }
    let node: ContextNode 'm 'r = struct {
      bind = b,
      next = self.head
    };
    let out = *self;
    let ptr = self.reg.alloc node;
    out.head <- ptr.as_ptr ();
    out.size_val <- self.size_val + 1;
    out
  }

  fn lookup_alias(self: &Self, name: &String 'm) -> Optional (AliasBindData 'm) {
    let m = self.aliases;
    m.get name
  }

  fn contains_alias(self: &Self, name: &String 'm) -> bool {
    let m = self.aliases;
    m.contains name
  }

  fn lookup_region_parent(self: &Self, name: &String 'm) -> Optional (String 'm) {
    let cur = self.head;
    for cur.is_set () {
      match cur.bind {
        region_bind rb => {
          if rb.name == *name {
            return Optional::make_optional [String 'm] rb.parent;
          }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    if name.view () == "Global" {
      return Optional::make_optional [String 'm] (String::from_view (self.mod_reg, "Static"));
    }
    Optional::none [String 'm] ()
  }

  fn is_region_in_scope(self: &Self, name: &String 'm) -> bool {
    if name.view () == "Static" || name.view () == "Global" {
      return true;
    }
    let opt_p = self.lookup_region_parent name;
    if opt_p.has_value () { return true; }
    let opt_tp = self.lookup_type_param name;
    if opt_tp.has_value () {
      let tp = opt_tp.get_value ();
      return tp.kind.is_region_kind ();
    }
    false
  }

  fn region_outlives(self: &Self, a: &String 'm, b: &String 'm) -> bool {
    if *a == *b || a.view () == "Static" {
      return true;
    }
    let cur = *b;
    let steps = 0;
    for steps < 64 {
      let opt_p = self.lookup_region_parent (&cur);
      if !(opt_p.has_value ()) { return false; }
      let parent = opt_p.get_value ();
      if parent == *a { return true; }
      cur <- parent;
      steps <- steps + 1;
    }
    false
  }

  fn region_join(self: &Self, a: &String 'm, b: &String 'm) -> Optional (String 'm) {
    if *a == *b {
      return Optional::make_optional [String 'm] (*a);
    }
    if self.region_outlives (a, b) {
      return Optional::make_optional [String 'm] (*b);
    }
    if self.region_outlives (b, a) {
      return Optional::make_optional [String 'm] (*a);
    }
    Optional::none [String 'm] ()
  }

  fn lookup_const(self: &Self, name: &String 'm) -> Optional (ConstBindData 'm) {
    let opt_rp = self.lookup_region_parent name;
    if opt_rp.has_value () {
      let cbd = struct { name = *name, kind = IrKind::new_region ['m] () };
      return Optional::make_optional [ConstBindData 'm] cbd;
    }
    let m = self.consts;
    m.get name
  }

  fn contains_const(self: &Self, name: &String 'm) -> bool {
    let opt_rp = self.lookup_region_parent name;
    if opt_rp.has_value () { return true; }
    let m = self.consts;
    m.contains name
  }

  fn lookup_trait(self: &Self, name: &String 'm) -> Optional (TraitBindData 'm) {
    let m = self.traits;
    m.get name
  }

  fn contains_trait(self: &Self, name: &String 'm) -> bool {
    let m = self.traits;
    m.contains name
  }

  fn lookup_type_param(self: &Self, tvar: &String 'm) -> Optional (TypeParamBindData 'm) {
    let res = Optional::none [TypeParamBindData 'm] ();
    let cur = self.head;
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

  fn contains_type_param(self: &Self, tvar: &String 'm) -> bool {
    let opt = self.lookup_type_param tvar;
    opt.has_value ()
  }

  fn contains_type_param_in_scope(self: &Self, tvar: &String 'm) -> bool {
    let found = false;
    let done = false;
    let cur = self.head;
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

  fn lookup_term(self: &Self, name: &String 'm) -> Optional (IrType 'm) {
    let cur = self.head;
    for cur.is_set () {
      match cur.bind {
        term_def_bind td => {
          if td.name == *name { return Optional::make_optional [IrType 'm] td.typ; }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    let m = self.global_terms;
    m.get name
  }

  fn contains_term_decl_in_scope(self: &Self, name: &String 'm) -> bool {
    let m = self.global_terms;
    m.contains name
  }

  fn contains_term_def_in_scope(self: &Self, name: &String 'm) -> bool {
    let found = false;
    let done = false;
    let cur = self.head;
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
    let lvl = 0;
    let done = false;
    let cur = self.head;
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
    let v = self.trait_impls;
    let idx = v.size () - 1;
    for idx >= 0 {
      let ti = v.get idx;
      let vars = Set::mk ['r, String 'm] self.reg;
      let n = ti.type_params.size ();
      let i = 0;
      for i < n {
        let tp = ti.type_params.get i;
        vars.insert tp.var;
        i <- i + 1;
      }
      let subs = Map::mk ['r, String 'm, IrType 'm] self.reg;
      if ts_match_type ['m, 'r] (self.mod_reg, &(ti.trait_type), trait_type, &vars, &subs) &&
         ts_match_type ['m, 'r] (self.mod_reg, &(ti.type_name), type_name, &vars, &subs) {
        return Optional::make_optional [TraitImplBindData 'm] ti;
      }
      idx <- idx - 1;
    }
    Optional::none [TraitImplBindData 'm] ()
  }

  fn enter_scope(self: &Self) -> Context 'm 'r {
    let lvl = self.lookup_scope_level ();
    self.add_bind_unchecked (Binding::new_scope (lvl + 1))
  }

  fn add_tvar(self: &Self, name: String 'm) -> Context 'm 'r {
    self.add_bind_unchecked (Binding::new_tvar (self.mod_reg, name))
  }

  fn enter_function(self: &Self, type_params: &Vec 'm (TypeParam 'm (IrType 'm)), args: &Vec 'm (FunctionArg 'm)) -> Context 'm 'r {
    let c = self.enter_scope ();
    let tn = type_params.size ();
    let ti = 0;
    for ti < tn {
      let tp = type_params.get ti;
      c <- c.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
      ti <- ti + 1;
    }
    let an = args.size ();
    let ai = 0;
    for ai < an {
      let a = args.get ai;
      c <- c.add_bind_unchecked (Binding::new_term_def (a.id, a.typ));
      ai <- ai + 1;
    }
    c
  }

  fn gen_fresh_var_name(self: &Self) -> (String 'm, i64) {
    let alphabet = String::from_view (self.mod_reg, "abcdefghijklmnopqrstuvwxyz");
    let found = String::from_view (self.mod_reg, "");
    let i = 0;
    for i < 26 && found.empty () {
      let cand = alphabet.substr (i, 1);
      if !self.contains_type_param (&cand) {
        found <- cand;
      }
      i <- i + 1;
    }
    if !(found.empty ()) {
      return (found, self.tvar_gen);
    }
    let gen = self.tvar_gen;
    let sb = StringBuilder::mk self.mod_reg;
    sb.append "ꞇ";
    let gs = i64_to_string gen;
    sb.append (gs.view ());
    (sb.freeze (), gen + 1)
  }

  fn add_fresh_forall_unique(self: &Self, typ: &IrType 'm) -> (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) {
    match typ.data {
      forall_t fa => {
        let gen = self.tvar_gen;
        let sb = StringBuilder::mk self.mod_reg;
        sb.append "ꞇ";
        let gs = i64_to_string gen;
        sb.append (gs.view ());
        let fresh_name = sb.freeze ();
        let fresh_var = IrType::new_var fresh_name;
        let new_bounds = Vec::mk ['m, IrType 'm] self.mod_reg;
        let bn = fa.param.bounds.size ();
        let bi = 0;
        for bi < bn {
          let b: IrType 'm = fa.param.bounds.get bi;
          new_bounds.push (b.substitute_var (self.mod_reg, fa.param.var.view (), &fresh_var));
          bi <- bi + 1;
        }
        let tp = struct {
          var = fresh_name,
          kind = fa.param.kind,
          bounds = new_bounds
        };
        let body = IrType::substitute_var (fa.body.as_raw (), self.mod_reg, fa.param.var.view (), &fresh_var);
        let next_ctx = self.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        let next_ctx2 = next_ctx;
        next_ctx2.tvar_gen <- gen + 1;
        (next_ctx2, tp, body)
      },
      _ => self.add_fresh_type typ
    }
  }

  fn add_fresh_type(self: &Self, typ: &IrType 'm) -> (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) {
    match typ.data {
      forall_t fa => {
        let fres = self.gen_fresh_var_name ();
        let fresh_name = fres.0;
        let fresh_var = IrType::new_var fresh_name;
        let new_bounds = Vec::mk ['m, IrType 'm] self.mod_reg;
        let bn = fa.param.bounds.size ();
        let bi = 0;
        for bi < bn {
          let b: IrType 'm = fa.param.bounds.get bi;
          new_bounds.push (b.substitute_var (self.mod_reg, fa.param.var.view (), &fresh_var));
          bi <- bi + 1;
        }
        let tp = struct {
          var = fresh_name,
          kind = fa.param.kind,
          bounds = new_bounds
        };
        let body = IrType::substitute_var (fa.body.as_raw (), self.mod_reg, fa.param.var.view (), &fresh_var);
        let next_ctx = self.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        let next_ctx2 = next_ctx;
        next_ctx2.tvar_gen <- fres.1;
        (next_ctx2, tp, body)
      },
      lambda_t l => {
        let fres = self.gen_fresh_var_name ();
        let fresh_name = fres.0;
        let fresh_var = IrType::new_var fresh_name;
        let tp = struct {
          var = fresh_name,
          kind = l.kind,
          bounds = Vec::mk ['m, IrType 'm] self.mod_reg
        };
        let body = IrType::substitute_var (l.body.as_raw (), self.mod_reg, l.var.view (), &fresh_var);
        let next_ctx = self.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        let next_ctx2 = next_ctx;
        next_ctx2.tvar_gen <- fres.1;
        (next_ctx2, tp, body)
      },
      mu_t m => {
        let fres = self.gen_fresh_var_name ();
        let fresh_name = fres.0;
        let fresh_var = IrType::new_var fresh_name;
        let tp = struct {
          var = fresh_name,
          kind = m.kind,
          bounds = Vec::mk ['m, IrType 'm] self.mod_reg
        };
        let body = IrType::substitute_var (m.body.as_raw (), self.mod_reg, m.var.view (), &fresh_var);
        let next_ctx = self.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        let next_ctx2 = next_ctx;
        next_ctx2.tvar_gen <- fres.1;
        (next_ctx2, tp, body)
      },
      _ => {
        let empty_tp = struct {
          var = String::from_view (self.mod_reg, ""),
          kind = IrKind::new_type (),
          bounds = Vec::mk ['m, IrType 'm] self.mod_reg
        };
        (*self, empty_tp, *typ)
      }
    }
  }

  fn lookup_method(self: &Self, receiver_type: &IrType 'm, method_name: &String 'm) -> (bool, String 'm, IrType 'm) {
    let empty_t = IrType::new_unit ();
    let value_type = *receiver_type;
    let peeling = true;
    for peeling {
      let is_ptr = match value_type.data {
        app_t a => {
          let bn = value_type.base_name ();
          if bn == "Ptr" {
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

    let opt_mu = lookup_mu_alias_name (self, &value_type);
    if opt_mu.has_value () {
      value_type <- IrType::new_name (opt_mu.get_value ());
    }

    let base_name = value_type.base_name ();
    if base_name != "" {
      let sb = StringBuilder::mk self.mod_reg;
      sb.append base_name;
      sb.append "::";
      sb.append (method_name.view ());
      let inh_name = sb.freeze ();
      let opt_t = self.lookup_term (&inh_name);
      if opt_t.has_value () {
        return (true, inh_name, opt_t.get_value ());
      }
    }

    match value_type.data {
      var_t v => {
        let opt_tp = self.lookup_type_param (&v);
        if opt_tp.has_value () {
          let tp = opt_tp.get_value ();
          let bn = tp.bounds.size ();
          let bi = 0;
          let found = false;
          let found_name = String::from_view (self.mod_reg, "");
          let found_type = empty_t;
          for bi < bn && !found {
            let b = tp.bounds.get bi;
            let tname = b.base_name ();
            if tname != "" {
              let sb = StringBuilder::mk self.mod_reg;
              sb.append tname;
              sb.append "::";
              sb.append (method_name.view ());
              let tm_name = sb.freeze ();
              let opt_t = self.lookup_term (&tm_name);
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

    let v = self.trait_impls;
    let idx = v.size () - 1;
    for idx >= 0 {
      let ti = v.get idx;
      let vars = Set::mk ['r, String 'm] self.reg;
      let n = ti.type_params.size ();
      let i = 0;
      for i < n {
        let tp = ti.type_params.get i;
        vars.insert tp.var;
        i <- i + 1;
      }
      let subs = Map::mk ['r, String 'm, IrType 'm] self.reg;
      if ts_match_type ['m, 'r] (self.mod_reg, &(ti.type_name), &value_type, &vars, &subs) {
        let tname = ti.trait_type.base_name ();
        if tname != "" {
          let sb = StringBuilder::mk self.mod_reg;
          sb.append tname;
          sb.append "::";
          sb.append (method_name.view ());
          let tm_name = sb.freeze ();
          let opt_t = self.lookup_term (&tm_name);
          if opt_t.has_value () {
            return (true, tm_name, opt_t.get_value ());
          }
        }
      }
      idx <- idx - 1;
    }
    (false, String::from_view (self.mod_reg, ""), empty_t)
  }

  fn add_symbol(self: &Self, d: &IrDecl 'm) -> (Optional stl::string, Context 'm 'r) {
    match d.data {
      term_decl td => (Optional::none [stl::string] (), self.add_bind_unchecked (Binding::new_term_decl (td.id, td.typ))),
      alias_decl ad => (Optional::none [stl::string] (), self.add_bind_unchecked (Binding::new_alias (ad.id, ad.typ))),
      name_decl nd => (Optional::none [stl::string] (), self.add_bind_unchecked (Binding::new_const (nd.id, nd.kind))),
      trait_decl td => {
        let c = self.add_bind_unchecked (Binding::new_trait (td.id, td.type_params, td.methods));
        let mn = td.methods.size ();
        let mi = 0;
        for mi < mn {
          let m = td.methods.get mi;
          let args = Vec::mk ['m, IrType 'm] self.mod_reg;
          let an = m.args.size ();
          let ai = 0;
          for ai < an {
            let a = m.args.get ai;
            args.push a.typ;
            ai <- ai + 1;
          }
          let arg_t = if an == 1 { args.get 0 } else { IrType::new_tuple args };
          let mt = IrType::new_fun (self.mod_reg, arg_t, m.ret_type);
          let tpn = td.type_params.size ();
          let tpi = tpn - 1;
          for tpi >= 0 {
            mt <- IrType::new_forall (self.mod_reg, td.type_params.get tpi, mt);
            tpi <- tpi - 1;
          }
          let self_tp = struct {
            var = String::from_view (self.mod_reg, "Self"),
            kind = IrKind::new_type ['m] (),
            bounds = Vec::mk ['m, IrType 'm] self.mod_reg
          };
          mt <- IrType::new_forall (self.mod_reg, self_tp, mt);
          let sb = StringBuilder::mk self.mod_reg;
          sb.append (td.id.view ());
          sb.append "::";
          sb.append (m.id.view ());
          c <- c.add_bind_unchecked (Binding::new_term_decl (sb.freeze (), mt));
          mi <- mi + 1;
        }
        (Optional::none [stl::string] (), c)
      },
      impl_decl im => {
        let is_inherent = match im.case_val {
          inherent_impl _ => true,
          trait_impl _ => false
        };
        if is_inherent {
          let bn = im.type_name.base_name ();
          if bn == "" {
            let err = stl::string::from_view "invalid type for inherent impl: ";
            let ts = im.type_name.to_string ();
            err.append (ts.view ());
            return (Optional::make_optional [stl::string] err, *self);
          }
          let c = *self;
          let mn = im.methods.size ();
          let mi = 0;
          for mi < mn {
            let m = im.methods.get mi;
            let sb = StringBuilder::mk self.mod_reg;
            sb.append bn;
            sb.append "::";
            sb.append (m.id.view ());
            let mname = sb.freeze ();
            let args = Vec::mk ['m, IrType 'm] self.mod_reg;
            let an = m.args.size ();
            let ai = 0;
            for ai < an {
              let a = m.args.get ai;
              args.push a.typ;
              ai <- ai + 1;
            }
            let arg_t = if an == 1 { args.get 0 } else { IrType::new_tuple args };
          let mt = IrType::new_fun (self.mod_reg, arg_t, m.ret_type);
            let m_tpn = m.type_params.size ();
            let m_tpi = m_tpn - 1;
            for m_tpi >= 0 {
              mt <- IrType::new_forall (self.mod_reg, m.type_params.get m_tpi, mt);
              m_tpi <- m_tpi - 1;
            }
            let i_tpn = im.type_params.size ();
            let i_tpi = i_tpn - 1;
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
