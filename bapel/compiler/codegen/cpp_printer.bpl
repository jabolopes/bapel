implements bapel.compiler.codegen.cpp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

pub type CppPrinter ['m: Region] = struct {
  mod_reg: RegionHandle 'm,
  out: 'm.MutPtr (StringBuilder 'm),
  mode: PrinterMode,
  idgen: i64,
  position: Position,
  auto_type: bool,
  last_term: bool,
  var_destination: stl::string,
  mu_self_names: 'm.MutPtr (Map 'm stl::string stl::string),
  in_variant_base: bool,
  mod: &IrTypedModule 'm
}

pub fn is_type_decl ['m: Region](d: &IrDecl 'm) -> bool {
  match d.data {
    name_decl _ => true,
    alias_decl _ => true,
    _ => false
  }
}

pub fn hash_type ['m: Region](typ: &IrType 'm) -> stl::string {
  let s: stl::string = ir_type_to_string typ;
  fnv1a_hash_str (s.view ())
}

pub fn canonical_mu_hash ['m: Region](mod_reg: RegionHandle 'm, typ: &IrType 'm) -> stl::string {
  match typ.data {
    mu_t m => {
      let mu_name: stl::string = stl::string::from_view "__mu";
      let target: IrType 'm = IrType::new_var mu_name;
      let norm_body: IrType 'm = IrType::substitute_var (m.body.as_raw (), mod_reg, &(m.var), &target);
      let norm: IrType 'm = IrType::new_mu (mod_reg, mu_name, m.kind, norm_body);
      hash_type (&norm)
    },
    _ => hash_type typ
  }
}

pub fn find_decl_in_list ['m: Region](list: &stl::vector (IrDecl 'm), id: &stl::string) -> Optional (IrDecl 'm) {
  let n: i64 = list.size ();
  let i: i64 = 0;
  for i < n {
    let d: &IrDecl 'm = list.get_ptr i;
    let did: stl::string = IrDecl::id d;
    if did == *id {
      return Optional::make_optional [IrDecl 'm] (*d);
    }
    i <- i + 1;
  }
  Optional::none [IrDecl 'm] ()
}

pub fn find_mu_name_in_list ['m: Region](mod_reg: RegionHandle 'm, list: &stl::vector (IrDecl 'm), h: &stl::string) -> stl::string {
  let n: i64 = list.size ();
  let i: i64 = 0;
  for i < n {
    let d: &IrDecl 'm = list.get_ptr i;
    match d.data {
      alias_decl ad => {
        let lbody: IrType 'm = ad.typ.lambda_body ();
        match lbody.data {
          mu_t _ => {
            if canonical_mu_hash (mod_reg, &lbody) == *h {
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
  stl::string::from_view ""
}

fn named_ids_equal ['m: Region](a: &stl::vector (NamedType 'm (IrType 'm)), b: &stl::vector (NamedType 'm (IrType 'm))) -> bool {
  let na: i64 = a.size ();
  let nb: i64 = b.size ();
  if na != nb {
    return false;
  }
  let i: i64 = 0;
  let ok: bool = true;
  for i < na && ok {
    let fa: NamedType 'm (IrType 'm) = a.get i;
    let fb: NamedType 'm (IrType 'm) = b.get i;
    if fa.id != fb.id {
      ok <- false;
    }
    i <- i + 1;
  }
  ok
}

pub fn match_mu_shape_in_list ['m: Region](list: &stl::vector (IrDecl 'm), tbody: &IrType 'm) -> Optional (IrDecl 'm) {
  let n: i64 = list.size ();
  let i: i64 = 0;
  let found: Optional (IrDecl 'm) = Optional::none [IrDecl 'm] ();
  for i < n && !(found.has_value ()) {
    let d: IrDecl 'm = list.get i;
    match d.data {
      alias_decl ad => {
        let lbody: IrType 'm = ad.typ.lambda_body ();
        match lbody.data {
          mu_t dm => {
            let dbody: &IrType 'm = dm.body.as_raw ();
            match tbody.data {
              struct_t tfields => {
                match dbody.data {
                  struct_t dfields => {
                    if named_ids_equal (&tfields, &dfields) {
                      found <- Optional::make_optional [IrDecl 'm] d;
                    }
                    ()
                  },
                  _ => ()
                }
              },
              variant_t ttags => {
                match dbody.data {
                  variant_t dtags => {
                    if named_ids_equal (&ttags, &dtags) {
                      found <- Optional::make_optional [IrDecl 'm] d;
                    }
                    ()
                  },
                  _ => ()
                }
              },
              _ => ()
            }
          },
          _ => ()
        }
      },
      _ => ()
    }
    i <- i + 1;
  }
  found
}

pub fn find_trait_decl_in_list ['m: Region](list: &stl::vector (IrDecl 'm), id: &stl::string) -> Optional (IrDecl 'm) {
  let n: i64 = list.size ();
  let i: i64 = 0;
  let found: Optional (IrDecl 'm) = Optional::none [IrDecl 'm] ();
  for i < n && !(found.has_value ()) {
    let d: IrDecl 'm = list.get i;
    match d.data {
      trait_decl td => {
        if td.id == *id {
          found <- Optional::make_optional [IrDecl 'm] d;
        }
        ()
      },
      _ => ()
    }
    i <- i + 1;
  }
  found
}

impl ['m: Region] CppPrinter 'm {
  fn mk(mod_reg: RegionHandle 'm, mode: PrinterMode, mod: &IrTypedModule 'm) -> Self {
    struct {
      mod_reg = mod_reg,
      out = mod_reg.alloc (StringBuilder::mk ['m] mod_reg),
      mode = mode,
      idgen = 0,
      position = variant { Position type_position = () },
      auto_type = false,
      last_term = false,
      var_destination = stl::string::from_view "",
      mu_self_names = mod_reg.alloc (Map::mk ['m, stl::string, stl::string] mod_reg),
      in_variant_base = false,
      mod = mod
    }
  }

  fn write(self: &Self, s: StringView) -> () {
    let sb: &StringBuilder 'm = self.out.as_raw ();
    sb.append s;
    ()
  }

  fn write_str(self: &Self, s: &stl::string) -> () {
    let sb: &StringBuilder 'm = self.out.as_raw ();
    sb.append (s.view ());
    ()
  }

  fn gen_id(self: &Self) -> stl::string {
    let id: i64 = self.idgen;
    self.idgen <- id + 1;
    let res: stl::string = stl::string::from_view "__v_";
    let num: stl::string = i64_to_string id;
    res.append (num.view ());
    res
  }

  fn find_decl(self: &Self, id: &stl::string) -> Optional (IrDecl 'm) {
    let m: &IrTypedModule 'm = self.mod;
    let r1: Optional (IrDecl 'm) = find_decl_in_list (&(m.decls), id);
    if r1.has_value () {
      return r1;
    }
    let r2: Optional (IrDecl 'm) = find_decl_in_list (&(m.import_decls), id);
    if r2.has_value () {
      return r2;
    }
    find_decl_in_list (&(m.ffi_decls), id)
  }

  fn normalize_mu_refs(self: &Self, typ: &IrType 'm) -> IrType 'm {
    match typ.data {
      mu_t _ => {
        let h: stl::string = canonical_mu_hash (self.mod_reg, typ);
        let m: &IrTypedModule 'm = self.mod;
        let name: stl::string = find_mu_name_in_list (self.mod_reg, &(m.decls), &h);
        if name.empty () {
          name <- find_mu_name_in_list (self.mod_reg, &(m.import_decls), &h);
        }
        if name.empty () {
          name <- find_mu_name_in_list (self.mod_reg, &(m.ffi_decls), &h);
        }
        if !(name.empty ()) {
          return IrType::new_name name;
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
        let new_fields: stl::vector (NamedType 'm (IrType 'm)) = stl::vector::mk [NamedType 'm (IrType 'm)] ();
        let n: i64 = fields.size ();
        let i: i64 = 0;
        for i < n {
          let f: NamedType 'm (IrType 'm) = fields.get i;
          new_fields.push_back (struct {
            id = f.id,
            typ = self.mod_reg.alloc (CppPrinter::normalize_mu_refs (self, f.typ.as_raw ()))
          });
          i <- i + 1;
        }
        IrType::new_struct new_fields
      },
      tuple_t elems => {
        let new_elems: stl::vector (IrType 'm) = stl::vector::mk [IrType 'm] ();
        let n: i64 = elems.size ();
        let i: i64 = 0;
        for i < n {
          let e: IrType 'm = elems.get i;
          new_elems.push_back (CppPrinter::normalize_mu_refs (self, &e));
          i <- i + 1;
        }
        IrType::new_tuple new_elems
      },
      variant_t tags => {
        let new_tags: stl::vector (NamedType 'm (IrType 'm)) = stl::vector::mk [NamedType 'm (IrType 'm)] ();
        let n: i64 = tags.size ();
        let i: i64 = 0;
        for i < n {
          let tag: NamedType 'm (IrType 'm) = tags.get i;
          new_tags.push_back (struct {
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

  fn canonical_hash_type(self: &Self, typ: &IrType 'm) -> stl::string {
    match typ.data {
      mu_t _ => canonical_mu_hash (self.mod_reg, typ),
      _ => {
        let norm: IrType 'm = CppPrinter::normalize_mu_refs (self, typ);
        hash_type (&norm)
      }
    }
  }

  fn find_decl_for_hash_in_list(self: &Self, list: &stl::vector (IrDecl 'm), target_hash: &stl::string) -> Optional (IrDecl 'm) {
    let n: i64 = list.size ();
    let i: i64 = 0;
    for i < n {
      let d: &IrDecl 'm = list.get_ptr i;
      match d.data {
        alias_decl ad => {
          if CppPrinter::canonical_hash_type (self, &(ad.typ)) == *target_hash {
            return Optional::make_optional [IrDecl 'm] (*d);
          }
          ()
        },
        _ => ()
      }
      i <- i + 1;
    }
    Optional::none [IrDecl 'm] ()
  }

  fn find_decl_for_type(self: &Self, typ: &IrType 'm) -> Optional (IrDecl 'm) {
    let m: &IrTypedModule 'm = self.mod;
    let target_hash: stl::string = CppPrinter::canonical_hash_type (self, typ);
    let r1: Optional (IrDecl 'm) = CppPrinter::find_decl_for_hash_in_list (self, &(m.decls), &target_hash);
    if r1.has_value () { return r1; }
    let r2: Optional (IrDecl 'm) = CppPrinter::find_decl_for_hash_in_list (self, &(m.import_decls), &target_hash);
    if r2.has_value () { return r2; }
    let r3: Optional (IrDecl 'm) = CppPrinter::find_decl_for_hash_in_list (self, &(m.ffi_decls), &target_hash);
    if r3.has_value () { return r3; }

    match typ.data {
      mu_t tm => {
        let tbody: &IrType 'm = tm.body.as_raw ();
        let m1: Optional (IrDecl 'm) = match_mu_shape_in_list (&(m.decls), tbody);
        if m1.has_value () { return m1; }
        let m2: Optional (IrDecl 'm) = match_mu_shape_in_list (&(m.import_decls), tbody);
        if m2.has_value () { return m2; }
        match_mu_shape_in_list (&(m.ffi_decls), tbody)
      },
      _ => Optional::none [IrDecl 'm] ()
    }
  }

  fn find_trait_decl(self: &Self, id: &stl::string) -> Optional (IrDecl 'm) {
    let m: &IrTypedModule 'm = self.mod;
    let decls: stl::vector (IrDecl 'm) = m.decls;
    let r1: Optional (IrDecl 'm) = find_trait_decl_in_list (&decls, id);
    if r1.has_value () { return r1; }
    let import_decls: stl::vector (IrDecl 'm) = m.import_decls;
    let r2: Optional (IrDecl 'm) = find_trait_decl_in_list (&import_decls, id);
    if r2.has_value () { return r2; }
    let ffi_decls: stl::vector (IrDecl 'm) = m.ffi_decls;
    find_trait_decl_in_list (&ffi_decls, id)
  }

  fn has_function(self: &Self, id: &stl::string) -> bool {
    let m: &IrTypedModule 'm = self.mod;
    let fns: stl::vector (IrFunction 'm) = m.functions;
    let n: i64 = fns.size ();
    let i: i64 = 0;
    let found: bool = false;
    for i < n && !found {
      let f: IrFunction 'm = fns.get i;
      if f.id == *id {
        found <- true;
      }
      i <- i + 1;
    }
    found
  }

  fn to_id(self: &Self, id: &stl::string) -> stl::string {
    let sep: stl::string = stl::string::from_view "::";
    let last_pos: i64 = id.rfind (&sep);
    if last_pos >= 0 {
      let type_pfx: stl::string = id.substr (0, last_pos);
      let method_name: stl::string = id.substr (last_pos + 2, id.size () - (last_pos + 2));
      let opt_d: Optional (IrDecl 'm) = CppPrinter::find_decl (self, &type_pfx);
      if opt_d.has_value () {
        let d: IrDecl 'm = opt_d.get_value ();
        if is_type_decl (&d) {
          let res: stl::string = stl::string::from_view "::";
          let inh: stl::string = inherent_cpp_name (&type_pfx);
          res.append (inh.view ());
          res.append "::";
          res.append (method_name.view ());
          return res;
        }
      }
      let res: stl::string = stl::string::from_view "::";
      res.append (id.view ());
      return res;
    }
    *id
  }
}
