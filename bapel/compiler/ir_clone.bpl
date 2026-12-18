implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.region
}

pub fn clone_pos ['a: Region, 'b: Region](p: &Pos 'a, dst: RegionHandle 'b) -> Pos 'b {
  struct {
    filename = String::from_view (dst, p.filename),
    begin_line = p.begin_line,
    end_line = p.end_line
  }
}

pub fn clone_symbol ['a: Region, 'b: Region](s: &IrSymbol 'a, dst: RegionHandle 'b) -> IrSymbol 'b {
  struct {
    module_id = String::from_view (dst, s.module_id),
    name = String::from_view (dst, s.name),
    is_internal = s.is_internal
  }
}

pub fn clone_module_id ['a: Region, 'b: Region](m: &ModuleID 'a, dst: RegionHandle 'b) -> ModuleID 'b {
  struct {
    name = String::from_view (dst, m.name),
    pos = clone_pos (&(m.pos), dst)
  }
}

pub fn clone_kind ['a: Region, 'b: Region](k: &IrKind 'a, dst: RegionHandle 'b) -> IrKind 'b {
  match *k {
    type_kind _ => IrKind::new_type ['b] (),
    region_kind _ => IrKind::new_region ['b] (),
    arrow_kind ak => {
      let l = ak.left.get ();
      let r = ak.right.get ();
      IrKind::new_arrow (dst, clone_kind ['a, 'b] (&l, dst), clone_kind ['a, 'b] (&r, dst))
    }
  }
}

fn clone_type_param ['a: Region, 'b: Region](tp: &TypeParam 'a (IrType 'a), dst: RegionHandle 'b) -> TypeParam 'b (IrType 'b) {
  let bounds = Vec::mk ['b, IrType 'b] dst;
  let n = tp.bounds.size ();
  let i = 0;
  for i < n {
    let b = tp.bounds.get i;
    bounds.push (clone_type ['a, 'b] (&b, dst));
    i <- i + 1;
  }
  struct {
    var = String::from_view (dst, tp.var),
    kind = clone_kind (&(tp.kind), dst),
    bounds = bounds
  }
}

fn clone_named_types ['a: Region, 'b: Region](nts: &Vec 'a (NamedType 'a (IrType 'a)), dst: RegionHandle 'b) -> Vec 'b (NamedType 'b (IrType 'b)) {
  let out = Vec::mk ['b, NamedType 'b (IrType 'b)] dst;
  let n = nts.size ();
  let i = 0;
  for i < n {
    let nt = nts.get i;
    let t = nt.typ.get ();
    let cloned: NamedType 'b (IrType 'b) = struct {
      id = String::from_view (dst, nt.id),
      typ = dst.alloc (clone_type ['a, 'b] (&t, dst))
    };
    out.push cloned;
    i <- i + 1;
  }
  out
}

pub fn clone_type ['a: Region, 'b: Region](typ: &IrType 'a, dst: RegionHandle 'b) -> IrType 'b {
  let p = clone_pos (&(typ.pos), dst);
  let data: IrTypeData 'b (IrType 'b) = match typ.data {
    app_t a => {
      let f = a.fun.get ();
      let arg = a.arg.get ();
      variant {
        (IrTypeData 'b (IrType 'b)) app_t = struct {
          fun = dst.alloc (clone_type ['a, 'b] (&f, dst)),
          arg = dst.alloc (clone_type ['a, 'b] (&arg, dst))
        }
      }
    },
    array_t a => {
      let e = a.elem.get ();
      variant {
        (IrTypeData 'b (IrType 'b)) array_t = struct {
          elem = dst.alloc (clone_type ['a, 'b] (&e, dst)),
          size = a.size
        }
      }
    },
    exist_var_t id => variant { (IrTypeData 'b (IrType 'b)) exist_var_t = id },
    forall_t f => {
      let body = f.body.get ();
      variant {
        (IrTypeData 'b (IrType 'b)) forall_t = struct {
          param = clone_type_param (&(f.param), dst),
          body = dst.alloc (clone_type ['a, 'b] (&body, dst))
        }
      }
    },
    fun_t f => {
      let arg = f.arg.get ();
      let ret = f.ret.get ();
      variant {
        (IrTypeData 'b (IrType 'b)) fun_t = struct {
          arg = dst.alloc (clone_type ['a, 'b] (&arg, dst)),
          ret = dst.alloc (clone_type ['a, 'b] (&ret, dst))
        }
      }
    },
    lambda_t l => {
      let body = l.body.get ();
      variant {
        (IrTypeData 'b (IrType 'b)) lambda_t = struct {
          var = String::from_view (dst, l.var),
          kind = clone_kind (&(l.kind), dst),
          body = dst.alloc (clone_type ['a, 'b] (&body, dst))
        }
      }
    },
    mu_t m => {
      let body = m.body.get ();
      variant {
        (IrTypeData 'b (IrType 'b)) mu_t = struct {
          var = String::from_view (dst, m.var),
          kind = clone_kind (&(m.kind), dst),
          body = dst.alloc (clone_type ['a, 'b] (&body, dst))
        }
      }
    },
    name_t sym => variant { (IrTypeData 'b (IrType 'b)) name_t = clone_symbol (&sym, dst) },
    struct_t fields => variant { (IrTypeData 'b (IrType 'b)) struct_t = clone_named_types (&fields, dst) },
    tuple_t elems => {
      let out = Vec::mk ['b, IrType 'b] dst;
      let n = elems.size ();
      let i = 0;
      for i < n {
        let e = elems.get i;
        out.push (clone_type ['a, 'b] (&e, dst));
        i <- i + 1;
      }
      variant { (IrTypeData 'b (IrType 'b)) tuple_t = out }
    },
    variant_t cases => variant { (IrTypeData 'b (IrType 'b)) variant_t = clone_named_types (&cases, dst) },
    var_t v => variant { (IrTypeData 'b (IrType 'b)) var_t = String::from_view (dst, v) }
  };
  IrType::mk (data, p)
}

fn clone_type_params ['a: Region, 'b: Region](tps: &Vec 'a (TypeParam 'a (IrType 'a)), dst: RegionHandle 'b) -> Vec 'b (TypeParam 'b (IrType 'b)) {
  let out = Vec::mk ['b, TypeParam 'b (IrType 'b)] dst;
  let n = tps.size ();
  let i = 0;
  for i < n {
    let tp = tps.get i;
    out.push (clone_type_param (&tp, dst));
    i <- i + 1;
  }
  out
}

fn clone_function_args ['a: Region, 'b: Region](args: &Vec 'a (FunctionArg 'a), dst: RegionHandle 'b) -> Vec 'b (FunctionArg 'b) {
  let out = Vec::mk ['b, FunctionArg 'b] dst;
  let n = args.size ();
  let i = 0;
  for i < n {
    let a = args.get i;
    let ca: FunctionArg 'b = struct {
      id = String::from_view (dst, a.id),
      typ = clone_type ['a, 'b] (&(a.typ), dst)
    };
    out.push ca;
    i <- i + 1;
  }
  out
}

fn clone_signatures ['a: Region, 'b: Region](sigs: &Vec 'a (IrSignature 'a), dst: RegionHandle 'b) -> Vec 'b (IrSignature 'b) {
  let out = Vec::mk ['b, IrSignature 'b] dst;
  let n = sigs.size ();
  let i = 0;
  for i < n {
    let s = sigs.get i;
    let cs: IrSignature 'b = struct {
      id = String::from_view (dst, s.id),
      type_params = clone_type_params (&(s.type_params), dst),
      args = clone_function_args (&(s.args), dst),
      ret_type = clone_type ['a, 'b] (&(s.ret_type), dst)
    };
    out.push cs;
    i <- i + 1;
  }
  out
}

pub fn clone_decl ['a: Region, 'b: Region](d: &IrDecl 'a, dst: RegionHandle 'b) -> IrDecl 'b {
  let data: IrDeclData 'b = match d.data {
    term_decl td => variant {
      (IrDeclData 'b) term_decl = struct {
        id = String::from_view (dst, td.id),
        typ = clone_type ['a, 'b] (&(td.typ), dst)
      }
    },
    alias_decl ad => variant {
      (IrDeclData 'b) alias_decl = struct {
        id = String::from_view (dst, ad.id),
        kind = clone_kind (&(ad.kind), dst),
        typ = clone_type ['a, 'b] (&(ad.typ), dst)
      }
    },
    name_decl nd => variant {
      (IrDeclData 'b) name_decl = struct {
        id = String::from_view (dst, nd.id),
        kind = clone_kind (&(nd.kind), dst)
      }
    },
    trait_decl tr => variant {
      (IrDeclData 'b) trait_decl = struct {
        id = String::from_view (dst, tr.id),
        type_params = clone_type_params (&(tr.type_params), dst),
        methods = clone_signatures (&(tr.methods), dst)
      }
    },
    impl_decl im => variant {
      (IrDeclData 'b) impl_decl = struct {
        case_val = im.case_val,
        type_params = clone_type_params (&(im.type_params), dst),
        trait_type = clone_type ['a, 'b] (&(im.trait_type), dst),
        type_name = clone_type ['a, 'b] (&(im.type_name), dst),
        methods = clone_signatures (&(im.methods), dst)
      }
    }
  };
  struct {
    data = data,
    module_id = String::from_view (dst, d.module_id),
    export_flag = d.export_flag,
    is_extern = d.is_extern,
    pos = clone_pos (&(d.pos), dst)
  }
}
