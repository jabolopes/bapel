implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
  bapel.compiler.ts
}

pub fn clean_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  region tmp : Global {
    let seen: Map tmp stl::string bool = Map::mk [tmp, stl::string, bool] tmp;
    let n: i64 = decls.size ();
    let i: i64 = 0;
    for i < n {
      let d: IrDecl 'm = decls.get i;
      let id: stl::string = d.id ();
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
  let sb: StringBuilder 'r = StringBuilder::mk reg;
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
  let n: i64 = ti.methods.size ();
  let i: i64 = 0;
  for i < n {
    let m: IrFunction 'm = ti.methods.get i;
    sb.append ":";
    sb.append (m.id.view ());
    i <- i + 1;
  }
  sb.freeze ()
}

pub fn clean_trait_impls ['m: Region](mod_reg: RegionHandle 'm, tis: &Vec 'm (IrTraitImpl 'm)) -> Vec 'm (IrTraitImpl 'm) {
  let out: Vec 'm (IrTraitImpl 'm) = Vec::mk ['m, IrTraitImpl 'm] mod_reg;
  region tmp : Global {
    let seen: Set tmp (String tmp) = Set::mk [tmp, String tmp] tmp;
    let n: i64 = tis.size ();
    let i: i64 = 0;
    for i < n {
      let ti: IrTraitImpl 'm = tis.get i;
      let key: String tmp = trait_impl_key ['m, tmp] (tmp, &ti);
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

fn collect_name_types ['m: Region, 'r: Region](t: &IrType 'm, out: &Map 'r stl::string bool) -> () {
  match t.data {
    name_t name => { out.insert (stl::string::from_view (name.view ()), true); () },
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
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType 'm (IrType 'm) = fields.get i;
        collect_name_types ['m, 'r] (f.typ.as_raw (), out);
        i <- i + 1;
      }
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType 'm = elems.get i;
        collect_name_types ['m, 'r] (&e, out);
        i <- i + 1;
      }
    },
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType 'm (IrType 'm) = tags.get i;
        collect_name_types ['m, 'r] (tag.typ.as_raw (), out);
        i <- i + 1;
      }
    },
    array_t arr => { collect_name_types ['m, 'r] (arr.elem.as_raw (), out); },
    _ => ()
  }
}

fn sort_decls_by_id ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let res: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let n: i64 = decls.size ();
  let ci: i64 = 0;
  for ci < n {
    res.push (decls.get ci);
    ci <- ci + 1;
  }
  let i: i64 = 1;
  for i < n {
    let key: IrDecl 'm = res.get i;
    let key_id: stl::string = key.id ();
    let j: i64 = i - 1;
    let done: bool = false;
    for j >= 0 && !done {
      let cur: IrDecl 'm = res.get j;
      let cur_id: stl::string = cur.id ();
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
  let n: i64 = decls.size ();
  let name_to_id: Map tmp stl::string i64 = Map::mk [tmp, stl::string, i64] tmp;
  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    match d.data {
      alias_decl a => { name_to_id.insert (stl::string::from_view (a.id.view ()), i); () },
      _ => ()
    }
    i <- i + 1;
  }

  let adj: Vec tmp (Vec tmp i64) = Vec::mk [tmp, Vec tmp i64] tmp;
  let in_deg: Vec tmp i64 = Vec::mk [tmp, i64] tmp;
  let k: i64 = 0;
  for k < n {
    adj.push (Vec::mk [tmp, i64] tmp);
    in_deg.push 0;
    k <- k + 1;
  }

  let i2: i64 = 0;
  for i2 < n {
    let d: IrDecl 'm = decls.get i2;
    match d.data {
      alias_decl a => {
        let names: Map tmp stl::string bool = Map::mk [tmp, stl::string, bool] tmp;
        collect_name_types ['m, tmp] (&(a.typ), &names);
        let keys: Vec tmp stl::string = names.keys ();
        let kn: i64 = keys.size ();
        let ki: i64 = 0;
        for ki < kn {
          let nm: stl::string = keys.get ki;
          let opt: Optional i64 = name_to_id.get (&nm);
          if opt.has_value () {
            let dep_idx: i64 = opt.get_value ();
            if dep_idx != i2 {
              let row: Vec tmp i64 = adj.get dep_idx;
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

  let queue: Vec tmp i64 = Vec::mk [tmp, i64] tmp;
  let qi: i64 = 0;
  for qi < n {
    if in_deg.get qi == 0 {
      queue.push qi;
      ()
    }
    qi <- qi + 1;
  }

  let sorted: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  for queue.size () > 0 {
    let u: i64 = queue.get (queue.size () - 1);
    queue.pop_back ();
    sorted.push (decls.get u);
    let row: Vec tmp i64 = adj.get u;
    let rn: i64 = row.size ();
    let ri: i64 = 0;
    for ri < rn {
      let v: i64 = row.get ri;
      let nd: i64 = in_deg.get v - 1;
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
  let name_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let alias_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let trait_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let term_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let impl_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;

  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    match d.data {
      name_decl _ => { name_decls.push d; () },
      alias_decl _ => { alias_decls.push d; () },
      trait_decl _ => { trait_decls.push d; () },
      term_decl _ => { term_decls.push d; () },
      impl_decl _ => { impl_decls.push d; () }
    }
    i <- i + 1;
  }

  let s_names: Vec 'm (IrDecl 'm) = sort_decls_by_id (mod_reg, &name_decls);
  let s_traits: Vec 'm (IrDecl 'm) = sort_decls_by_id (mod_reg, &trait_decls);
  let s_terms: Vec 'm (IrDecl 'm) = sort_decls_by_id (mod_reg, &term_decls);
  let s_impls: Vec 'm (IrDecl 'm) = sort_decls_by_id (mod_reg, &impl_decls);

  let sorted_aliases: Vec 'm (IrDecl 'm) = topo_sort_alias_decls (mod_reg, &alias_decls)?;

  let out: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let a: i64 = 0;
  for a < s_names.size () { out.push (s_names.get a); a <- a + 1; }
  let b: i64 = 0;
  for b < sorted_aliases.size () { out.push (sorted_aliases.get b); b <- b + 1; }
  let c: i64 = 0;
  for c < s_traits.size () { out.push (s_traits.get c); c <- c + 1; }
  let e: i64 = 0;
  for e < s_terms.size () { out.push (s_terms.get e); e <- e + 1; }
  let f: i64 = 0;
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
  let cleaned: Vec 'm (IrDecl 'm) = clean_decls (mod_reg, decls);
  comp_topo_sort_decls (mod_reg, &cleaned)
}

pub fn comp_finalize_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> (Optional stl::string, Vec 'm (IrDecl 'm)) {
  finalize_decls (mod_reg, decls)
}

pub fn operator_type ['m: Region](mod_reg: RegionHandle 'm, op: StringView) -> IrType 'm {
  let bool_t: IrType 'm = IrType::new_name (String::from_view (mod_reg, "bool"));
  let a_var: IrType 'm = IrType::new_var (String::from_view (mod_reg, "a"));
  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = String::from_view (mod_reg, "a"),
    kind = IrKind::new_type (),
    bounds = Vec::mk ['m, IrType 'm] mod_reg
  };
  if op == "||" || op == "&&" {
    let args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
    args.push bool_t;
    args.push bool_t;
    return IrType::new_fun (mod_reg, IrType::new_tuple args, bool_t);
  }
  if op == "!" {
    return IrType::new_fun (mod_reg, bool_t, bool_t);
  }
  if op == "!=" || op == "==" || op == ">" || op == ">=" || op == "<" || op == "<=" {
    let args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple args, bool_t));
  }
  if op == "+" || op == "-" || op == "*" || op == "/" {
    let args: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
    args.push a_var;
    args.push a_var;
    return IrType::new_forall (mod_reg, tp_a, IrType::new_fun (mod_reg, IrType::new_tuple args, a_var));
  }
  IrType::new_unit ()
}
