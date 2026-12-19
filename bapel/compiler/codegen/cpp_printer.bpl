implements bapel.compiler.codegen.cpp

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.region
}

pub type CppPrinter ['m: Region, 'o: Region] = struct {
  mod_reg: RegionHandle 'm,
  out_reg: RegionHandle 'o,
  out: StringBuilder 'o,
  mode: PrinterMode,
  idgen: i64,
  position: Position,
  auto_type: bool,
  last_term: bool,
  var_destination: String 'm,
  mu_self_names: Map 'o (String 'm) (String 'm),
  in_variant_base: bool,
  mod: &IrTypedModule 'm,
  decl_by_id: Map 'o (String 'm) (IrDecl 'm),
  trait_by_id: Map 'o (String 'm) (IrDecl 'm),
  fn_names: Set 'o (String 'm),
  mu_name_by_hash: Map 'o (String 'm) (String 'm),
  decl_by_hash: Map 'o (String 'm) (IrDecl 'm)
}

pub fn is_type_decl ['m: Region](d: &IrDecl 'm) -> bool {
  match d.data {
    name_decl _ => true,
    alias_decl _ => true,
    _ => false
  }
}

pub fn hash_type ['m: Region](mod_reg: RegionHandle 'm, typ: &IrType 'm) -> String 'm {
  let s = typ.to_string mod_reg;
  fnv1a_hash_str (mod_reg, s)
}

pub fn canonical_mu_hash ['m: Region](mod_reg: RegionHandle 'm, typ: &IrType 'm) -> String 'm {
  match typ.data {
    mu_t m => {
      let mu_name: String 'm = "__mu";
      let target = IrType::new_var mu_name;
      let norm_body = IrType::substitute_var (m.body.as_raw (), mod_reg, m.var, &target);
      let norm = IrType::new_mu (mod_reg, mu_name, m.kind, norm_body);
      hash_type (mod_reg, &norm)
    },
    _ => hash_type (mod_reg, typ)
  }
}

pub fn find_decl_in_list ['m: Region, 's: Region](mod_reg: RegionHandle 'm, list: &Vec 'm (IrDecl 'm), id: String 's) -> Optional (IrDecl 'm) {
  let n = list.size ();
  let i = 0;
  for i < n {
    let d = list.get_ptr i;
    let did = d.id mod_reg;
    if String::eq (did, id) {
      return Optional::some (d.get ());
    }
    i <- i + 1;
  }
  Optional::none ()
}

pub fn find_mu_name_in_list ['m: Region](mod_reg: RegionHandle 'm, list: &Vec 'm (IrDecl 'm), h: String 'm) -> String 'm {
  let n = list.size ();
  let i = 0;
  for i < n {
    let d = list.get_ptr i;
    match d.data {
      alias_decl ad => {
        let lbody = ad.typ.lambda_body ();
        match lbody.data {
          mu_t _ => {
            if canonical_mu_hash (mod_reg, &lbody) == h {
              return ad.id;
            }
            ()
          },
          _ => ()
        }
      },
      _ => ()
    }
    i <- i + 1;
  }
  let empty: String 'm = "";
  empty
}

fn named_ids_equal ['m: Region](a: &Vec 'm (NamedType 'm (IrType 'm)), b: &Vec 'm (NamedType 'm (IrType 'm))) -> bool {
  let na = a.size ();
  let nb = b.size ();
  if na != nb {
    return false;
  }
  let i = 0;
  let ok = true;
  for i < na && ok {
    let fa = a.get i;
    let fb = b.get i;
    if fa.id != fb.id {
      ok <- false;
    }
    i <- i + 1;
  }
  ok
}

fn named_types_match_shape ['m: Region](tbody: &IrType 'm, dbody: &IrType 'm) -> bool {
  match tbody.data {
    struct_t tfields => match dbody.data {
      struct_t dfields => named_ids_equal (&tfields, &dfields),
      _ => false
    },
    variant_t ttags => match dbody.data {
      variant_t dtags => named_ids_equal (&ttags, &dtags),
      _ => false
    },
    _ => false
  }
}

pub fn match_mu_shape_in_list ['m: Region](list: &Vec 'm (IrDecl 'm), tbody: &IrType 'm) -> Optional (IrDecl 'm) {
  let n = list.size ();
  let i = 0;
  for i < n {
    let d = list.get i;
    match d.data {
      alias_decl ad => {
        let lbody = ad.typ.lambda_body ();
        match lbody.data {
          mu_t dm => {
            if named_types_match_shape (tbody, dm.body.as_raw ()) {
              return Optional::some d;
            }
            ()
          },
          _ => ()
        }
      },
      _ => ()
    }
    i <- i + 1;
  }
  Optional::none ()
}

pub fn find_trait_decl_in_list ['m: Region, 's: Region](list: &Vec 'm (IrDecl 'm), id: String 's) -> Optional (IrDecl 'm) {
  let n = list.size ();
  let i = 0;
  for i < n {
    let d = list.get i;
    match d.data {
      trait_decl td => {
        if String::eq (td.id, id) {
          return Optional::some d;
        }
        ()
      },
      _ => ()
    }
    i <- i + 1;
  }
  Optional::none ()
}

impl ['m: Region, 'o: Region] CppPrinter 'm 'o {
  fn index_decls_pass1(self: &Self, list: &Vec 'm (IrDecl 'm)) -> () {
    let n = list.size ();
    let i = 0;
    for i < n {
      let d = list.get i;
      let id = d.id self.mod_reg;
      if !(id.empty ()) && !(self.decl_by_id.contains (&id)) {
        self.decl_by_id.insert (id, d);
        ()
      }
      match d.data {
        trait_decl td => {
          if !(self.trait_by_id.contains (&(td.id))) {
            self.trait_by_id.insert (td.id, d);
            ()
          }
        },
        alias_decl ad => {
          if ad.typ.is_mu_alias () {
            let h = canonical_mu_hash (self.mod_reg, &(ad.typ));
            if !(self.mu_name_by_hash.contains (&h)) {
              self.mu_name_by_hash.insert (h, ad.id);
              ()
            }
          }
        },
        _ => ()
      }
      i <- i + 1;
    }
    ()
  }

  fn index_decls_hashes(self: &Self, list: &Vec 'm (IrDecl 'm)) -> () {
    let n = list.size ();
    let i = 0;
    for i < n {
      let d = list.get i;
      match d.data {
        alias_decl ad => {
          let h = CppPrinter::canonical_hash_type (self, &(ad.typ));
          if is_anonymous_type_id ad.id {
            self.decl_by_hash.insert (h, d);
            ()
          } else if !(self.decl_by_hash.contains (&h)) {
            self.decl_by_hash.insert (h, d);
            ()
          }
        },
        _ => ()
      }
      i <- i + 1;
    }
    ()
  }

  fn mk(mod_reg: RegionHandle 'm, out_reg: RegionHandle 'o, mode: PrinterMode, mod: &IrTypedModule 'm) -> Self {
    let p: CppPrinter 'm 'o = struct {
      mod_reg = mod_reg,
      out_reg = out_reg,
      out = StringBuilder::mk ['o] out_reg,
      mode = mode,
      idgen = 0,
      position = variant { Position type_position = () },
      auto_type = false,
      last_term = false,
      var_destination = "",
      mu_self_names = Map::mk out_reg,
      in_variant_base = false,
      mod = mod,
      decl_by_id = Map::mk out_reg,
      trait_by_id = Map::mk out_reg,
      fn_names = Set::mk out_reg,
      mu_name_by_hash = Map::mk out_reg,
      decl_by_hash = Map::mk out_reg
    };
    CppPrinter::index_decls_pass1 (&p, &(mod.decls));
    CppPrinter::index_decls_pass1 (&p, &(mod.import_decls));
    let fn_n = mod.functions.size ();
    let fi = 0;
    for fi < fn_n {
      let f = mod.functions.get fi;
      p.fn_names.insert f.id;
      fi <- fi + 1;
    }
    CppPrinter::index_decls_hashes (&p, &(mod.decls));
    CppPrinter::index_decls_hashes (&p, &(mod.import_decls));
    p
  }

  fn write ['s: Region](self: &Self, s: String 's) -> () {
    self.out.append s;
    ()
  }

  fn gen_id(self: &Self) -> String 'm {
    let id = self.idgen;
    self.idgen <- id + 1;
    let res = StringBuilder::mk self.mod_reg;
    res.append "__v_";
    res.append_i64 id;
    res.freeze ()
  }

  fn find_decl ['s: Region](self: &Self, id: String 's) -> Optional (IrDecl 'm) {
    let k = String::from_view (self.mod_reg, id);
    self.decl_by_id.get (&k)
  }

  fn normalize_mu_refs(self: &Self, typ: &IrType 'm) -> IrType 'm {
    match typ.data {
      mu_t _ => {
        let h = canonical_mu_hash (self.mod_reg, typ);
        match self.mu_name_by_hash.get (&h) {
          some name => return IrType::new_name name,
          none _ => ()
        }
        *typ
      },
      app_t a => IrType::new_app (self.mod_reg, 
        CppPrinter::normalize_mu_refs (self, a.fun.as_raw ()),
        CppPrinter::normalize_mu_refs (self, a.arg.as_raw ())
      ),
      array_t arr => IrType::new_array (self.mod_reg, 
        CppPrinter::normalize_mu_refs (self, arr.elem.as_raw ()),
        arr.size
      ),
      fun_t fn_t => IrType::new_fun (self.mod_reg, 
        CppPrinter::normalize_mu_refs (self, fn_t.arg.as_raw ()),
        CppPrinter::normalize_mu_refs (self, fn_t.ret.as_raw ())
      ),
      struct_t fields => {
        let new_fields = Vec::mk self.mod_reg;
        let n = fields.size ();
        let i = 0;
        for i < n {
          let f = fields.get i;
          new_fields.push (struct {
            id = f.id,
            typ = self.mod_reg.alloc (CppPrinter::normalize_mu_refs (self, f.typ.as_raw ()))
          });
          i <- i + 1;
        }
        IrType::new_struct new_fields
      },
      tuple_t elems => {
        let new_elems = Vec::mk self.mod_reg;
        let n = elems.size ();
        let i = 0;
        for i < n {
          let e = elems.get i;
          new_elems.push (CppPrinter::normalize_mu_refs (self, &e));
          i <- i + 1;
        }
        IrType::new_tuple new_elems
      },
      variant_t tags => {
        let new_tags = Vec::mk self.mod_reg;
        let n = tags.size ();
        let i = 0;
        for i < n {
          let tag = tags.get i;
          new_tags.push (struct {
            id = tag.id,
            typ = self.mod_reg.alloc (CppPrinter::normalize_mu_refs (self, tag.typ.as_raw ()))
          });
          i <- i + 1;
        }
        IrType::new_variant new_tags
      },
      _ => *typ
    }
  }

  fn canonical_hash_type(self: &Self, typ: &IrType 'm) -> String 'm {
    match typ.data {
      mu_t _ => canonical_mu_hash (self.mod_reg, typ),
      _ => {
        let norm = CppPrinter::normalize_mu_refs (self, typ);
        hash_type (self.mod_reg, &norm)
      }
    }
  }

  fn find_decl_for_hash_in_list(self: &Self, list: &Vec 'm (IrDecl 'm), target_hash: String 'm) -> Optional (IrDecl 'm) {
    let fallback: Optional (IrDecl 'm) = Optional::none ();
    let has_fallback = false;
    let n = list.size ();
    let i = 0;
    for i < n {
      let d = list.get_ptr i;
      match d.data {
        alias_decl ad => {
          if CppPrinter::canonical_hash_type (self, &(ad.typ)) == target_hash {
            if is_anonymous_type_id ad.id {
              return Optional::some (d.get ());
            }
            if !has_fallback {
              fallback <- Optional::some (d.get ());
              has_fallback <- true;
            }
          }
          ()
        },
        _ => ()
      }
      i <- i + 1;
    }
    fallback
  }

  fn find_decl_for_type(self: &Self, typ: &IrType 'm) -> Optional (IrDecl 'm) {
    let target_hash = CppPrinter::canonical_hash_type (self, typ);
    match self.decl_by_hash.get (&target_hash) {
      some d => return Optional::some d,
      none _ => ()
    }

    let m = self.mod;
    match typ.data {
      mu_t tm => {
        let tbody = tm.body.as_raw ();
        match match_mu_shape_in_list (&(m.decls), tbody) {
          some d => return Optional::some d,
          none _ => ()
        }
        match_mu_shape_in_list (&(m.import_decls), tbody)
      },
      _ => Optional::none ()
    }
  }

  fn find_trait_decl ['s: Region](self: &Self, id: String 's) -> Optional (IrDecl 'm) {
    let k = String::from_view (self.mod_reg, id);
    self.trait_by_id.get (&k)
  }

  fn has_function ['s: Region](self: &Self, id: String 's) -> bool {
    let k = String::from_view (self.mod_reg, id);
    self.fn_names.contains (&k)
  }

  fn to_id ['s: Region](self: &Self, id: String 's) -> String 'm {
    let last_pos = rfind_colon_colon id;
    if last_pos >= 0 {
      let type_pfx = id.substr (0, last_pos);
      let method_name = id.substr (last_pos + 2, id.size () - (last_pos + 2));
      let opt_d = CppPrinter::find_decl (self, type_pfx);
      match opt_d {
        some d => {
          if is_type_decl (&d) {
            let res = StringBuilder::mk self.mod_reg;
            res.append "::";
            let inh = inherent_cpp_name (self.mod_reg, d.module_id, type_pfx);
            res.append inh;
            res.append "::";
            res.append method_name;
            return res.freeze ();
          }
        },
        none _ => ()
      }
      let res = StringBuilder::mk self.mod_reg;
      res.append "::";
      res.append id;
      return res.freeze ();
    }
    String::from_view (self.mod_reg, id)
  }
}
