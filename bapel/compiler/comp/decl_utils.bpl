implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
  bapel.compiler.ts
}

fn clean_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out = Vec::mk mod_reg;
  region tmp : Global {
    let seen = Map::mk tmp;
    let n = decls.size ();
    let i = 0;
    for i < n {
      let d = decls.get i;
      let id = d.id mod_reg;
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

fn clean_trait_impls ['m: Region](mod_reg: RegionHandle 'm, tis: &Vec 'm (IrTraitImpl 'm)) -> Vec 'm (IrTraitImpl 'm) {
  let out = Vec::mk mod_reg;
  region tmp : Global {
    let seen = Set::mk tmp;
    let n = tis.size ();
    let i = 0;
    for i < n {
      let ti = tis.get i;
      let key = ti.key tmp;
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

fn sort_decls_by_id ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let res = Vec::mk mod_reg;
  let n = decls.size ();
  let ci = 0;
  for ci < n {
    res.push (decls.get ci);
    ci <- ci + 1;
  }
  let i = 1;
  for i < n {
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
    i <- i + 1;
  }
  res
}

fn comp_topo_sort_alias_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Result (Vec 'm (IrDecl 'm)) (String 'm) {
  region tmp : Global {
  let n = decls.size ();
  let name_to_id = Map::mk tmp;
  let i = 0;
  for i < n {
    let d = decls.get i;
    match d.data {
      alias_decl a => { name_to_id.insert (a.id, i); () },
      _ => ()
    }
    i <- i + 1;
  }

  let adj = Vec::mk tmp;
  let in_deg = Vec::mk tmp;
  let k = 0;
  for k < n {
    adj.push (Vec::mk tmp);
    in_deg.push 0;
    k <- k + 1;
  }

  let i2 = 0;
  for i2 < n {
    let d = decls.get i2;
    match d.data {
      alias_decl a => {
        let names = Set::mk tmp;
        a.typ.get_free_names &names;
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

  let queue = Vec::mk tmp;
  let qi = 0;
  for qi < n {
    if in_deg.get qi == 0 {
      queue.push qi;
      ()
    }
    qi <- qi + 1;
  }

  let sorted = Vec::mk mod_reg;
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

  let sorted_aliases = comp_topo_sort_alias_decls (mod_reg, &alias_decls)?;

  let out = Vec::mk mod_reg;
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
  Result::ok out
}

fn comp_topo_sort_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> (Optional (String 'm), Vec 'm (IrDecl 'm)) {
  match topo_sort_decls_res (mod_reg, decls) {
    ok sorted => (Optional::none (), sorted),
    err msg => (Optional::make_optional msg, Vec::mk mod_reg)
  }
}

fn comp_finalize_decls ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> (Optional (String 'm), Vec 'm (IrDecl 'm)) {
  let cleaned = clean_decls (mod_reg, decls);
  comp_topo_sort_decls (mod_reg, &cleaned)
}
