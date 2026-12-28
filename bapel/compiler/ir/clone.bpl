implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.region
}

scope ['a: Region, 'b: Region] {
  fn clone_pos(p: &Pos 'a, dst: RegionHandle 'b) -> Pos 'b {
    struct Pos {
      filename = p.filename.clone_into dst,
      begin_line = p.begin_line,
      end_line = p.end_line
    }
  }

  fn clone_symbol(s: &IrSymbol 'a, dst: RegionHandle 'b) -> IrSymbol 'b {
    struct IrSymbol {
      module_id = s.module_id.clone_into dst,
      name = s.name.clone_into dst,
      is_internal = s.is_internal
    }
  }

  pub fn clone_module_id(m: &ModuleID 'a, dst: RegionHandle 'b) -> ModuleID 'b {
    struct ModuleID {
      name = m.name.clone_into dst,
      pos = clone_pos (&m.pos, dst)
    }
  }

  fn clone_kind(k: &IrKind 'a, dst: RegionHandle 'b) -> IrKind 'b {
    match *k {
      type_kind _ => IrKind.new_type ['b] (),
      region_kind _ => IrKind.new_region ['b] (),
      arrow_kind ak => {
        let l = ak.left.get ();
        let r = ak.right.get ();
        IrKind.new_arrow (dst, clone_kind ['a, 'b] (&l, dst), clone_kind ['a, 'b] (&r, dst))
      }
    }
  }

  fn clone_type_param(tp: &TypeParam 'a (IrType 'a), dst: RegionHandle 'b) -> TypeParam 'b (IrType 'b) {
    let bounds = Vec.mk dst;
    for b in tp.bounds {
      bounds.push (clone_type ['a, 'b] (&b, dst));
    }
    struct TypeParam {
      var = tp.var.clone_into dst,
      kind = clone_kind (&tp.kind, dst),
      bounds = bounds
    }
  }

  fn clone_named_types(nts: &Vec 'a (NamedType 'a (IrType 'a)), dst: RegionHandle 'b) -> Vec 'b (NamedType 'b (IrType 'b)) {
    let out = Vec.mk dst;
    for nt in nts {
      let t = nt.typ.get ();
      let cloned = struct NamedType {
        id = nt.id.clone_into dst,
        typ = dst.alloc (clone_type ['a, 'b] (&t, dst))
      };
      out.push cloned;
    }
    out
  }

  fn clone_type(typ: &IrType 'a, dst: RegionHandle 'b) -> IrType 'b {
    let p = clone_pos (&typ.pos, dst);
    let data: IrTypeData 'b (IrType 'b) = match typ.data {
      app_t a => {
        let f = a.fun.get ();
        let arg = a.arg.get ();
        variant {
          (IrTypeData 'b (IrType 'b)) app_t = struct IrTypeData.app_t {
            fun = dst.alloc (clone_type ['a, 'b] (&f, dst)),
            arg = dst.alloc (clone_type ['a, 'b] (&arg, dst))
          }
        }
      },
      array_t a => {
        let e = a.elem.get ();
        variant {
          (IrTypeData 'b (IrType 'b)) array_t = struct IrTypeData.array_t {
            elem = dst.alloc (clone_type ['a, 'b] (&e, dst)),
            size = a.size
          }
        }
      },
      exist_var_t id => variant { (IrTypeData 'b (IrType 'b)) exist_var_t = id },
      forall_t f => {
        let body = f.body.get ();
        variant {
          (IrTypeData 'b (IrType 'b)) forall_t = struct IrTypeData.forall_t {
            param = clone_type_param (&f.param, dst),
            body = dst.alloc (clone_type ['a, 'b] (&body, dst))
          }
        }
      },
      fun_t f => {
        let arg = f.arg.get ();
        let ret = f.ret.get ();
        variant {
          (IrTypeData 'b (IrType 'b)) fun_t = struct IrTypeData.fun_t {
            arg = dst.alloc (clone_type ['a, 'b] (&arg, dst)),
            ret = dst.alloc (clone_type ['a, 'b] (&ret, dst))
          }
        }
      },
      lambda_t l => {
        let body = l.body.get ();
        variant {
          (IrTypeData 'b (IrType 'b)) lambda_t = struct IrTypeData.lambda_t {
            var = l.var.clone_into dst,
            kind = clone_kind (&l.kind, dst),
            body = dst.alloc (clone_type ['a, 'b] (&body, dst))
          }
        }
      },
      mu_t m => {
        let body = m.body.get ();
        variant {
          (IrTypeData 'b (IrType 'b)) mu_t = struct IrTypeData.mu_t {
            var = m.var.clone_into dst,
            kind = clone_kind (&m.kind, dst),
            body = dst.alloc (clone_type ['a, 'b] (&body, dst))
          }
        }
      },
      name_t sym => variant { (IrTypeData 'b (IrType 'b)) name_t = clone_symbol (&sym, dst) },
      struct_t fields => variant { (IrTypeData 'b (IrType 'b)) struct_t = clone_named_types (&fields, dst) },
      tuple_t elems => {
        let out = Vec.mk dst;
        for e in elems {
          out.push (clone_type ['a, 'b] (&e, dst));
        }
        variant { (IrTypeData 'b (IrType 'b)) tuple_t = out }
      },
      variant_t cases => variant { (IrTypeData 'b (IrType 'b)) variant_t = clone_named_types (&cases, dst) },
      var_t v => variant { (IrTypeData 'b (IrType 'b)) var_t = v.clone_into dst }
    };
    IrType.mk (data, p)
  }

  fn clone_type_params(tps: &Vec 'a (TypeParam 'a (IrType 'a)), dst: RegionHandle 'b) -> Vec 'b (TypeParam 'b (IrType 'b)) {
    let out = Vec.mk dst;
    for tp in tps {
      out.push (clone_type_param (&tp, dst));
    }
    out
  }

  fn clone_function_args(args: &Vec 'a (FunctionArg 'a), dst: RegionHandle 'b) -> Vec 'b (FunctionArg 'b) {
    let out = Vec.mk dst;
    for a in args {
      let ca = struct FunctionArg {
        id = a.id.clone_into dst,
        typ = clone_type ['a, 'b] (&a.typ, dst)
      };
      out.push ca;
    }
    out
  }

  fn clone_signatures(sigs: &Vec 'a (IrSignature 'a), dst: RegionHandle 'b) -> Vec 'b (IrSignature 'b) {
    let out = Vec.mk dst;
    for s in sigs {
      let cs = struct IrSignature {
        id = s.id.clone_into dst,
        type_params = clone_type_params (&s.type_params, dst),
        args = clone_function_args (&s.args, dst),
        ret_type = clone_type ['a, 'b] (&s.ret_type, dst)
      };
      out.push cs;
    }
    out
  }

  pub fn clone_decl(d: &IrDecl 'a, dst: RegionHandle 'b) -> IrDecl 'b {
    let data: IrDeclData 'b = match d.data {
      term_decl td => variant {
        (IrDeclData 'b) term_decl = struct IrDeclData.term_decl {
          id = td.id.clone_into dst,
          typ = clone_type ['a, 'b] (&td.typ, dst)
        }
      },
      alias_decl ad => variant {
        (IrDeclData 'b) alias_decl = struct IrDeclData.alias_decl {
          id = ad.id.clone_into dst,
          kind = clone_kind (&ad.kind, dst),
          typ = clone_type ['a, 'b] (&ad.typ, dst)
        }
      },
      name_decl nd => variant {
        (IrDeclData 'b) name_decl = struct IrDeclData.name_decl {
          id = nd.id.clone_into dst,
          kind = clone_kind (&nd.kind, dst)
        }
      },
      trait_decl tr => variant {
        (IrDeclData 'b) trait_decl = struct IrDeclData.trait_decl {
          id = tr.id.clone_into dst,
          type_params = clone_type_params (&tr.type_params, dst),
          methods = clone_signatures (&tr.methods, dst)
        }
      },
      impl_decl im => variant {
        (IrDeclData 'b) impl_decl = struct IrDeclData.impl_decl {
          case_val = im.case_val,
          type_params = clone_type_params (&im.type_params, dst),
          trait_type = clone_type ['a, 'b] (&im.trait_type, dst),
          type_name = clone_type ['a, 'b] (&im.type_name, dst),
          methods = clone_signatures (&im.methods, dst)
        }
      }
    };
    struct IrDecl {
      data = data,
      module_id = d.module_id.clone_into dst,
      export_flag = d.export_flag,
      is_extern = d.is_extern,
      pos = clone_pos (&d.pos, dst)
    }
  }
}
