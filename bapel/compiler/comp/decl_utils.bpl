implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
  bapel.compiler.ts
}

pub fn clean_decls ['m: Region](decls: &stl::vector (IrDecl 'm)) -> stl::vector (IrDecl 'm) {
  let out: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();
  region tmp : Global {
    let seen: Map tmp stl::string bool = Map::mk [tmp, stl::string, bool] tmp;
    let n: i64 = decls.size ();
    let i: i64 = 0;
    for i < n {
      let d: IrDecl 'm = decls.get i;
      let id: stl::string = d.id ();
      if !(seen.contains (&id)) {
        seen.insert (id, true);
        out.push_back d;
      }
      i <- i + 1;
    }
    ()
  };
  out
}

fn trait_impl_key ['m: Region](ti: &IrTraitImpl 'm) -> stl::string {
  let s: stl::string = stl::string::from_view "";
  match ti.case_val {
    inherent_impl _ => {
      s.append "inherent:";
      let tn: stl::string = ti.type_name.to_string ();
      s.append (tn.view ());
    },
    trait_impl _ => {
      s.append "trait:";
      let tt: stl::string = ti.trait_type.to_string ();
      let tn: stl::string = ti.type_name.to_string ();
      s.append (tt.view ());
      s.append ":";
      s.append (tn.view ());
    }
  }
  let n: i64 = ti.methods.size ();
  let i: i64 = 0;
  for i < n {
    let m: IrFunction 'm = ti.methods.get i;
    s.append ":";
    s.append (m.id.view ());
    i <- i + 1;
  }
  s
}

pub fn clean_trait_impls ['m: Region](tis: &stl::vector (IrTraitImpl 'm)) -> stl::vector (IrTraitImpl 'm) {
  let out: stl::vector (IrTraitImpl 'm) = stl::vector::mk [IrTraitImpl 'm] ();
  region tmp : Global {
    let seen: Map tmp stl::string bool = Map::mk [tmp, stl::string, bool] tmp;
    let n: i64 = tis.size ();
    let i: i64 = 0;
    for i < n {
      let ti: IrTraitImpl 'm = tis.get i;
      let key: stl::string = trait_impl_key (&ti);
      if !(seen.contains (&key)) {
        seen.insert (key, true);
        out.push_back ti;
      }
      i <- i + 1;
    }
    ()
  };
  out
}

fn collect_name_types ['m: Region, 'r: Region](t: &IrType 'm, out: &Map 'r stl::string bool) -> () {
  match t.data {
    name_t name => { out.insert (name, true); () },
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

fn sort_decls_by_id ['m: Region](decls: &stl::vector (IrDecl 'm)) -> stl::vector (IrDecl 'm) {
  let res: stl::vector (IrDecl 'm) = *decls;
  let n: i64 = res.size ();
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
        res.set_at (j + 1, cur);
        j <- j - 1;
      } else {
        done <- true;
      }
    }
    res.set_at (j + 1, key);
    i <- i + 1;
  }
  res
}

fn topo_sort_alias_decls ['m: Region](decls: &stl::vector (IrDecl 'm)) -> Result (stl::vector (IrDecl 'm)) stl::string {
  region tmp : Global {
  let n: i64 = decls.size ();
  let name_to_id: Map tmp stl::string i64 = Map::mk [tmp, stl::string, i64] tmp;
  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    match d.data {
      alias_decl a => { name_to_id.insert (a.id, i); () },
      _ => ()
    }
    i <- i + 1;
  }

  let adj: stl::vector (stl::vector i64) = stl::vector::mk [stl::vector i64] ();
  let in_deg: stl::vector i64 = stl::vector::mk [i64] ();
  let k: i64 = 0;
  for k < n {
    adj.push_back (stl::vector::mk [i64] ());
    in_deg.push_back 0;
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
              let row: stl::vector i64 = adj.get dep_idx;
              row.push_back i2;
              adj.set_at (dep_idx, row);
              in_deg.set_at (i2, in_deg.get i2 + 1);
            }
          }
          ki <- ki + 1;
        }
      },
      _ => ()
    }
    i2 <- i2 + 1;
  }

  let queue: stl::vector i64 = stl::vector::mk [i64] ();
  let qi: i64 = 0;
  for qi < n {
    if in_deg.get qi == 0 {
      queue.push_back qi;
    }
    qi <- qi + 1;
  }

  let sorted: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();
  for queue.size () > 0 {
    let u: i64 = queue.get (queue.size () - 1);
    queue.pop_back ();
    sorted.push_back (decls.get u);
    let row: stl::vector i64 = adj.get u;
    let rn: i64 = row.size ();
    let ri: i64 = 0;
    for ri < rn {
      let v: i64 = row.get ri;
      let nd: i64 = in_deg.get v - 1;
      in_deg.set_at (v, nd);
      if nd == 0 {
        queue.push_back v;
      }
      ri <- ri + 1;
    }
  }

  if sorted.size () != n {
    return Result::err [stl::vector (IrDecl 'm), stl::string] (stl::string::from_view "cyclic dependency between type declarations");
  }
  Result::ok [stl::vector (IrDecl 'm), stl::string] sorted
  }
}

fn topo_sort_decls_res ['m: Region](decls: &stl::vector (IrDecl 'm)) -> Result (stl::vector (IrDecl 'm)) stl::string {
  let name_decls: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();
  let alias_decls: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();
  let trait_decls: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();
  let term_decls: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();
  let impl_decls: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();

  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl 'm = decls.get i;
    match d.data {
      name_decl _ => { name_decls.push_back d; },
      alias_decl _ => { alias_decls.push_back d; },
      trait_decl _ => { trait_decls.push_back d; },
      term_decl _ => { term_decls.push_back d; },
      impl_decl _ => { impl_decls.push_back d; }
    }
    i <- i + 1;
  }

  let s_names: stl::vector (IrDecl 'm) = sort_decls_by_id (&name_decls);
  let s_traits: stl::vector (IrDecl 'm) = sort_decls_by_id (&trait_decls);
  let s_terms: stl::vector (IrDecl 'm) = sort_decls_by_id (&term_decls);
  let s_impls: stl::vector (IrDecl 'm) = sort_decls_by_id (&impl_decls);

  let sorted_aliases: stl::vector (IrDecl 'm) = topo_sort_alias_decls (&alias_decls)?;

  let out: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();
  let a: i64 = 0;
  for a < s_names.size () { out.push_back (s_names.get a); a <- a + 1; }
  let b: i64 = 0;
  for b < sorted_aliases.size () { out.push_back (sorted_aliases.get b); b <- b + 1; }
  let c: i64 = 0;
  for c < s_traits.size () { out.push_back (s_traits.get c); c <- c + 1; }
  let e: i64 = 0;
  for e < s_terms.size () { out.push_back (s_terms.get e); e <- e + 1; }
  let f: i64 = 0;
  for f < s_impls.size () { out.push_back (s_impls.get f); f <- f + 1; }
  Result::ok [stl::vector (IrDecl 'm), stl::string] out
}

pub fn comp_topo_sort_decls ['m: Region](decls: &stl::vector (IrDecl 'm)) -> (Optional stl::string, stl::vector (IrDecl 'm)) {
  match topo_sort_decls_res decls {
    ok sorted => (Optional::none [stl::string] (), sorted),
    err msg => (Optional::make_optional [stl::string] msg, stl::vector::mk [IrDecl 'm] ())
  }
}

fn finalize_decls ['m: Region](decls: &stl::vector (IrDecl 'm)) -> (Optional stl::string, stl::vector (IrDecl 'm)) {
  let cleaned: stl::vector (IrDecl 'm) = clean_decls decls;
  comp_topo_sort_decls (&cleaned)
}

pub fn comp_finalize_decls ['m: Region](decls: &stl::vector (IrDecl 'm)) -> (Optional stl::string, stl::vector (IrDecl 'm)) {
  finalize_decls decls
}

pub fn operator_type ['m: Region](mod_reg: RegionHandle 'm, op: StringView) -> IrType 'm {
  let bool_t: IrType 'm = IrType::new_name (stl::string::from_view "bool");
  let a_var: IrType 'm = IrType::new_var (stl::string::from_view "a");
  let tp_a: TypeParam 'm (IrType 'm) = struct {
    var = stl::string::from_view "a",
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
