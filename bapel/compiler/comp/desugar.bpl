implements bapel.compiler.comp

imports {
  bapel.core
  bapel.stl
  bapel.compiler.ir
}

fn sub_type_params(
  params: &Vector (TypeParam IrType),
  source: &IrType,
  target: &IrType
) -> Vector (TypeParam IrType) {
  let out: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
  let n: i64 = params.size ();
  let i: i64 = 0;
  for i < n {
    let tp: TypeParam IrType = params.get i;
    let new_bounds: Vector IrType = Vector::mk [IrType] ();
    let bn: i64 = tp.bounds.size ();
    let bi: i64 = 0;
    for bi < bn {
      let b: IrType = tp.bounds.get bi;
      new_bounds.push_back (ir_substitute_type (&b, source, target));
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

fn sub_args(
  args: &Vector FunctionArg,
  source: &IrType,
  target: &IrType
) -> Vector FunctionArg {
  let out: Vector FunctionArg = Vector::mk [FunctionArg] ();
  let n: i64 = args.size ();
  let i: i64 = 0;
  for i < n {
    let a: FunctionArg = args.get i;
    out.push_back (struct {
      id = a.id,
      typ = ir_substitute_type (&a.typ, source, target)
    });
    i <- i + 1;
  }
  out
}

pub fn comp_substitute_self_in_function(fn_: &IrFunction, self_type: &IrType) -> IrFunction {
  let self_name: IrType = IrType::new_name (String::from_view "Self");
  let new_tps: Vector (TypeParam IrType) = sub_type_params (&(*fn_).type_params, &self_name, self_type);
  let new_args: Vector FunctionArg = sub_args (&(*fn_).args, &self_name, self_type);
  let new_ret: IrType = ir_substitute_type (&(*fn_).ret_type, &self_name, self_type);
  let new_body: IrTerm = ir_substitute_type_in_term (&(*fn_).body, &self_name, self_type);
  struct {
    id = (*fn_).id,
    type_params = new_tps,
    args = new_args,
    ret_type = new_ret,
    body = new_body,
    export_flag = (*fn_).export_flag,
    pos = (*fn_).pos
  }
}

pub fn comp_desugar_trait_decl(d: &IrDecl) -> IrDecl {
  match (*d).data {
    trait_decl td => {
      let self_name: IrType = IrType::new_name (String::from_view "Self");
      let self_var: IrType = IrType::new_var (String::from_view "Self");
      let new_tps: Vector (TypeParam IrType) = sub_type_params (&td.type_params, &self_name, &self_var);
      let new_methods: Vector IrSignature = Vector::mk [IrSignature] ();
      let nm: i64 = td.methods.size ();
      let i: i64 = 0;
      for i < nm {
        let m: IrSignature = td.methods.get i;
        new_methods.push_back (struct {
          id = m.id,
          type_params = sub_type_params (&m.type_params, &self_name, &self_var),
          args = sub_args (&m.args, &self_name, &self_var),
          ret_type = ir_substitute_type (&m.ret_type, &self_name, &self_var)
        });
        i <- i + 1;
      }
      IrDecl::new_trait (td.id, new_tps, new_methods, (*d).export_flag, (*d).pos)
    },
    _ => *d
  }
}

fn is_anon_struct_type(t: &IrType) -> bool {
  match (*t).data {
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

fn has_method_name(methods: &Vector IrFunction, name: &String) -> bool {
  let n: i64 = methods.size ();
  let i: i64 = 0;
  for i < n {
    let m: IrFunction = methods.get i;
    if m.id == *name { return true; }
    i <- i + 1;
  }
  false
}

fn has_sig_name(methods: &Vector IrSignature, name: &String) -> bool {
  let n: i64 = methods.size ();
  let i: i64 = 0;
  for i < n {
    let m: IrSignature = methods.get i;
    if m.id == *name { return true; }
    i <- i + 1;
  }
  false
}

pub fn comp_synthesize_variant_constructors(
  decls: &Vector IrDecl,
  trait_impls: &Vector IrTraitImpl
) -> Vector IrTraitImpl {
  let out_tis: Vector IrTraitImpl = *trait_impls;
  let dn: i64 = decls.size ();
  let di: i64 = 0;
  for di < dn {
    let d: IrDecl = decls.get di;
    match d.data {
      alias_decl ad => {
        let tps: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
        let curr: IrType = ad.typ;
        let peeling: bool = true;
        for peeling {
          match curr.data {
            lambda_t lt => {
              tps.push_back (struct { var = lt.var, kind = lt.kind, bounds = Vector::mk [IrType] () });
              curr <- *(lt.body.get ());
              ()
            },
            _ => {
              peeling <- false;
              ()
            }
          }
        }
        match curr.data {
          variant_t tags => {
            let self_type: IrType = IrType::new_name ad.id;
            let tpn: i64 = tps.size ();
            let tpi: i64 = 0;
            for tpi < tpn {
              let tp: TypeParam IrType = tps.get tpi;
              self_type <- IrType::new_app (self_type, IrType::new_var tp.var);
              tpi <- tpi + 1;
            }

            let existing_idx: i64 = 0 - 1;
            let tin: i64 = out_tis.size ();
            let tii: i64 = 0;
            for tii < tin && existing_idx < 0 {
              let ti: IrTraitImpl = out_tis.get tii;
              if is_inherent_case (&ti.case_val) && ti.type_name.base_name () == ad.id {
                existing_idx <- tii;
              }
              tii <- tii + 1;
            }

            let new_methods: Vector IrFunction = if existing_idx >= 0 {
              let ti: IrTraitImpl = out_tis.get existing_idx;
              ti.methods
            } else {
              Vector::mk [IrFunction] ()
            };

            let added_any: bool = false;
            let tag_n: i64 = tags.size ();
            let tag_i: i64 = 0;
            for tag_i < tag_n {
              let tag: NamedType IrType = tags.get tag_i;
              let tag_typ: IrType = *(tag.typ.get ());
              if !is_anon_struct_type (&tag_typ) && !has_method_name (&new_methods, &tag.id) {
                let args: Vector FunctionArg = Vector::mk [FunctionArg] ();
                let val_term: IrTerm = match tag_typ.data {
                  tuple_t elems => {
                    let tuple_vars: Vector IrTerm = Vector::mk [IrTerm] ();
                    let en: i64 = elems.size ();
                    let ei: i64 = 0;
                    for ei < en {
                      let vname: String = String::from_view "v";
                      let idx_s: String = i64_to_string ei;
                      vname.append (idx_s.view ());
                      args.push_back (struct { id = vname, typ = elems.get ei });
                      tuple_vars.push_back (IrTerm::new_var vname);
                      ei <- ei + 1;
                    }
                    IrTerm::new_tuple tuple_vars
                  },
                  _ => {
                    let val_name: String = String::from_view "val";
                    args.push_back (struct { id = val_name, typ = tag_typ });
                    IrTerm::new_var val_name
                  }
                };
                let inj: IrTerm = IrTerm::new_injection (
                  self_type,
                  tag.id,
                  val_term,
                  Optional::none [i64] (),
                  Optional::none [IrType] (),
                  d.pos
                );
                let body_terms: Vector IrTerm = Vector::mk [IrTerm] ();
                body_terms.push_back inj;
                let body: IrTerm = IrTerm::new_block (body_terms, Optional::none [IrType] (), d.pos);
                let ctor: IrFunction = struct {
                  id = tag.id,
                  type_params = Vector::mk [TypeParam IrType] (),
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
                let old_ti: IrTraitImpl = out_tis.get existing_idx;
                out_tis.set_at (existing_idx, set old_ti { methods = new_methods });
              } else {
                let new_ti: IrTraitImpl = struct {
                  case_val = variant { ImplCase inherent_impl = () },
                  type_params = tps,
                  trait_type = IrType::new_tuple (Vector::mk [IrType] ()),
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

pub fn comp_synthesize_query_variant_constructors(decls: &Vector IrDecl) -> Vector IrDecl {
  let out_decls: Vector IrDecl = *decls;
  let dn: i64 = decls.size ();
  let di: i64 = 0;
  for di < dn {
    let d: IrDecl = decls.get di;
    if d.export_flag {
      match d.data {
        alias_decl ad => {
          let tps: Vector (TypeParam IrType) = Vector::mk [TypeParam IrType] ();
          let curr: IrType = ad.typ;
          let peeling: bool = true;
          for peeling {
            match curr.data {
              lambda_t lt => {
                tps.push_back (struct { var = lt.var, kind = lt.kind, bounds = Vector::mk [IrType] () });
                curr <- *(lt.body.get ());
                ()
              },
              _ => {
                peeling <- false;
                ()
              }
            }
          }
          match curr.data {
            variant_t tags => {
              let self_type: IrType = IrType::new_name ad.id;
              let tpn: i64 = tps.size ();
              let tpi: i64 = 0;
              for tpi < tpn {
                let tp: TypeParam IrType = tps.get tpi;
                self_type <- IrType::new_app (self_type, IrType::new_var tp.var);
                tpi <- tpi + 1;
              }

              let existing_idx: i64 = 0 - 1;
              let on: i64 = out_decls.size ();
              let oi: i64 = 0;
              for oi < on && existing_idx < 0 {
                let od: IrDecl = out_decls.get oi;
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

              let new_sigs: Vector IrSignature = Vector::mk [IrSignature] ();
              if existing_idx >= 0 {
                let od: IrDecl = out_decls.get existing_idx;
                match od.data {
                  impl_decl id => { new_sigs <- id.methods; () },
                  _ => ()
                }
              }

              let added_any: bool = false;
              let tag_n: i64 = tags.size ();
              let tag_i: i64 = 0;
              for tag_i < tag_n {
                let tag: NamedType IrType = tags.get tag_i;
                let tag_typ: IrType = *(tag.typ.get ());
                if !is_anon_struct_type (&tag_typ) && !has_sig_name (&new_sigs, &tag.id) {
                  let args: Vector FunctionArg = Vector::mk [FunctionArg] ();
                  match tag_typ.data {
                    tuple_t elems => {
                      let en: i64 = elems.size ();
                      let ei: i64 = 0;
                      for ei < en {
                        let vname: String = String::from_view "v";
                        let idx_s: String = i64_to_string ei;
                        vname.append (idx_s.view ());
                        args.push_back (struct { id = vname, typ = elems.get ei });
                        ei <- ei + 1;
                      }
                    },
                    _ => {
                      args.push_back (struct { id = String::from_view "val", typ = tag_typ });
                    }
                  }
                  let sig: IrSignature = struct {
                    id = tag.id,
                    type_params = Vector::mk [TypeParam IrType] (),
                    args = args,
                    ret_type = self_type
                  };
                  new_sigs.push_back sig;
                  added_any <- true;
                }
                tag_i <- tag_i + 1;
              }

              if added_any {
                let new_decl: IrDecl = set (IrDecl::new_impl (
                  variant { ImplCase inherent_impl = () },
                  tps,
                  IrType::new_tuple (Vector::mk [IrType] ()),
                  self_type,
                  new_sigs,
                  d.pos
                )) { export_flag = true };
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
