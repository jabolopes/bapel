implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

fn sub_type_params ['m: Region](mod_reg: RegionHandle 'm, 
  params: &stl::vector (TypeParam 'm (IrType 'm)),
  source: &IrType 'm,
  target: &IrType 'm
) -> stl::vector (TypeParam 'm (IrType 'm)) {
  let out: stl::vector (TypeParam 'm (IrType 'm)) = stl::vector::mk [TypeParam 'm (IrType 'm)] ();
  let n: i64 = params.size ();
  let i: i64 = 0;
  for i < n {
    let tp: TypeParam 'm (IrType 'm) = params.get i;
    let new_bounds: stl::vector (IrType 'm) = stl::vector::mk [IrType 'm] ();
    let bn: i64 = tp.bounds.size ();
    let bi: i64 = 0;
    for bi < bn {
      let b: IrType 'm = tp.bounds.get bi;
      new_bounds.push_back (ir_substitute_type (mod_reg, &b, source, target));
      bi <- bi + 1;
    }
    out.push_back (struct {
      var = tp.var,
      kind = tp.kind,
      bounds = new_bounds
    });
    i <- i + 1;
  }
  out
}

fn sub_args ['m: Region](mod_reg: RegionHandle 'm, 
  args: &stl::vector (FunctionArg 'm),
  source: &IrType 'm,
  target: &IrType 'm
) -> stl::vector (FunctionArg 'm) {
  let out: stl::vector (FunctionArg 'm) = stl::vector::mk [FunctionArg 'm] ();
  let n: i64 = args.size ();
  let i: i64 = 0;
  for i < n {
    let a: FunctionArg 'm = args.get i;
    out.push_back (struct {
      id = a.id,
      typ = ir_substitute_type (mod_reg, &a.typ, source, target)
    });
    i <- i + 1;
  }
  out
}

pub fn comp_substitute_self_in_function ['m: Region](mod_reg: RegionHandle 'm, fn_: &IrFunction 'm, self_type: &IrType 'm) -> IrFunction 'm {
  let self_name: IrType 'm = IrType::new_name (stl::string::from_view "Self");
  let new_tps: stl::vector (TypeParam 'm (IrType 'm)) = sub_type_params (mod_reg, &fn_.type_params, &self_name, self_type);
  let new_args: stl::vector (FunctionArg 'm) = sub_args (mod_reg, &fn_.args, &self_name, self_type);
  let new_ret: IrType 'm = ir_substitute_type (mod_reg, &fn_.ret_type, &self_name, self_type);
  let new_body: IrTerm 'm = ir_substitute_type_in_term (mod_reg, &fn_.body, &self_name, self_type);
  struct {
    id = fn_.id,
    type_params = new_tps,
    args = new_args,
    ret_type = new_ret,
    body = new_body,
    export_flag = fn_.export_flag,
    pos = fn_.pos
  }
}

pub fn comp_desugar_trait_decl ['m: Region](mod_reg: RegionHandle 'm, d: &IrDecl 'm) -> IrDecl 'm {
  match d.data {
    trait_decl td => {
      let self_name: IrType 'm = IrType::new_name (stl::string::from_view "Self");
      let self_var: IrType 'm = IrType::new_var (stl::string::from_view "Self");
      let new_tps: stl::vector (TypeParam 'm (IrType 'm)) = sub_type_params (mod_reg, &td.type_params, &self_name, &self_var);
      let new_methods: stl::vector (IrSignature 'm) = stl::vector::mk [IrSignature 'm] ();
      let nm: i64 = td.methods.size ();
      let i: i64 = 0;
      for i < nm {
        let m: IrSignature 'm = td.methods.get i;
        new_methods.push_back (struct {
          id = m.id,
          type_params = sub_type_params (mod_reg, &m.type_params, &self_name, &self_var),
          args = sub_args (mod_reg, &m.args, &self_name, &self_var),
          ret_type = ir_substitute_type (mod_reg, &m.ret_type, &self_name, &self_var)
        });
        i <- i + 1;
      }
      IrDecl::new_trait (td.id, new_tps, new_methods, d.export_flag, d.pos)
    },
    _ => *d
  }
}

fn is_anon_struct_type ['m: Region](t: &IrType 'm) -> bool {
  match t.data {
    struct_t _ => true,
    _ => false
  }
}

fn is_inherent_case(c: &ImplCase) -> bool {
  match *c {
    inherent_impl _ => true,
    _ => false
  }
}

fn has_method_name ['m: Region](methods: &stl::vector (IrFunction 'm), name: &stl::string) -> bool {
  let n: i64 = methods.size ();
  let i: i64 = 0;
  for i < n {
    let m: IrFunction 'm = methods.get i;
    if m.id == *name { return true; }
    i <- i + 1;
  }
  false
}

fn has_sig_name ['m: Region](methods: &stl::vector (IrSignature 'm), name: &stl::string) -> bool {
  let n: i64 = methods.size ();
  let i: i64 = 0;
  for i < n {
    let m: IrSignature 'm = methods.get i;
    if m.id == *name { return true; }
    i <- i + 1;
  }
  false
}

pub fn comp_synthesize_variant_constructors ['m: Region](mod_reg: RegionHandle 'm, 
  decls: &stl::vector (IrDecl 'm),
  trait_impls: &stl::vector (IrTraitImpl 'm)
) -> stl::vector (IrTraitImpl 'm) {
  let out_tis: stl::vector (IrTraitImpl 'm) = *trait_impls;
  let dn: i64 = decls.size ();
  let di: i64 = 0;
  for di < dn {
    let d: IrDecl 'm = decls.get di;
    match d.data {
      alias_decl ad => {
        let tps: stl::vector (TypeParam 'm (IrType 'm)) = stl::vector::mk [TypeParam 'm (IrType 'm)] ();
        let curr: IrType 'm = ad.typ;
        let peeling: bool = true;
        for peeling {
          match curr.data {
            lambda_t lt => {
              tps.push_back (struct { var = lt.var, kind = lt.kind, bounds = stl::vector::mk [IrType 'm] () });
              curr <- *(lt.body.as_raw ());
            },
            _ => {
              peeling <- false;
            }
          }
        }
        match curr.data {
          variant_t tags => {
            let self_type: IrType 'm = IrType::new_name ad.id;
            let tpn: i64 = tps.size ();
            let tpi: i64 = 0;
            for tpi < tpn {
              let tp: TypeParam 'm (IrType 'm) = tps.get tpi;
              self_type <- IrType::new_app (mod_reg, self_type, IrType::new_var tp.var);
              tpi <- tpi + 1;
            }

            let existing_idx: i64 = 0 - 1;
            let tin: i64 = out_tis.size ();
            let tii: i64 = 0;
            for tii < tin && existing_idx < 0 {
              let ti: IrTraitImpl 'm = out_tis.get tii;
              if is_inherent_case (&ti.case_val) && ti.type_name.base_name () == ad.id {
                existing_idx <- tii;
              }
              tii <- tii + 1;
            }

            let new_methods: stl::vector (IrFunction 'm) = if existing_idx >= 0 {
              let ti: IrTraitImpl 'm = out_tis.get existing_idx;
              ti.methods
            } else {
              stl::vector::mk [IrFunction 'm] ()
            };

            let added_any: bool = false;
            let tag_n: i64 = tags.size ();
            let tag_i: i64 = 0;
            for tag_i < tag_n {
              let tag: NamedType 'm (IrType 'm) = tags.get tag_i;
              let tag_typ: IrType 'm = *(tag.typ.as_raw ());
              if !is_anon_struct_type (&tag_typ) && !has_method_name (&new_methods, &tag.id) {
                let args: stl::vector (FunctionArg 'm) = stl::vector::mk [FunctionArg 'm] ();
                let val_term: IrTerm 'm = match tag_typ.data {
                  tuple_t elems => {
                    let tuple_vars: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
                    let en: i64 = elems.size ();
                    let ei: i64 = 0;
                    for ei < en {
                      let vname: stl::string = stl::string::from_view "v";
                      let idx_s: stl::string = i64_to_string ei;
                      vname.append (idx_s.view ());
                      args.push_back (struct { id = vname, typ = elems.get ei });
                      tuple_vars.push_back (IrTerm::new_var vname);
                      ei <- ei + 1;
                    }
                    IrTerm::new_tuple tuple_vars
                  },
                  _ => {
                    let val_name: stl::string = stl::string::from_view "val";
                    args.push_back (struct { id = val_name, typ = tag_typ });
                    IrTerm::new_var val_name
                  }
                };
                let inj: IrTerm 'm = IrTerm::new_injection (mod_reg, 
                  self_type,
                  tag.id,
                  val_term,
                  Optional::none [i64] (),
                  Optional::none [IrType 'm] (),
                  d.pos
                );
                let body_terms: stl::vector (IrTerm 'm) = stl::vector::mk [IrTerm 'm] ();
                body_terms.push_back inj;
                let body: IrTerm 'm = IrTerm::new_block (body_terms, Optional::none [IrType 'm] (), d.pos);
                let ctor: IrFunction 'm = struct {
                  id = tag.id,
                  type_params = stl::vector::mk [TypeParam 'm (IrType 'm)] (),
                  args = args,
                  ret_type = self_type,
                  body = body,
                  export_flag = d.export_flag,
                  pos = d.pos
                };
                new_methods.push_back ctor;
                added_any <- true;
              }
              tag_i <- tag_i + 1;
            }

            if added_any {
              if existing_idx >= 0 {
                let old_ti: IrTraitImpl 'm = out_tis.get existing_idx;
                old_ti.methods <- new_methods;
                out_tis.set_at (existing_idx, old_ti);
              } else {
                let new_ti: IrTraitImpl 'm = struct {
                  case_val = variant { ImplCase inherent_impl = () },
                  type_params = tps,
                  trait_type = IrType::new_unit (),
                  type_name = self_type,
                  methods = new_methods,
                  pos = d.pos
                };
                out_tis.push_back new_ti;
              }
            }
          },
          _ => ()
        }
      },
      _ => ()
    }
    di <- di + 1;
  }
  out_tis
}

pub fn comp_synthesize_query_variant_constructors ['m: Region](mod_reg: RegionHandle 'm, decls: &stl::vector (IrDecl 'm)) -> stl::vector (IrDecl 'm) {
  let out_decls: stl::vector (IrDecl 'm) = *decls;
  let dn: i64 = decls.size ();
  let di: i64 = 0;
  for di < dn {
    let d: IrDecl 'm = decls.get di;
    if d.export_flag {
      match d.data {
        alias_decl ad => {
          let tps: stl::vector (TypeParam 'm (IrType 'm)) = stl::vector::mk [TypeParam 'm (IrType 'm)] ();
          let curr: IrType 'm = ad.typ;
          let peeling: bool = true;
          for peeling {
            match curr.data {
              lambda_t lt => {
                tps.push_back (struct { var = lt.var, kind = lt.kind, bounds = stl::vector::mk [IrType 'm] () });
                curr <- *(lt.body.as_raw ());
              },
              _ => {
                peeling <- false;
              }
            }
          }
          match curr.data {
            variant_t tags => {
              let self_type: IrType 'm = IrType::new_name ad.id;
              let tpn: i64 = tps.size ();
              let tpi: i64 = 0;
              for tpi < tpn {
                let tp: TypeParam 'm (IrType 'm) = tps.get tpi;
                self_type <- IrType::new_app (mod_reg, self_type, IrType::new_var tp.var);
                tpi <- tpi + 1;
              }

              let existing_idx: i64 = 0 - 1;
              let on: i64 = out_decls.size ();
              let oi: i64 = 0;
              for oi < on && existing_idx < 0 {
                let od: IrDecl 'm = out_decls.get oi;
                match od.data {
                  impl_decl id => {
                    if is_inherent_case (&id.case_val) && id.type_name.base_name () == ad.id {
                      existing_idx <- oi;
                    }
                  },
                  _ => ()
                }
                oi <- oi + 1;
              }

              let new_sigs: stl::vector (IrSignature 'm) = stl::vector::mk [IrSignature 'm] ();
              if existing_idx >= 0 {
                let od: IrDecl 'm = out_decls.get existing_idx;
                match od.data {
                  impl_decl id => { new_sigs <- id.methods; () },
                  _ => ()
                }
              }

              let added_any: bool = false;
              let tag_n: i64 = tags.size ();
              let tag_i: i64 = 0;
              for tag_i < tag_n {
                let tag: NamedType 'm (IrType 'm) = tags.get tag_i;
                let tag_typ: IrType 'm = *(tag.typ.as_raw ());
                if !is_anon_struct_type (&tag_typ) && !has_sig_name (&new_sigs, &tag.id) {
                  let args: stl::vector (FunctionArg 'm) = stl::vector::mk [FunctionArg 'm] ();
                  match tag_typ.data {
                    tuple_t elems => {
                      let en: i64 = elems.size ();
                      let ei: i64 = 0;
                      for ei < en {
                        let vname: stl::string = stl::string::from_view "v";
                        let idx_s: stl::string = i64_to_string ei;
                        vname.append (idx_s.view ());
                        args.push_back (struct { id = vname, typ = elems.get ei });
                        ei <- ei + 1;
                      }
                    },
                    _ => {
                      args.push_back (struct { id = stl::string::from_view "val", typ = tag_typ });
                    }
                  }
                  let sig: IrSignature 'm = struct {
                    id = tag.id,
                    type_params = stl::vector::mk [TypeParam 'm (IrType 'm)] (),
                    args = args,
                    ret_type = self_type
                  };
                  new_sigs.push_back sig;
                  added_any <- true;
                }
                tag_i <- tag_i + 1;
              }

              if added_any {
                let new_decl: IrDecl 'm = IrDecl::new_impl (
                  variant { ImplCase inherent_impl = () },
                  tps,
                  IrType::new_unit (),
                  self_type,
                  new_sigs,
                  d.pos
                );
                new_decl.export_flag <- true;
                if existing_idx >= 0 {
                  out_decls.set_at (existing_idx, new_decl);
                } else {
                  out_decls.push_back new_decl;
                }
              }
            },
            _ => ()
          }
        },
        _ => ()
      }
    }
    di <- di + 1;
  }
  out_decls
}
