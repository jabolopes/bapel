implements bapel.compiler.comp

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

fn sub_type_params ['m: Region](mod_reg: RegionHandle 'm, 
  params: &Vec 'm (TypeParam 'm (IrType 'm)),
  source: &IrType 'm,
  target: &IrType 'm
) -> Vec 'm (TypeParam 'm (IrType 'm)) {
  let out: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] mod_reg;
  let n: i64 = params.size ();
  let i: i64 = 0;
  for i < n {
    let tp: TypeParam 'm (IrType 'm) = params.get i;
    let new_bounds: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] mod_reg;
    let bn: i64 = tp.bounds.size ();
    let bi: i64 = 0;
    for bi < bn {
      let b: IrType 'm = tp.bounds.get bi;
      new_bounds.push (ir_substitute_type (mod_reg, &b, source, target));
      bi <- bi + 1;
    }
    out.push (struct {
      var = tp.var,
      kind = tp.kind,
      bounds = new_bounds
    });
    i <- i + 1;
  }
  out
}

fn sub_args ['m: Region](mod_reg: RegionHandle 'm, 
  args: &Vec 'm (FunctionArg 'm),
  source: &IrType 'm,
  target: &IrType 'm
) -> Vec 'm (FunctionArg 'm) {
  let out: Vec 'm (FunctionArg 'm) = Vec::mk ['m, FunctionArg 'm] mod_reg;
  let n: i64 = args.size ();
  let i: i64 = 0;
  for i < n {
    let a: FunctionArg 'm = args.get i;
    out.push (struct {
      id = a.id,
      typ = ir_substitute_type (mod_reg, &a.typ, source, target)
    });
    i <- i + 1;
  }
  out
}

pub fn comp_substitute_self_in_function ['m: Region](mod_reg: RegionHandle 'm, fn_: &IrFunction 'm, self_type: &IrType 'm) -> IrFunction 'm {
  let self_name: IrType 'm = IrType::new_name (stl::string::from_view "Self");
  let new_tps: Vec 'm (TypeParam 'm (IrType 'm)) = sub_type_params (mod_reg, &fn_.type_params, &self_name, self_type);
  let new_args: Vec 'm (FunctionArg 'm) = sub_args (mod_reg, &fn_.args, &self_name, self_type);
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
      let new_tps: Vec 'm (TypeParam 'm (IrType 'm)) = sub_type_params (mod_reg, &td.type_params, &self_name, &self_var);
      let new_methods: Vec 'm (IrSignature 'm) = Vec::mk ['m, IrSignature 'm] mod_reg;
      let nm: i64 = td.methods.size ();
      let i: i64 = 0;
      for i < nm {
        let m: IrSignature 'm = td.methods.get i;
        new_methods.push (struct {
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

fn has_method_name ['m: Region](methods: &Vec 'm (IrFunction 'm), name: &stl::string) -> bool {
  let n: i64 = methods.size ();
  let i: i64 = 0;
  for i < n {
    let m: IrFunction 'm = methods.get i;
    if m.id == *name { return true; }
    i <- i + 1;
  }
  false
}

fn has_sig_name ['m: Region](methods: &Vec 'm (IrSignature 'm), name: &stl::string) -> bool {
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
  decls: &Vec 'm (IrDecl 'm),
  trait_impls: &Vec 'm (IrTraitImpl 'm)
) -> Vec 'm (IrTraitImpl 'm) {
  let out_tis: Vec 'm (IrTraitImpl 'm) = Vec::mk ['m, IrTraitImpl 'm] mod_reg;
  let init_n: i64 = trait_impls.size ();
  let init_i: i64 = 0;
  for init_i < init_n {
    out_tis.push (trait_impls.get init_i);
    init_i <- init_i + 1;
  }
  let dn: i64 = decls.size ();
  let di: i64 = 0;
  for di < dn {
    let d: IrDecl 'm = decls.get di;
    match d.data {
      alias_decl ad => {
        let tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] mod_reg;
        let curr: IrType 'm = ad.typ;
        let peeling: bool = true;
        for peeling {
          match curr.data {
            lambda_t lt => {
              tps.push (struct { var = String::from_view (mod_reg, lt.var.view ()), kind = lt.kind, bounds = Vec::mk ['m, IrType 'm] mod_reg });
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
              self_type <- IrType::new_app (mod_reg, self_type, IrType::new_var (stl::string::from_view (tp.var.view ())));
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

            let new_methods: Vec 'm (IrFunction 'm) = if existing_idx >= 0 {
              let ti: IrTraitImpl 'm = out_tis.get existing_idx;
              ti.methods
            } else {
              Vec::mk ['m, IrFunction 'm] mod_reg
            };

            let added_any: bool = false;
            let tag_n: i64 = tags.size ();
            let tag_i: i64 = 0;
            for tag_i < tag_n {
              let tag: NamedType 'm (IrType 'm) = tags.get tag_i;
              let tag_typ: IrType 'm = *(tag.typ.as_raw ());
              let tag_id_s: stl::string = stl::string::from_view (tag.id.view ());
              if !is_anon_struct_type (&tag_typ) && !has_method_name (&new_methods, &tag_id_s) {
                let args: Vec 'm (FunctionArg 'm) = Vec::mk ['m, FunctionArg 'm] mod_reg;
                let val_term: IrTerm 'm = match tag_typ.data {
                  tuple_t elems => {
                    let tuple_vars: Vec 'm (IrTerm 'm) = Vec::mk ['m, IrTerm 'm] mod_reg;
                    let en: i64 = elems.size ();
                    let ei: i64 = 0;
                    for ei < en {
                      let vname: stl::string = stl::string::from_view "v";
                      let idx_s: stl::string = i64_to_string ei;
                      vname.append (idx_s.view ());
                      args.push (struct { id = String::from_view (mod_reg, vname.view ()), typ = elems.get ei });
                      tuple_vars.push (IrTerm::new_var vname);
                      ei <- ei + 1;
                    }
                    IrTerm::new_tuple tuple_vars
                  },
                  _ => {
                    let val_name: stl::string = stl::string::from_view "val";
                    args.push (struct { id = String::from_view (mod_reg, "val"), typ = tag_typ });
                    IrTerm::new_var val_name
                  }
                };
                let inj: IrTerm 'm = IrTerm::new_injection (mod_reg, 
                  self_type,
                  tag_id_s,
                  val_term,
                  Optional::none [i64] (),
                  Optional::none [IrType 'm] (),
                  d.pos
                );
                let body_terms: Vec 'm (IrTerm 'm) = Vec::mk ['m, IrTerm 'm] mod_reg;
                body_terms.push inj;
                let body: IrTerm 'm = IrTerm::new_block (body_terms, Optional::none [IrType 'm] (), d.pos);
                let ctor: IrFunction 'm = struct {
                  id = tag_id_s,
                  type_params = Vec::empty ['m, TypeParam 'm (IrType 'm)] (),
                  args = args,
                  ret_type = self_type,
                  body = body,
                  export_flag = d.export_flag,
                  pos = d.pos
                };
                new_methods.push ctor;
                added_any <- true;
              }
              tag_i <- tag_i + 1;
            }

            if added_any {
              if existing_idx >= 0 {
                let old_ti: IrTraitImpl 'm = out_tis.get existing_idx;
                old_ti.methods <- new_methods;
                out_tis.set (existing_idx, old_ti);
              } else {
                let new_ti: IrTraitImpl 'm = struct {
                  case_val = variant { ImplCase inherent_impl = () },
                  type_params = tps,
                  trait_type = IrType::new_unit (),
                  type_name = self_type,
                  methods = new_methods,
                  pos = d.pos
                };
                out_tis.push new_ti;
                ()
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

pub fn comp_synthesize_query_variant_constructors ['m: Region](mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out_decls: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] mod_reg;
  let init_n: i64 = decls.size ();
  let init_i: i64 = 0;
  for init_i < init_n {
    out_decls.push (decls.get init_i);
    init_i <- init_i + 1;
  }
  let dn: i64 = decls.size ();
  let di: i64 = 0;
  for di < dn {
    let d: IrDecl 'm = decls.get di;
    if d.export_flag {
      match d.data {
        alias_decl ad => {
          let tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec::mk ['m, TypeParam 'm (IrType 'm)] mod_reg;
          let curr: IrType 'm = ad.typ;
          let peeling: bool = true;
          for peeling {
            match curr.data {
              lambda_t lt => {
                tps.push (struct { var = String::from_view (mod_reg, lt.var.view ()), kind = lt.kind, bounds = Vec::mk ['m, IrType 'm] mod_reg });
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
                self_type <- IrType::new_app (mod_reg, self_type, IrType::new_var (stl::string::from_view (tp.var.view ())));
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

              let new_sigs: Vec 'm (IrSignature 'm) = Vec::mk ['m, IrSignature 'm] mod_reg;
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
                let tag_id_s: stl::string = stl::string::from_view (tag.id.view ());
                if !is_anon_struct_type (&tag_typ) && !has_sig_name (&new_sigs, &tag_id_s) {
                  let args: Vec 'm (FunctionArg 'm) = Vec::mk ['m, FunctionArg 'm] mod_reg;
                  match tag_typ.data {
                    tuple_t elems => {
                      let en: i64 = elems.size ();
                      let ei: i64 = 0;
                      for ei < en {
                        let vname: stl::string = stl::string::from_view "v";
                        let idx_s: stl::string = i64_to_string ei;
                        vname.append (idx_s.view ());
                        args.push (struct { id = String::from_view (mod_reg, vname.view ()), typ = elems.get ei });
                        ei <- ei + 1;
                      }
                    },
                    _ => {
                      args.push (struct { id = String::from_view (mod_reg, "val"), typ = tag_typ });
                      ()
                    }
                  }
                  let sig: IrSignature 'm = struct {
                    id = tag_id_s,
                    type_params = Vec::empty ['m, TypeParam 'm (IrType 'm)] (),
                    args = args,
                    ret_type = self_type
                  };
                  new_sigs.push sig;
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
                  out_decls.set (existing_idx, new_decl);
                } else {
                  out_decls.push new_decl;
                  ()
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
