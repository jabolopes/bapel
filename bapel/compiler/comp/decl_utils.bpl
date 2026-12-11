implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
  bapel.compiler.ts
}

pub fn clean_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out = Vec::mk ['m, IrDecl 'm] mod_reg;
  region tmp : Global {
    let seen = Map::mk [tmp, stl::string, bool] tmp;
    let n = decls.size ();
    let i = 0;
    for i < n {
      let d = decls.get i;
      let id = d.id ();
      if !(seen.contains (&id)) {
        seen.insert (id, true);
        out.push d;
        ()
      }
      i <- i + 1;
    }
    ()
  };
  out
}

fn trait_impl_key ['m: Region, 'r: Region](reg: RegionHandle 'r, ti: &IrTraitImpl 'm) -> String 'r {
  let sb = StringBuilder::mk reg;
  match ti.case_val {
    inherent_impl _ => {
      sb.append "inherent:";
      ir_type_write ['m, 'r] (&sb, &ti.type_name);
    },
    trait_impl _ => {
      sb.append "trait:";
      ir_type_write ['m, 'r] (&sb, &ti.trait_type);
      sb.append ":";
      ir_type_write ['m, 'r] (&sb, &ti.type_name);
    }
  }
  let n = ti.methods.size ();
  let i = 0;
  for i < n {
    let m = ti.methods.get i;
    sb.append ":";
    sb.append (m.id.view ());
    i <- i + 1;
  }
  sb.freeze ()
}

pub fn clean_trait_impls ['m: Region](mod_reg: RegionHandle 'm, tis: &Vec 'm (IrTraitImpl 'm)) -> Vec 'm (IrTraitImpl 'm) {
  let out = Vec::mk ['m, IrTraitImpl 'm] mod_reg;
  region tmp : Global {
    let seen = Set::mk [tmp, String tmp] tmp;
    let n = tis.size ();
    let i = 0;
    for i < n {
      let ti = tis.get i;
      let key = trait_impl_key ['m, tmp] (tmp, &ti);
      if !(seen.contains &key) {
        seen.insert key;
        out.push ti;
        ()
      }
      i <- i + 1;
    }
    ()
  };
  out
}

fn collect_name_types ['m: Region, 'r: Region](t: &IrType 'm, out: &Set 'r (String 'm)) -> () {
  match t.data {
    name_t name => { out.insert name; () },
    app_t a => {
      collect_name_types ['m, 'r] (a.fun.as_raw (), out);
      collect_name_types ['m, 'r] (a.arg.as_raw (), out);
    },
    fun_t f => {
      collect_name_types ['m, 'r] (f.arg.as_raw (), out);
      collect_name_types ['m, 'r] (f.ret.as_raw (), out);
    },
    forall_t fa => { collect_name_types ['m, 'r] (fa.body.as_raw (), out); },
    lambda_t l => { collect_name_types ['m, 'r] (l.body.as_raw (), out); },
    mu_t m => { collect_name_types ['m, 'r] (m.body.as_raw (), out); },
    struct_t fields => {
      let n = fields.size ();
      let i = 0;
      for i < n {
        let f = fields.get i;
        collect_name_types ['m, 'r] (f.typ.as_raw (), out);
        i <- i + 1;
      }
    },
    tuple_t elems => {
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        collect_name_types ['m, 'r] (&e, out);
        i <- i + 1;
      }
    },
    variant_t tags => {
      let n = tags.size ();
      let i = 0;
      for i < n {
        let tag = tags.get i;
        collect_name_types ['m, 'r] (tag.typ.as_raw (), out);
        i <- i + 1;
      }
    },
    array_t arr => { collect_name_types ['m, 'r] (arr.elem.as_raw (), out); },
    _ => ()
  }
}

fn sort_decls_by_id ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let res = Vec::mk ['m, IrDecl 'm] mod_reg;
  let n = decls.size ();
  let ci = 0;
  for ci < n {
    res.push (decls.get ci);
    ci <- ci + 1;
  }
  let i = 1;
  for i < n {
    let key = res.get i;
    let key_id = key.id ();
    let j = i - 1;
    let done = false;
    for j >= 0 && !done {
      let cur = res.get j;
      let cur_id = cur.id ();
      if cur_id > key_id {
        res.set (j + 1, cur);
        j <- j - 1;
      } else {
        done <- true;
      }
    }
    res.set (j + 1, key);
    i <- i + 1;
  }
  res
}

fn topo_sort_alias_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Result (Vec 'm (IrDecl 'm)) stl::string {
  region tmp : Global {
  let n = decls.size ();
  let name_to_id = Map::mk [tmp, String 'm, i64] tmp;
  let i = 0;
  for i < n {
    let d = decls.get i;
    match d.data {
      alias_decl a => { name_to_id.insert (a.id, i); () },
      _ => ()
    }
    i <- i + 1;
  }

  let adj = Vec::mk [tmp, Vec tmp i64] tmp;
  let in_deg = Vec::mk [tmp, i64] tmp;
  let k = 0;
  for k < n {
    adj.push (Vec::mk [tmp, i64] tmp);
    in_deg.push 0;
    k <- k + 1;
  }

  let i2 = 0;
  for i2 < n {
    let d = decls.get i2;
    match d.data {
      alias_decl a => {
        let names = Set::mk [tmp, String 'm] tmp;
        collect_name_types ['m, tmp] (&(a.typ), &names);
        let keys = names.values ();
        let kn = keys.size ();
        let ki = 0;
        for ki < kn {
          let nm = keys.get ki;
          let opt = name_to_id.get (&nm);
          if opt.has_value () {
            let dep_idx = opt.get_value ();
            if dep_idx != i2 {
              let row = adj.get dep_idx;
              row.push i2;
              in_deg.set (i2, in_deg.get i2 + 1);
            }
          }
          ki <- ki + 1;
        }
      },
      _ => ()
    }
    i2 <- i2 + 1;
  }

  let queue = Vec::mk [tmp, i64] tmp;
  let qi = 0;
  for qi < n {
    if in_deg.get qi == 0 {
      queue.push qi;
      ()
    }
    qi <- qi + 1;
  }

  let sorted = Vec::mk ['m, IrDecl 'm] mod_reg;
  for queue.size () > 0 {
    let u = queue.get (queue.size () - 1);
    queue.pop_back ();
    sorted.push (decls.get u);
    let row = adj.get u;
    let rn = row.size ();
    let ri = 0;
    for ri < rn {
      let v = row.get ri;
      let nd = in_deg.get v - 1;
      in_deg.set (v, nd);
      if nd == 0 {
        queue.push v;
        ()
      }
      ri <- ri + 1;
    }
  }

  if sorted.size () != n {
    return Result::err [Vec 'm (IrDecl 'm), stl::string] (stl::string::from_view "cyclic dependency between type declarations");
  }
  Result::ok [Vec 'm (IrDecl 'm), stl::string] sorted
  }
}

fn topo_sort_decls_res ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Result (Vec 'm (IrDecl 'm)) stl::string {
  let name_decls = Vec::mk ['m, IrDecl 'm] mod_reg;
  let alias_decls = Vec::mk ['m, IrDecl 'm] mod_reg;
  let trait_decls = Vec::mk ['m, IrDecl 'm] mod_reg;
  let term_decls = Vec::mk ['m, IrDecl 'm] mod_reg;
  let impl_decls = Vec::mk ['m, IrDecl 'm] mod_reg;

  let n = decls.size ();
  let i = 0;
  for i < n {
    let d = decls.get i;
    match d.data {
      name_decl _ => { name_decls.push d; () },
      alias_decl _ => { alias_decls.push d; () },
      trait_decl _ => { trait_decls.push d; () },
      term_decl _ => { term_decls.push d; () },
      impl_decl _ => { impl_decls.push d; () }
    }
    i <- i + 1;
  }

  let s_names = sort_decls_by_id (mod_reg, &name_decls);
  let s_traits = sort_decls_by_id (mod_reg, &trait_decls);
  let s_terms = sort_decls_by_id (mod_reg, &term_decls);
  let s_impls = sort_decls_by_id (mod_reg, &impl_decls);

  let sorted_aliases = topo_sort_alias_decls (mod_reg, &alias_decls)?;

  let out = Vec::mk ['m, IrDecl 'm] mod_reg;
  let a = 0;
  for a < s_names.size () { out.push (s_names.get a); a <- a + 1; }
  let b = 0;
  for b < sorted_aliases.size () { out.push (sorted_aliases.get b); b <- b + 1; }
  let c = 0;
  for c < s_traits.size () { out.push (s_traits.get c); c <- c + 1; }
  let e = 0;
  for e < s_terms.size () { out.push (s_terms.get e); e <- e + 1; }
  let f = 0;
  for f < s_impls.size () { out.push (s_impls.get f); f <- f + 1; }
  Result::ok [Vec 'm (IrDecl 'm), stl::string] out
}

pub fn comp_topo_sort_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> (Optional stl::string, Vec 'm (IrDecl 'm)) {
  match topo_sort_decls_res (mod_reg, decls) {
    ok sorted => (Optional::none [stl::string] (), sorted),
    err msg => (Optional::make_optional [stl::string] msg, Vec::mk ['m, IrDecl 'm] mod_reg)
  }
}

fn finalize_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> (Optional stl::string, Vec 'm (IrDecl 'm)) {
  let cleaned = clean_decls (mod_reg, decls);
  comp_topo_sort_decls (mod_reg, &cleaned)
}

pub fn comp_finalize_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> (Optional stl::string, Vec 'm (IrDecl 'm)) {
  finalize_decls (mod_reg, decls)
}

pub fn operator_type ['m: Region](mod_reg: RegionHandle 'm, op: StringView) -> IrType 'm {
  let bool_t = IrType::new_name (String::from_view (mod_reg, "bool"));
  let a_var = IrType::new_var (String::from_view (mod_reg, "a"));
  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = String::from_view (mod_reg, "a"),
    kind = IrKind::new_type (),
    bounds = Vec::mk ['m, IrType 'm] mod_reg
  };
  if op == "||" || op == "&&" {
    let args = Vec::mk ['m, IrType 'm] mod_reg;
    args.push bool_t;
    args.push bool_t;
    return IrType::new_fun (mod_reg, IrType::new_tuple args, bool_t);
  }
  if op == "!" {
    return IrType::new_fun (mod_reg, bool_t, bool_t);
  }
  if op == "!=" || op == "==" || op == ">" || op == ">=" || op == "<" || op == "<=" {
    let args = Vec::mk ['m, IrType 'm] mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple args, bool_t));
  }
  if op == "+" || op == "-" || op == "*" || op == "/" {
    let args = Vec::mk ['m, IrType 'm] mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple args, a_var));
  }
  IrType::new_unit ()
}
