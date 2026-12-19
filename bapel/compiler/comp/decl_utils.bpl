implements bapel.compiler.comp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.compiler.ts
  bapel.core
  bapel.region
}

fn clean_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out = Vec::mk mod_reg;
  region tmp : Global {
    let seen = Map::mk tmp;
    for d in decls {
      let id = d.id mod_reg;
      if !(seen.contains (&id)) {
        seen.insert (id, true);
        out.push d;
        ()
      }
    }
    ()
  };
  out
}

fn clean_trait_impls ['m: Region](mod_reg: RegionHandle 'm, tis: &Vec 'm (IrTraitImpl 'm)) -> Vec 'm (IrTraitImpl 'm) {
  let out = Vec::mk mod_reg;
  region tmp : Global {
    let seen = Set::mk tmp;
    for ti in tis {
      let key = ti.key tmp;
      if !(seen.contains &key) {
        seen.insert key;
        out.push ti;
        ()
      }
    }
    ()
  };
  out
}

fn sort_decls_by_id ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let res = Vec::mk mod_reg;
  let n = decls.size ();
  for d in decls {
    res.push d;
  }
  for i in Range::mk (1, n) {
    let key = res.get i;
    let key_id = key.id mod_reg;
    let j = i - 1;
    let done = false;
    for j >= 0 && !done {
      let cur = res.get j;
      let cur_id = cur.id mod_reg;
      if cur_id > key_id {
        res.set (j + 1, cur);
        j <- j - 1;
      } else {
        done <- true;
      }
    }
    res.set (j + 1, key);
  }
  res
}

fn comp_topo_sort_alias_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Result (Vec 'm (IrDecl 'm)) (String 'm) {
  region tmp : Global {
  let n = decls.size ();
  let name_to_id = Map::mk tmp;
  for i in Range::mk (0, n) {
    let d = decls.get i;
    match d.data {
      alias_decl a => { name_to_id.insert (a.id, i); () },
      _ => ()
    }
  }

  let adj = Vec::mk tmp;
  let in_deg = Vec::mk tmp;
  for k in Range::mk (0, n) {
    adj.push (Vec::mk tmp);
    in_deg.push 0;
  }

  for i2 in Range::mk (0, n) {
    let d = decls.get i2;
    match d.data {
      alias_decl a => {
        let names = Set::mk tmp;
        a.typ.get_free_names &names;
        let keys = names.values ();
        for nm in keys {
          match name_to_id.get (&nm) {
            some dep_idx => {
              if dep_idx != i2 {
                let row = adj.get dep_idx;
                row.push i2;
                in_deg.set (i2, in_deg.get i2 + 1);
              }
            },
            none _ => ()
          }
        }
      },
      _ => ()
    }
  }

  let queue = Vec::mk tmp;
  for qi in Range::mk (0, n) {
    if in_deg.get qi == 0 {
      queue.push qi;
      ()
    }
  }

  let sorted = Vec::mk mod_reg;
  for queue.size () > 0 {
    let u = queue.get (queue.size () - 1);
    queue.pop_back ();
    sorted.push (decls.get u);
    let row = adj.get u;
    for v in row {
      let nd = in_deg.get v - 1;
      in_deg.set (v, nd);
      if nd == 0 {
        queue.push v;
        ()
      }
    }
  }

  if sorted.size () != n {
    return Result::err "cyclic dependency between type declarations";
  }
  Result::ok sorted
  }
}

fn topo_sort_decls_res ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Result (Vec 'm (IrDecl 'm)) (String 'm) {
  let name_decls = Vec::mk mod_reg;
  let alias_decls = Vec::mk mod_reg;
  let trait_decls = Vec::mk mod_reg;
  let term_decls = Vec::mk mod_reg;
  let impl_decls = Vec::mk mod_reg;

  for d in decls {
    match d.data {
      name_decl _ => { name_decls.push d; () },
      alias_decl _ => { alias_decls.push d; () },
      trait_decl _ => { trait_decls.push d; () },
      term_decl _ => { term_decls.push d; () },
      impl_decl _ => { impl_decls.push d; () }
    }
  }

  let s_names = sort_decls_by_id (mod_reg, &name_decls);
  let s_traits = sort_decls_by_id (mod_reg, &trait_decls);
  let s_terms = sort_decls_by_id (mod_reg, &term_decls);
  let s_impls = sort_decls_by_id (mod_reg, &impl_decls);

  let sorted_aliases = comp_topo_sort_alias_decls (mod_reg, &alias_decls)?;

  let out = Vec::mk mod_reg;
  for x in s_names { out.push x; }
  for x in sorted_aliases { out.push x; }
  for x in s_traits { out.push x; }
  for x in s_terms { out.push x; }
  for x in s_impls { out.push x; }
  Result::ok out
}

fn comp_topo_sort_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> (Optional (String 'm), Vec 'm (IrDecl 'm)) {
  match topo_sort_decls_res (mod_reg, decls) {
    ok sorted => (Optional::none (), sorted),
    err msg => (Optional::some msg, Vec::mk mod_reg)
  }
}

fn comp_finalize_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> (Optional (String 'm), Vec 'm (IrDecl 'm)) {
  let cleaned = clean_decls (mod_reg, decls);
  comp_topo_sort_decls (mod_reg, &cleaned)
}
