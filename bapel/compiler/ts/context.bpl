implements bapel.compiler.ts

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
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
        match subs.get (&pv) {
          some existing => return existing.equals target,
          none _ => ()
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
      name_t tn => pn.name == tn.name,
      _ => false
    },
    mu_t pm => match target.data {
      mu_t tm => {
        if !pm.kind.equals (&(tm.kind)) { return false; }
        let mu_name = "__mu";
        let mu_var: IrType 'm = IrType::new_var "__mu";
        let p_body = IrType::substitute_var (pm.body.as_raw (), mod_reg, pm.var, &mu_var);
        let t_body = IrType::substitute_var (tm.body.as_raw (), mod_reg, tm.var, &mu_var);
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

pub fn qualified_key ['m: Region](mod_reg: RegionHandle 'm, module_id: String 'm, name: String 'm) -> String 'm {
  if module_id.empty () {
    return name;
  }
  let sb = StringBuilder::mk mod_reg;
  format (&sb, "{module_id}@{name}");
  sb.freeze ()
}

pub type Context ['m: Region, 'r: Region] = struct {
  mod_reg: RegionHandle 'm,
  reg: RegionHandle 'r,
  head: 'r.Ptr (ContextNode 'm 'r),
  aliases: Map 'r (String 'm) (AliasBindData 'm),
  mod_aliases: Map 'r (String 'm) (Map 'r (String 'm) (AliasBindData 'm)),
  consts: Map 'r (String 'm) (ConstBindData 'm),
  mod_consts: Map 'r (String 'm) (Map 'r (String 'm) (ConstBindData 'm)),
  traits: Map 'r (String 'm) (TraitBindData 'm),
  global_terms: Map 'r (String 'm) (IrType 'm),
  mod_terms: Map 'r (String 'm) (Map 'r (String 'm) (IrType 'm)),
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
      aliases = Map::mk reg,
      mod_aliases = Map::mk reg,
      consts = Map::mk reg,
      mod_consts = Map::mk reg,
      traits = Map::mk reg,
      global_terms = Map::mk reg,
      mod_terms = Map::mk reg,
      trait_impls = Vec::mk reg,
      mu_aliases = Vec::mk reg,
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

  fn lookup_mu_alias_name(self: &Self, mu_type: &IrType 'm) -> Optional (String 'm) {
    match mu_type.data {
      mu_t _ => {
        let mu_v = self.mu_aliases;
        let empty_vars = Set::mk self.reg;
        let idx = mu_v.size () - 1;
        for idx >= 0 {
          let ad = mu_v.get idx;
          let empty_subs = Map::mk self.reg;
          if ts_match_type ['m, 'r] (self.mod_reg, &(ad.typ), mu_type, &empty_vars, &empty_subs) {
            return Optional::some ad.name;
          }
          idx <- idx - 1;
        }
        Optional::none ()
      },
      _ => Optional::none ()
    }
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
            return Optional::some rb.parent;
          }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    if *name == "Global" {
      return Optional::some "Static";
    }
    Optional::none ()
  }

  fn is_region_in_scope(self: &Self, name: &String 'm) -> bool {
    if *name == "Static" || *name == "Global" {
      return true;
    }
    match self.lookup_region_parent name {
      some _ => return true,
      none _ => ()
    }
    match self.lookup_type_param name {
      some tp => tp.kind.is_region_kind (),
      none _ => false
    }
  }

  fn region_outlives(self: &Self, a: &String 'm, b: &String 'm) -> bool {
    if *a == *b || *a == "Static" {
      return true;
    }
    let cur = *b;
    for steps in Range::mk (0, 64) {
      let parent = match self.lookup_region_parent (&cur) {
        some p => p,
        none _ => return false
      };
      if parent == *a { return true; }
      cur <- parent;
    }
    false
  }

  fn region_join(self: &Self, a: &String 'm, b: &String 'm) -> Optional (String 'm) {
    if *a == *b {
      return Optional::some (*a);
    }
    if self.region_outlives (a, b) {
      return Optional::some (*b);
    }
    if self.region_outlives (b, a) {
      return Optional::some (*a);
    }
    Optional::none ()
  }

  fn lookup_alias_sym(self: &Self, sym: &IrSymbol 'm) -> Optional (AliasBindData 'm) {
    if !(sym.module_id.empty ()) {
      let mm = self.mod_aliases;
      match mm.get &(sym.module_id) {
        some sub => match sub.get &(sym.name) {
          some v => return Optional::some v,
          none _ => ()
        },
        none _ => ()
      }
      return Optional::none ();
    }
    self.lookup_alias &(sym.name)
  }

  fn contains_alias_sym(self: &Self, sym: &IrSymbol 'm) -> bool {
    match self.lookup_alias_sym sym {
      some _ => true,
      none _ => false
    }
  }

  fn lookup_const(self: &Self, name: &String 'm) -> Optional (ConstBindData 'm) {
    match self.lookup_region_parent name {
      some _ => {
        let cbd = struct { name = *name, kind = IrKind::new_region ['m] () };
        return Optional::some cbd;
      },
      none _ => ()
    }
    let m = self.consts;
    m.get name
  }

  fn contains_const(self: &Self, name: &String 'm) -> bool {
    match self.lookup_region_parent name {
      some _ => return true,
      none _ => ()
    }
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

  fn lookup_const_sym(self: &Self, sym: &IrSymbol 'm) -> Optional (ConstBindData 'm) {
    if !(sym.module_id.empty ()) {
      let mm = self.mod_consts;
      match mm.get &(sym.module_id) {
        some sub => match sub.get &(sym.name) {
          some v => return Optional::some v,
          none _ => ()
        },
        none _ => ()
      }
      return Optional::none ();
    }
    self.lookup_const &(sym.name)
  }

  fn contains_const_sym(self: &Self, sym: &IrSymbol 'm) -> bool {
    match self.lookup_const_sym sym {
      some _ => true,
      none _ => false
    }
  }

  fn contains_trait_sym(self: &Self, sym: &IrSymbol 'm) -> bool {
    let k = qualified_key (self.mod_reg, sym.module_id, sym.name);
    if self.contains_trait (&k) { return true; }
    if !(sym.module_id.empty ()) && sym.module_id != "__unresolved" { return self.contains_trait (&(sym.name)); }
    false
  }

  fn lookup_type_param(self: &Self, tvar: &String 'm) -> Optional (TypeParamBindData 'm) {
    let cur = self.head;
    for cur.is_set () {
      match cur.bind {
        type_param_bind tp => {
          if tp.name == *tvar {
            return Optional::some tp;
          }
        },
        _ => ()
      }
      cur <- cur.next;
    }
    Optional::none ()
  }

  fn contains_type_param(self: &Self, tvar: &String 'm) -> bool {
    match self.lookup_type_param tvar {
      some _ => true,
      none _ => false
    }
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
          if td.name == *name { return Optional::some td.typ; }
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

  fn lookup_term_sym(self: &Self, sym: &IrSymbol 'm) -> Optional (IrType 'm) {
    if sym.module_id == "__unresolved" {
      return Optional::none ();
    }
    if sym.module_id.empty () {
      return self.lookup_term &(sym.name);
    }
    let mm = self.mod_terms;
    match mm.get &(sym.module_id) {
      some sub => match sub.get &(sym.name) {
        some v => return Optional::some v,
        none _ => ()
      },
      none _ => ()
    }
    let m = self.global_terms;
    m.get &(sym.name)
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
    let want_trait = trait_type.base_name ();
    let want_type = type_name.base_name ();
    let v = self.trait_impls;
    let idx = v.size () - 1;
    for idx >= 0 {
      let ti = v.get idx;
      let ti_trait = ti.trait_type.base_name ();
      let ti_type = ti.type_name.base_name ();
      let fast_ok = (ti_trait == "" || want_trait == "" || ti_trait == want_trait) &&
                    (ti_type == "" || want_type == "" || ti_type == want_type);
      if fast_ok {
        let vars = Set::mk self.reg;
        for tp in ti.type_params {
          vars.insert tp.var;
        }
        let subs = Map::mk self.reg;
        if ts_match_type ['m, 'r] (self.mod_reg, &(ti.trait_type), trait_type, &vars, &subs) &&
           ts_match_type ['m, 'r] (self.mod_reg, &(ti.type_name), type_name, &vars, &subs) {
          return Optional::some ti;
        }
      }
      idx <- idx - 1;
    }
    Optional::none ()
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
    for tp in type_params {
      c <- c.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
    }
    for a in args {
      c <- c.add_bind_unchecked (Binding::new_term_def (a.id, a.typ));
    }
    c
  }

  fn gen_fresh_var_name(self: &Self) -> (String 'm, i64) {
    let alphabet: String 'm = "abcdefghijklmnopqrstuvwxyz";
    let found: String 'm = "";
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
    format (&sb, "ꞇ{gen}");
    (sb.freeze (), gen + 1)
  }

  fn add_fresh_forall_unique(self: &Self, typ: &IrType 'm) -> (Context 'm 'r, TypeParam 'm (IrType 'm), IrType 'm) {
    match typ.data {
      forall_t fa => {
        let gen = self.tvar_gen;
        let sb = StringBuilder::mk self.mod_reg;
        format (&sb, "ꞇ{gen}");
        let fresh_name = sb.freeze ();
        let fresh_var = IrType::new_var fresh_name;
        let new_bounds = Vec::mk self.mod_reg;
        for b in fa.param.bounds {
          new_bounds.push (b.substitute_var (self.mod_reg, fa.param.var, &fresh_var));
        }
        let tp = struct {
          var = fresh_name,
          kind = fa.param.kind,
          bounds = new_bounds
        };
        let body = IrType::substitute_var (fa.body.as_raw (), self.mod_reg, fa.param.var, &fresh_var);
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
        let new_bounds = Vec::mk self.mod_reg;
        for b in fa.param.bounds {
          new_bounds.push (b.substitute_var (self.mod_reg, fa.param.var, &fresh_var));
        }
        let tp = struct {
          var = fresh_name,
          kind = fa.param.kind,
          bounds = new_bounds
        };
        let body = IrType::substitute_var (fa.body.as_raw (), self.mod_reg, fa.param.var, &fresh_var);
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
        let body = IrType::substitute_var (l.body.as_raw (), self.mod_reg, l.var, &fresh_var);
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
        let body = IrType::substitute_var (m.body.as_raw (), self.mod_reg, m.var, &fresh_var);
        let next_ctx = self.add_bind_unchecked (Binding::new_type_param (tp.var, tp.kind, tp.bounds));
        let next_ctx2 = next_ctx;
        next_ctx2.tvar_gen <- fres.1;
        (next_ctx2, tp, body)
      },
      _ => {
        let empty_tp: TypeParam 'm (IrType 'm) = struct {
          var = "",
          kind = IrKind::new_type (),
          bounds = Vec::mk ['m, IrType 'm] self.mod_reg
        };
        (*self, empty_tp, *typ)
      }
    }
  }

  fn lookup_method(self: &Self, receiver_type: &IrType 'm, method_name: &String 'm) -> (bool, String 'm, IrType 'm, Vec 'm (IrType 'm)) {
    let empty_t = IrType::new_unit ();
    let empty_args = Vec::mk ['m, IrType 'm] self.mod_reg;
    let value_type = *receiver_type;
    let peeling = true;
    for peeling {
      let is_ptr = match value_type.data {
        app_t a => {
          let bn = value_type.base_name ();
          if bn == "Ptr" {
            value_type <- a.arg.get ();
            true
          } else {
            false
          }
        },
        _ => false
      };
      if !is_ptr { peeling <- false; }
    }

    match self.lookup_mu_alias_name (&value_type) {
      some mu_name => {
        value_type <- IrType::new_name mu_name;
      },
      none _ => ()
    }

    let base_name = value_type.base_name ();
    if base_name != "" {
      let sb = StringBuilder::mk self.mod_reg;
      format (&sb, "{base_name}::{*method_name}");
      let inh_name = sb.freeze ();
      match self.lookup_term (&inh_name) {
        some t => return (true, inh_name, t, empty_args),
        none _ => ()
      }
    }

    // If receiver is RegionPtr/RegionMutPtr and method was not found on the pointer type itself,
    // peel the region pointer and look up the method on the pointed-to type.
    let r_unwrapped = value_type.unwrap_region_ptr ();
    if r_unwrapped.0 != 0 {
      return self.lookup_method (&(r_unwrapped.2), method_name);
    }

    match value_type.data {
      var_t v => {
        match self.lookup_type_param (&v) {
          some tp => {
            let bn = tp.bounds.size ();
            let bi = 0;
            let found = false;
            let found_name: String 'm = "";
            let found_type = empty_t;
            let found_args = empty_args;
            for bi < bn && !found {
              let b = tp.bounds.get bi;
              let tname = b.base_name ();
              if tname != "" {
                let sb = StringBuilder::mk self.mod_reg;
                format (&sb, "{tname}::{*method_name}");
                let tm_name = sb.freeze ();
                match self.lookup_term (&tm_name) {
                  some t => {
                    found <- true;
                    found_name <- tm_name;
                    found_type <- t;
                    let targs = Vec::mk ['m, IrType 'm] self.mod_reg;
                    targs.push value_type;
                    let bargs = b.app_args self.mod_reg;
                    for ba in bargs {
                      targs.push ba;
                    }
                    found_args <- targs;
                  },
                  none _ => ()
                }
              }
              bi <- bi + 1;
            }
            if found {
              return (true, found_name, found_type, found_args);
            }
          },
          none _ => ()
        }
      },
      _ => ()
    }

    let v = self.trait_impls;
    let idx = v.size () - 1;
    for idx >= 0 {
      let ti = v.get idx;
      let ti_base = ti.type_name.base_name ();
      if ti_base == "" || base_name == "" || ti_base == base_name {
        let vars = Set::mk self.reg;
        for tp in ti.type_params {
          vars.insert tp.var;
        }
        let subs = Map::mk self.reg;
        if ts_match_type ['m, 'r] (self.mod_reg, &(ti.type_name), &value_type, &vars, &subs) {
          let tname = ti.trait_type.base_name ();
          if tname != "" {
            let sb = StringBuilder::mk self.mod_reg;
            format (&sb, "{tname}::{*method_name}");
            let tm_name = sb.freeze ();
            match self.lookup_term (&tm_name) {
              some t => {
                let targs = Vec::mk ['m, IrType 'm] self.mod_reg;
                targs.push value_type;
                let raw_args = ti.trait_type.app_args self.mod_reg;
                for ra in raw_args {
                  let sub_ra = ra;
                  let skeys = subs.keys ();
                  for sk in skeys {
                    match subs.get (&sk) {
                      some sv => { sub_ra <- IrType::substitute_var (&sub_ra, self.mod_reg, sk, &sv); },
                      none _ => ()
                    }
                  }
                  targs.push sub_ra;
                }
                return (true, tm_name, t, targs);
              },
              none _ => ()
            }
          }
        }
      }
      idx <- idx - 1;
    }
    let empty_s: String 'm = "";
    (false, empty_s, empty_t, empty_args)
  }

  fn add_symbol(self: &Self, d: &IrDecl 'm) -> (Optional (String 'r), Context 'm 'r) {
    match d.data {
      term_decl td => {
        let c = self.add_bind_unchecked (Binding::new_term_decl (td.id, td.typ));
        if !(d.module_id.empty ()) {
          let mm = c.mod_terms;
          let sub = match mm.get &(d.module_id) {
            some existing => existing,
            none _ => {
              let fresh = Map::mk self.reg;
              mm.insert (d.module_id, fresh);
              fresh
            }
          };
          sub.insert (td.id, td.typ);
        }
        (Optional::none (), c)
      },
      alias_decl ad => {
        let c = self.add_bind_unchecked (Binding::new_alias (ad.id, ad.typ));
        if !(d.module_id.empty ()) {
          let mm = c.mod_aliases;
          let sub = match mm.get &(d.module_id) {
            some existing => existing,
            none _ => {
              let fresh = Map::mk self.reg;
              mm.insert (d.module_id, fresh);
              fresh
            }
          };
          sub.insert (ad.id, struct { name = ad.id, typ = ad.typ });
        }
        (Optional::none (), c)
      },
      name_decl nd => {
        let c = self.add_bind_unchecked (Binding::new_const (nd.id, nd.kind));
        if !(d.module_id.empty ()) {
          let mm = c.mod_consts;
          let sub = match mm.get &(d.module_id) {
            some existing => existing,
            none _ => {
              let fresh = Map::mk self.reg;
              mm.insert (d.module_id, fresh);
              fresh
            }
          };
          sub.insert (nd.id, struct { name = nd.id, kind = nd.kind });
        }
        (Optional::none (), c)
      },
      trait_decl td => {
        let c = self.add_bind_unchecked (Binding::new_trait (td.id, td.type_params, td.methods));
        for m in td.methods {
          let args = Vec::mk self.mod_reg;
          let an = m.args.size ();
          for a in m.args {
            args.push a.typ;
          }
          let arg_t = if an == 1 { args.get 0 } else { IrType::new_tuple args };
          let mt = IrType::new_fun (self.mod_reg, arg_t, m.ret_type);
          let mpn = m.type_params.size ();
          let mpi = mpn - 1;
          for mpi >= 0 {
            mt <- IrType::new_forall (self.mod_reg, m.type_params.get mpi, mt);
            mpi <- mpi - 1;
          }
          let tpn = td.type_params.size ();
          let tpi = tpn - 1;
          for tpi >= 0 {
            mt <- IrType::new_forall (self.mod_reg, td.type_params.get tpi, mt);
            tpi <- tpi - 1;
          }
          let self_tp: TypeParam 'm (IrType 'm) = struct {
            var = "Self",
            kind = IrKind::new_type ['m] (),
            bounds = Vec::mk ['m, IrType 'm] self.mod_reg
          };
          mt <- IrType::new_forall (self.mod_reg, self_tp, mt);
          let sb = StringBuilder::mk self.mod_reg;
          format (&sb, "{td.id}::{m.id}");
          c <- c.add_bind_unchecked (Binding::new_term_decl (sb.freeze (), mt));
        }
        (Optional::none (), c)
      },
      impl_decl im => {
        let is_inherent = match im.case_val {
          inherent_impl _ => true,
          trait_impl _ => false
        };
        if is_inherent {
          let bn = im.type_name.base_name ();
          if bn == "" {
            let err = StringBuilder::mk self.reg;
            format (&err, "invalid type for inherent impl: {im.type_name}");
            return (Optional::some (err.freeze ()), *self);
          }
          let c = *self;
          for m in im.methods {
            let sb = StringBuilder::mk self.mod_reg;
            format (&sb, "{bn}::{m.id}");
            let mname = sb.freeze ();
            let args = Vec::mk self.mod_reg;
            let an = m.args.size ();
            for a in m.args {
              args.push a.typ;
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
          }
          return (Optional::none (), c);
        }
        (Optional::none (), self.add_bind_unchecked (Binding::new_trait_impl (im.type_params, im.trait_type, im.type_name, Vec::empty ())))
      }
    }
  }
}
