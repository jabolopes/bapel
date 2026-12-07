implements bapel.compiler.comp

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
  bapel.compiler.ts
}

pub fn clean_decls(decls: &Vector IrDecl) -> Vector IrDecl {
  let out: Vector IrDecl = Vector::mk [IrDecl] ();
  let seen: Map String bool = Map::mk [String, bool] ();
  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl = decls.get i;
    let id: String = d.id ();
    if !(seen.contains (&id)) {
      seen.insert (id, true);
      out.push_back d;
    }
    i <- i + 1;
  }
  out
}

fn trait_impl_key(ti: &IrTraitImpl) -> String {
  let s: String = String::from_view "";
  match (*ti).case_val {
    inherent_impl _ => {
      s.append "inherent:";
      let tn: String = (*ti).type_name.to_string ();
      s.append (tn.view ());
    },
    trait_impl _ => {
      s.append "trait:";
      let tt: String = (*ti).trait_type.to_string ();
      let tn: String = (*ti).type_name.to_string ();
      s.append (tt.view ());
      s.append ":";
      s.append (tn.view ());
    }
  }
  let n: i64 = (*ti).methods.size ();
  let i: i64 = 0;
  for i < n {
    let m: IrFunction = (*ti).methods.get i;
    s.append ":";
    s.append (m.id.view ());
    i <- i + 1;
  }
  s
}

pub fn clean_trait_impls(tis: &Vector IrTraitImpl) -> Vector IrTraitImpl {
  let out: Vector IrTraitImpl = Vector::mk [IrTraitImpl] ();
  let seen: Map String bool = Map::mk [String, bool] ();
  let n: i64 = tis.size ();
  let i: i64 = 0;
  for i < n {
    let ti: IrTraitImpl = tis.get i;
    let key: String = trait_impl_key (&ti);
    if !(seen.contains (&key)) {
      seen.insert (key, true);
      out.push_back ti;
    }
    i <- i + 1;
  }
  out
}

fn collect_name_types(t: &IrType, out: &Map String bool) -> () {
  match (*t).data {
    name_t name => { out.insert (name, true); },
    app_t a => {
      collect_name_types (a.fun.get (), out);
      collect_name_types (a.arg.get (), out);
    },
    fun_t f => {
      collect_name_types (f.arg.get (), out);
      collect_name_types (f.ret.get (), out);
    },
    forall_t fa => { collect_name_types (fa.body.get (), out); },
    lambda_t l => { collect_name_types (l.body.get (), out); },
    mu_t m => { collect_name_types (m.body.get (), out); },
    struct_t fields => {
      let n: i64 = fields.size ();
      let i: i64 = 0;
      for i < n {
        let f: NamedType IrType = fields.get i;
        collect_name_types (f.typ.get (), out);
        i <- i + 1;
      }
    },
    tuple_t elems => {
      let n: i64 = elems.size ();
      let i: i64 = 0;
      for i < n {
        let e: IrType = elems.get i;
        collect_name_types (&e, out);
        i <- i + 1;
      }
    },
    variant_t tags => {
      let n: i64 = tags.size ();
      let i: i64 = 0;
      for i < n {
        let tag: NamedType IrType = tags.get i;
        collect_name_types (tag.typ.get (), out);
        i <- i + 1;
      }
    },
    array_t arr => { collect_name_types (arr.elem.get (), out); },
    _ => ()
  }
}

fn sort_decls_by_id(decls: &Vector IrDecl) -> Vector IrDecl {
  let res: Vector IrDecl = *decls;
  let n: i64 = res.size ();
  let i: i64 = 1;
  for i < n {
    let key: IrDecl = res.get i;
    let key_id: String = key.id ();
    let j: i64 = i - 1;
    let done: bool = false;
    for j >= 0 && !done {
      let cur: IrDecl = res.get j;
      let cur_id: String = cur.id ();
      if cur_id > key_id {
        res.set_at (j + 1, cur);
        j <- j - 1;
        ()
      } else {
        done <- true;
        ()
      }
    }
    res.set_at (j + 1, key);
    i <- i + 1;
  }
  res
}

fn topo_sort_alias_decls(decls: &Vector IrDecl) -> Result (Vector IrDecl) String {
  let n: i64 = decls.size ();
  let name_to_id: Map String i64 = Map::mk [String, i64] ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl = decls.get i;
    match d.data {
      alias_decl a => { name_to_id.insert (a.id, i); },
      _ => ()
    }
    i <- i + 1;
  }

  let adj: Vector (Vector i64) = Vector::mk [Vector i64] ();
  let in_deg: Vector i64 = Vector::mk [i64] ();
  let k: i64 = 0;
  for k < n {
    adj.push_back (Vector::mk [i64] ());
    in_deg.push_back 0;
    k <- k + 1;
  }

  let i2: i64 = 0;
  for i2 < n {
    let d: IrDecl = decls.get i2;
    match d.data {
      alias_decl a => {
        let names: Map String bool = Map::mk [String, bool] ();
        collect_name_types (&(a.typ), &names);
        let keys: Vector String = names.keys ();
        let kn: i64 = keys.size ();
        let ki: i64 = 0;
        for ki < kn {
          let nm: String = keys.get ki;
          let opt: Optional i64 = name_to_id.get (&nm);
          if opt.has_value () {
            let dep_idx: i64 = opt.get_value ();
            if dep_idx != i2 {
              let row: Vector i64 = adj.get dep_idx;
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

  let queue: Vector i64 = Vector::mk [i64] ();
  let qi: i64 = 0;
  for qi < n {
    if in_deg.get qi == 0 {
      queue.push_back qi;
    }
    qi <- qi + 1;
  }

  let sorted: Vector IrDecl = Vector::mk [IrDecl] ();
  for queue.size () > 0 {
    let u: i64 = queue.get (queue.size () - 1);
    queue.pop_back ();
    sorted.push_back (decls.get u);
    let row: Vector i64 = adj.get u;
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
    return Result::err [Vector IrDecl, String] (String::from_view "cyclic dependency between type declarations");
  }
  Result::ok [Vector IrDecl, String] sorted
}

fn topo_sort_decls_res(decls: &Vector IrDecl) -> Result (Vector IrDecl) String {
  let name_decls: Vector IrDecl = Vector::mk [IrDecl] ();
  let alias_decls: Vector IrDecl = Vector::mk [IrDecl] ();
  let trait_decls: Vector IrDecl = Vector::mk [IrDecl] ();
  let term_decls: Vector IrDecl = Vector::mk [IrDecl] ();
  let impl_decls: Vector IrDecl = Vector::mk [IrDecl] ();

  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl = decls.get i;
    match d.data {
      name_decl _ => { name_decls.push_back d; },
      alias_decl _ => { alias_decls.push_back d; },
      trait_decl _ => { trait_decls.push_back d; },
      term_decl _ => { term_decls.push_back d; },
      impl_decl _ => { impl_decls.push_back d; }
    }
    i <- i + 1;
  }

  let s_names: Vector IrDecl = sort_decls_by_id (&name_decls);
  let s_traits: Vector IrDecl = sort_decls_by_id (&trait_decls);
  let s_terms: Vector IrDecl = sort_decls_by_id (&term_decls);
  let s_impls: Vector IrDecl = sort_decls_by_id (&impl_decls);

  let sorted_aliases: Vector IrDecl = topo_sort_alias_decls (&alias_decls)?;

  let out: Vector IrDecl = Vector::mk [IrDecl] ();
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
  Result::ok [Vector IrDecl, String] out
}

pub fn comp_topo_sort_decls(decls: &Vector IrDecl) -> (Optional String, Vector IrDecl) {
  match topo_sort_decls_res decls {
    ok sorted => (Optional::none [String] (), sorted),
    err msg => (Optional::make_optional [String] msg, Vector::mk [IrDecl] ())
  }
}

fn finalize_decls(decls: &Vector IrDecl) -> (Optional String, Vector IrDecl) {
  let cleaned: Vector IrDecl = clean_decls decls;
  comp_topo_sort_decls (&cleaned)
}

pub fn comp_finalize_decls(decls: &Vector IrDecl) -> (Optional String, Vector IrDecl) {
  finalize_decls decls
}

pub fn operator_type(op: StringView) -> IrType {
  let bool_t: IrType = IrType::new_name (String::from_view "bool");
  let a_var: IrType = IrType::new_var (String::from_view "a");
  let tp_a: TypeParam IrType = struct {
    var = String::from_view "a",
    kind = IrKind::new_type (),
    bounds = Vector::mk [IrType] ()
  };
  if op == "||" || op == "&&" {
    let args: Vector IrType = Vector::mk [IrType] ();
    args.push_back bool_t;
    args.push_back bool_t;
    return IrType::new_fun (IrType::new_tuple args, bool_t);
  }
  if op == "!" {
    return IrType::new_fun (bool_t, bool_t);
  }
  if op == "!=" || op == "==" || op == ">" || op == ">=" || op == "<" || op == "<=" {
    let args: Vector IrType = Vector::mk [IrType] ();
    args.push_back a_var;
    args.push_back a_var;
    return IrType::new_forall (tp_a, IrType::new_fun (IrType::new_tuple args, bool_t));
  }
  if op == "+" || op == "-" || op == "*" || op == "/" {
    let args: Vector IrType = Vector::mk [IrType] ();
    args.push_back a_var;
    args.push_back a_var;
    return IrType::new_forall (tp_a, IrType::new_fun (IrType::new_tuple args, a_var));
  }
  IrType::new_tuple (Vector::mk [IrType] ())
}
