implements bapel.compiler.normalize

imports {
  bapel.collections
  bapel.compiler.ast
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}

fn is_inherent_case(c: &ImplCase) -> bool {
  *c is inherent_impl
}

fn is_anon_struct_type(t: &IrType) -> bool {
  t.data is struct_t
}

fn has_method_name(methods: &Vec IrFunction, name: &String) -> bool {
  for m in methods {
    if String.eq (m.id, *name) { return true; }
  }
  false
}

fn has_sig_name(methods: &Vec IrSignature, name: &String) -> bool {
  for m in methods {
    if String.eq (m.id, *name) { return true; }
  }
  false
}

fn is_pure_lvalue_ir(t: &IrTerm) -> bool {
  match t.data {
    var_t _ => true,
    projection p => p.term.is_set () && is_pure_lvalue_ir (p.term.as_raw ()),
    app_term a => {
      if a.fun.is_set () && a.arg.is_set () {
        let is_deref = match (a.fun.as_raw ()).data {
          var_t v => v.name == "Ptr::get" || v.name == "RegionPtr::get" || v.name == "RegionMutPtr::get",
          _ => false
        };
        is_deref && is_pure_lvalue_ir (a.arg.as_raw ())
      } else {
        false
      }
    },
    _ => false
  }
}

scope ['m: Region] {
  fn kind_for_type_params(mod_reg: RegionHandle 'm, tps: &Vec 'm (TypeParam 'm (IrType 'm))) -> IrKind 'm {
    let res = IrKind.new_type ();
    let i = tps.size () - 1;
    for i >= 0 {
      let tp = tps.get i;
      res <- IrKind.new_arrow (mod_reg, tp.kind, res);
      i <- i - 1;
    }
    res
  }

  fn replace_self_app(mod_reg: RegionHandle 'm, t: &IrType 'm, target: &IrType 'm, repl: &IrType 'm) -> IrType 'm {
    if ir_type_equals (t, target) {
      return *repl;
    }
    match t.data {
      app_t a => IrType.new_app (
        mod_reg,
        replace_self_app (mod_reg, a.fun.as_raw (), target, repl),
        replace_self_app (mod_reg, a.arg.as_raw (), target, repl)
      ),
      fun_t f => IrType.new_fun (
        mod_reg,
        replace_self_app (mod_reg, f.arg.as_raw (), target, repl),
        replace_self_app (mod_reg, f.ret.as_raw (), target, repl)
      ),
      struct_t fields => {
        let nf = Vec.mk mod_reg;
        for f in fields {
          let nt = struct NamedType {
            id = f.id,
            typ = mod_reg.alloc (replace_self_app (mod_reg, f.typ.as_raw (), target, repl))
          };
          nf.push nt;
        }
        IrType.new_struct nf
      },
      tuple_t elems => {
        let ne = Vec.mk mod_reg;
        for e in elems {
          ne.push (replace_self_app (mod_reg, &e, target, repl));
        }
        IrType.new_tuple ne
      },
      variant_t tags => {
        let nt = Vec.mk mod_reg;
        for tag in tags {
          let x = struct NamedType {
            id = tag.id,
            typ = mod_reg.alloc (replace_self_app (mod_reg, tag.typ.as_raw (), target, repl))
          };
          nt.push x;
        }
        IrType.new_variant nt
      },
      _ => *t
    }
  }

  pub fn comp_desugar_variant_structs(
    mod_reg: RegionHandle 'm,
    d: &IrDecl 'm,
    out_decls: &Vec 'm (IrDecl 'm)
  ) -> () {
    if d.data is alias_decl ad {
      let tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec.mk mod_reg;
      let curr = ad.typ;
      for curr.data is lambda_t lt {
        tps.push (struct TypeParam { var = lt.var, kind = lt.kind, bounds = Vec.mk mod_reg });
        curr <- lt.body.get ();
      }
      if curr.data is variant_t tags {
        let has_inline_struct = false;
        for tag in tags {
          let tt = tag.typ.get ();
          if tt.data is struct_t {
            has_inline_struct <- true;
            break;
          }
        }
        if has_inline_struct {
          let self_app = IrType.new_name ad.id;
          for tp in tps {
            self_app <- IrType.new_app (mod_reg, self_app, IrType.new_var tp.var);
          }
          let self_var: IrType 'm = IrType.new_var "$self";
          let new_tags = Vec.mk mod_reg;
          for tag in tags {
            let tt = tag.typ.get ();
            if tt.data is struct_t {
              let tag_is_rec = false;
              region tmp : Global {
                let fnames = Set.mk tmp;
                tt.get_free_names &fnames;
                if fnames.contains &ad.id {
                  tag_is_rec <- true;
                }
              };
              let sb = StringBuilder.mk mod_reg;
              format (&sb, "{ad.id}.{tag.id}");
              let struct_name = sb.freeze ();

              let struct_tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec.mk mod_reg;
              for tp in tps {
                struct_tps.push tp;
              }
              let struct_body = if tag_is_rec {
                struct_tps.push (struct (TypeParam 'm (IrType 'm)) { var = "$self", kind = IrKind.new_type (), bounds = Vec.mk mod_reg });
                replace_self_app (mod_reg, &tt, &self_app, &self_var)
              } else {
                tt
              };
              let struct_kind = kind_for_type_params (mod_reg, &struct_tps);
              let wrapped = IrType.mk_lambda_vars (mod_reg, &struct_tps, struct_body);
              let sd = IrDecl.new_alias (struct_name, struct_kind, wrapped, d.export_flag);
              sd.is_extern <- d.is_extern;
              sd.module_id <- d.module_id;
              sd.pos <- d.pos;
              out_decls.push sd;

              let payload_ref = IrType.new_name struct_name;
              for tp in tps {
                payload_ref <- IrType.new_app (mod_reg, payload_ref, IrType.new_var tp.var);
              }
              if tag_is_rec {
                payload_ref <- IrType.new_app (mod_reg, payload_ref, self_app);
              }
              let nt = struct NamedType { id = tag.id, typ = mod_reg.alloc payload_ref };
              new_tags.push nt;
            } else {
              new_tags.push tag;
            }
          }
          let new_var = IrType.new_variant new_tags;
          let new_typ = IrType.mk_lambda_vars (mod_reg, &tps, new_var);
          let nd = IrDecl.new_alias (ad.id, ad.kind, new_typ, d.export_flag);
          nd.is_extern <- d.is_extern;
          nd.module_id <- d.module_id;
          nd.pos <- d.pos;
          out_decls.push nd;
          return ();
        }
      }
    }
    out_decls.push (*d);
  }

  fn sub_type_params(mod_reg: RegionHandle 'm, 
    params: &Vec 'm (TypeParam 'm (IrType 'm)),
    source: &IrType 'm,
    target: &IrType 'm
  ) -> Vec 'm (TypeParam 'm (IrType 'm)) {
    let out = Vec.mk mod_reg;
    for tp in params {
      let new_bounds = Vec.mk mod_reg;
      for b in tp.bounds {
        new_bounds.push (ir_substitute_type (mod_reg, &b, source, target));
      }
      out.push (struct TypeParam {
        var = tp.var,
        kind = tp.kind,
        bounds = new_bounds
      });
    }
    out
  }

  fn sub_args(mod_reg: RegionHandle 'm, 
    args: &Vec 'm (FunctionArg 'm),
    source: &IrType 'm,
    target: &IrType 'm
  ) -> Vec 'm (FunctionArg 'm) {
    let out = Vec.mk mod_reg;
    for a in args {
      out.push (struct FunctionArg {
        id = a.id,
        typ = ir_substitute_type (mod_reg, &a.typ, source, target)
      });
    }
    out
  }

  pub fn comp_substitute_self_in_signature(mod_reg: RegionHandle 'm, sig: &IrSignature 'm, self_type: &IrType 'm) -> IrSignature 'm {
    let self_name: IrType 'm = IrType.new_name "Self";
    struct IrSignature {
      id = sig.id,
      type_params = sub_type_params (mod_reg, &sig.type_params, &self_name, self_type),
      args = sub_args (mod_reg, &sig.args, &self_name, self_type),
      ret_type = ir_substitute_type (mod_reg, &sig.ret_type, &self_name, self_type)
    }
  }

  pub fn comp_substitute_self_in_function(mod_reg: RegionHandle 'm, fn_: &IrFunction 'm, self_type: &IrType 'm) -> IrFunction 'm {
    let self_name: IrType 'm = IrType.new_name "Self";
    let new_tps = sub_type_params (mod_reg, &fn_.type_params, &self_name, self_type);
    let new_args = sub_args (mod_reg, &fn_.args, &self_name, self_type);
    let new_ret = ir_substitute_type (mod_reg, &fn_.ret_type, &self_name, self_type);
    let new_body = fn_.body.substitute_type (mod_reg, &self_name, self_type);
    struct IrFunction {
      id = fn_.id,
      type_params = new_tps,
      args = new_args,
      ret_type = new_ret,
      body = new_body,
      export_flag = fn_.export_flag,
      pos = fn_.pos
    }
  }

  pub fn comp_desugar_trait_decl(mod_reg: RegionHandle 'm, d: &IrDecl 'm) -> IrDecl 'm {
    match d.data {
      trait_decl td => {
        let self_name: IrType 'm = IrType.new_name "Self";
        let self_var: IrType 'm = IrType.new_var "Self";
        let new_tps = sub_type_params (mod_reg, &td.type_params, &self_name, &self_var);
        let new_methods = Vec.mk mod_reg;
        for m in td.methods {
          new_methods.push (struct IrSignature {
            id = m.id,
            type_params = sub_type_params (mod_reg, &m.type_params, &self_name, &self_var),
            args = sub_args (mod_reg, &m.args, &self_name, &self_var),
            ret_type = ir_substitute_type (mod_reg, &m.ret_type, &self_name, &self_var)
          });
        }
        IrDecl.new_trait (td.id, new_tps, new_methods, d.export_flag, d.pos)
      },
      _ => *d
    }
  }

  fn comp_synthesize_variant_constructors(mod_reg: RegionHandle 'm, 
    decls: &Vec 'm (IrDecl 'm),
    trait_impls: &Vec 'm (IrTraitImpl 'm)
  ) -> Vec 'm (IrTraitImpl 'm) {
    let out_tis = Vec.mk mod_reg;
    for ti in trait_impls {
      out_tis.push ti;
    }
    for d in decls {
      if d.data is alias_decl ad {
        let tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec.mk mod_reg;
        let curr = ad.typ;
        for curr.data is lambda_t lt {
          tps.push (struct TypeParam { var = lt.var, kind = lt.kind, bounds = Vec.mk mod_reg });
          curr <- lt.body.get ();
        }
        if curr.data is variant_t tags {
          let self_type = IrType.new_name ad.id;
          for tp in tps {
            self_type <- IrType.new_app (mod_reg, self_type, IrType.new_var tp.var);
          }

          let existing_idx = 0 - 1;
          let tin = out_tis.size ();
          for tii in Range.mk (0, tin) {
            let ti = out_tis.get tii;
            if is_inherent_case &ti.case_val && ti.type_name.base_name () == ad.id {
              existing_idx <- tii;
              break;
            }
          }

          let new_methods = if existing_idx >= 0 {
            let ti = out_tis.get existing_idx;
            ti.methods
          } else {
            Vec.mk mod_reg
          };

          let added_any = false;
          for tag in tags {
            let tag_typ: IrType 'm = tag.typ.get ();
            if !is_anon_struct_type &tag_typ && !has_method_name (&new_methods, &tag.id) {
              let args = Vec.mk mod_reg;
              let val_term = match tag_typ.data {
                tuple_t elems => {
                  let tuple_vars = Vec.mk mod_reg;
                  let en = elems.size ();
                  for ei in Range.mk (0, en) {
                    let sb = StringBuilder.mk mod_reg;
                    sb.append "v";
                    sb.append_i64 ei;
                    let vname_r = sb.freeze ();
                    args.push (struct FunctionArg { id = vname_r, typ = elems.get ei });
                    tuple_vars.push (IrTerm.new_var vname_r);
                  }
                  IrTerm.new_tuple tuple_vars
                },
                _ => {
                  let val_name = "val";
                  args.push (struct (FunctionArg 'm) { id = val_name, typ = tag_typ });
                  IrTerm.new_var val_name
                }
              };
              let inj = IrTerm.new_injection (mod_reg, 
                self_type,
                tag.id,
                val_term,
                Optional.none (),
                Optional.none (),
                d.pos
              );
              let body_terms = Vec.mk mod_reg;
              body_terms.push inj;
              let body = IrTerm.new_block (body_terms, Optional.none (), d.pos);
              let ctor = struct IrFunction {
                id = tag.id,
                type_params = Vec.empty ['m, TypeParam 'm (IrType 'm)] (),
                args = args,
                ret_type = self_type,
                body = body,
                export_flag = d.export_flag,
                pos = d.pos
              };
              new_methods.push ctor;
              added_any <- true;
            }
          }

          if added_any {
            if existing_idx >= 0 {
              let old_ti = out_tis.get existing_idx;
              old_ti.methods <- new_methods;
              out_tis.set (existing_idx, old_ti);
            } else {
              let new_ti = struct IrTraitImpl {
                case_val = variant { ImplCase inherent_impl = () },
                type_params = tps,
                trait_type = IrType.new_unit ['m] (),
                type_name = self_type,
                methods = new_methods,
                is_extern = d.is_extern,
                pos = d.pos
              };
              out_tis.push new_ti;
            }
          }
        }
      }
    }
    out_tis
  }

  pub fn comp_synthesize_query_variant_constructors(mod_reg: RegionHandle 'm, decls: &Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
    let out_decls = Vec.mk mod_reg;
    for d in decls {
      out_decls.push d;
    }
    for d in decls {
      if !d.export_flag { continue; }
      if d.data is alias_decl ad {
        let tps: Vec 'm (TypeParam 'm (IrType 'm)) = Vec.mk mod_reg;
        let curr = ad.typ;
        for curr.data is lambda_t lt {
          tps.push (struct TypeParam { var = lt.var, kind = lt.kind, bounds = Vec.mk mod_reg });
          curr <- lt.body.get ();
        }
        if curr.data is variant_t tags {
          let self_type = IrType.new_name ad.id;
          for tp in tps {
            self_type <- IrType.new_app (mod_reg, self_type, IrType.new_var tp.var);
          }

          let existing_idx = 0 - 1;
          let on = out_decls.size ();
          for oi in Range.mk (0, on) {
            let od = out_decls.get oi;
            if od.data is impl_decl id && is_inherent_case &id.case_val && id.type_name.base_name () == ad.id {
              existing_idx <- oi;
              break;
            }
          }

          let new_sigs = Vec.mk mod_reg;
          if existing_idx >= 0 {
            let od = out_decls.get existing_idx;
            if od.data is impl_decl id {
              new_sigs <- id.methods;
            }
          }

          let added_any = false;
          for tag in tags {
            let tag_typ: IrType 'm = tag.typ.get ();
            if !is_anon_struct_type &tag_typ && !has_sig_name (&new_sigs, &tag.id) {
              let args = Vec.mk mod_reg;
              match tag_typ.data {
                tuple_t elems => {
                  let en = elems.size ();
                  for ei in Range.mk (0, en) {
                    let sb = StringBuilder.mk mod_reg;
                    sb.append "v";
                    sb.append_i64 ei;
                    args.push (struct FunctionArg { id = sb.freeze (), typ = elems.get ei });
                  }
                },
                _ => {
                  args.push (struct (FunctionArg 'm) { id = "val", typ = tag_typ });
                }
              }
              let sig = struct IrSignature {
                id = tag.id,
                type_params = Vec.empty ['m, TypeParam 'm (IrType 'm)] (),
                args = args,
                ret_type = self_type
              };
              new_sigs.push sig;
              added_any <- true;
            }
          }

          if added_any {
            let new_decl = IrDecl.new_impl (
              variant { ImplCase inherent_impl = () },
              tps,
              IrType.new_unit (),
              self_type,
              new_sigs,
              d.pos
            );
            new_decl.export_flag <- true;
            if existing_idx >= 0 {
              out_decls.set (existing_idx, new_decl);
            } else {
              out_decls.push new_decl;
            }
          }
        }
      }
    }
    out_decls
  }
}

scope ['m: Region, 'r: Region] {
  fn next_pat_tmp(env: &ResolveEnv 'm 'r) -> String 'm {
    env.gen_id "pat"
  }

  fn push_pattern_vscope(env: &ResolveEnv 'm 'r, pat: &AstPattern 'm) -> () {
    match *pat {
      pat_var v => {
        if v.name != "_" { env.vscope.push v.name; }
      },
      pat_tuple elems => {
        for p in elems { push_pattern_vscope (env, &p); }
      },
      pat_struct fields => {
        for f in fields { push_pattern_vscope (env, &f.pat); }
      }
    }
  }

  fn emit_tuple_elems(
    env: &ResolveEnv 'm 'r,
    elems: &Vec 'm (AstPattern 'm),
    base_term: &IrTerm 'm,
    pos: Pos 'm,
    out: &Vec 'm (IrTerm 'm)
  ) -> () {
    let reg = env.mod_reg;
    let none_t = Optional.none ();
    let n = elems.size ();
    for i in Range.mk (0, n) {
      let sub = elems.get i;
      let is_wild = match sub { pat_var sv => sv.name == "_", _ => false };
      if !is_wild {
        let lbl_sb = StringBuilder.mk reg;
        format (&lbl_sb, "{i}");
        let proj = IrTerm.new_projection (reg, *base_term, lbl_sb.freeze (), none_t, none_t, pos);
        emit_ir_pattern_bindings (env, &sub, none_t, proj, pos, out);
      }
    }
  }

  fn emit_struct_fields(
    env: &ResolveEnv 'm 'r,
    fields: &Vec 'm (AstStructPatField 'm (AstPattern 'm)),
    base_term: &IrTerm 'm,
    pos: Pos 'm,
    out: &Vec 'm (IrTerm 'm)
  ) -> () {
    let reg = env.mod_reg;
    let none_t = Optional.none ();
    for f in *fields {
      let is_wild = match f.pat { pat_var sv => sv.name == "_", _ => false };
      if !is_wild {
        let proj = IrTerm.new_projection (reg, *base_term, f.field, none_t, none_t, pos);
        emit_ir_pattern_bindings (env, &f.pat, none_t, proj, pos, out);
      }
    }
  }

  fn emit_ir_pattern_bindings(
    env: &ResolveEnv 'm 'r,
    pat: &AstPattern 'm,
    var_type: Optional (IrType 'm),
    base_term: IrTerm 'm,
    pos: Pos 'm,
    out: &Vec 'm (IrTerm 'm)
  ) -> () {
    let reg = env.mod_reg;
    let none_t = Optional.none ();
    let has_type = var_type is some;
    match *pat {
      pat_var v => {
        if v.by_ref {
          let target = if is_pure_lvalue_ir &base_term {
            base_term
          } else {
            let tmp_name = next_pat_tmp env;
            out.push (IrTerm.new_let (reg, tmp_name, none_t, base_term, none_t, pos));
            let tv = IrTerm.new_var tmp_name;
            tv.pos <- pos;
            tv
          };
          let ptr_mk_name: String 'm = "Ptr::mk";
          let ptr_mk = IrTerm.new_var ptr_mk_name;
          ptr_mk.pos <- pos;
          let val = IrTerm.new_app_term (reg, ptr_mk, target, none_t, pos);
          out.push (IrTerm.new_let (reg, v.name, var_type, val, none_t, pos));
        } else {
          out.push (IrTerm.new_let (reg, v.name, var_type, base_term, none_t, pos));
        }
      },
      pat_tuple elems => {
        if !has_type && is_pure_lvalue_ir &base_term {
          emit_tuple_elems (env, &elems, &base_term, pos, out);
        } else {
          let tmp_name = next_pat_tmp env;
          out.push (IrTerm.new_let (reg, tmp_name, var_type, base_term, none_t, pos));
          let tv = IrTerm.new_var tmp_name;
          tv.pos <- pos;
          emit_tuple_elems (env, &elems, &tv, pos, out);
        }
      },
      pat_struct fields => {
        if !has_type && is_pure_lvalue_ir &base_term {
          emit_struct_fields (env, &fields, &base_term, pos, out);
        } else {
          let tmp_name = next_pat_tmp env;
          out.push (IrTerm.new_let (reg, tmp_name, var_type, base_term, none_t, pos));
          let tv = IrTerm.new_var tmp_name;
          tv.pos <- pos;
          emit_struct_fields (env, &fields, &tv, pos, out);
        }
      }
    }
  }

  fn prepend_ir_pattern_bindings(
    env: &ResolveEnv 'm 'r,
    pat: &AstPattern 'm,
    tmp_name: String 'm,
    body: IrTerm 'm,
    pos: Pos 'm
  ) -> IrTerm 'm {
    let reg = env.mod_reg;
    let none_t = Optional.none ();
    let stmts = Vec.mk reg;
    let tv = IrTerm.new_var tmp_name;
    tv.pos <- pos;
    match *pat {
      pat_tuple elems => emit_tuple_elems (env, &elems, &tv, pos, &stmts),
      pat_struct fields => emit_struct_fields (env, &fields, &tv, pos, &stmts),
      _ => ()
    }
    stmts.push body;
    IrTerm.new_block (stmts, none_t, pos)
  }
}
