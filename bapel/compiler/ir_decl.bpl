implements bapel.compiler.ir

imports {
  bapel.core
  bapel.stl
}

pub type IrFunction = struct {
  id: String,
  type_params: Vector (TypeParam IrType),
  args: Vector FunctionArg,
  ret_type: IrType,
  body: IrTerm,
  export_flag: bool,
  pos: Pos
}

pub type IrSignature = struct {
  id: String,
  type_params: Vector (TypeParam IrType),
  args: Vector FunctionArg,
  ret_type: IrType
}

pub type ImplCase = variant {
  trait_impl (),
  inherent_impl ()
}

pub type IrDeclData = variant {
  term_decl struct {
    id: String,
    typ: IrType
  },
  alias_decl struct {
    id: String,
    kind: IrKind,
    typ: IrType
  },
  name_decl struct {
    id: String,
    kind: IrKind
  },
  trait_decl struct {
    id: String,
    type_params: Vector (TypeParam IrType),
    methods: Vector IrSignature
  },
  impl_decl struct {
    case_val: ImplCase,
    type_params: Vector (TypeParam IrType),
    trait_type: IrType,
    type_name: IrType,
    methods: Vector IrSignature
  }
}

pub type IrDecl = struct {
  data: IrDeclData,
  export_flag: bool,
  pos: Pos
}

pub type IrTraitImpl = struct {
  case_val: ImplCase,
  type_params: Vector (TypeParam IrType),
  trait_type: IrType,
  type_name: IrType,
  methods: Vector IrFunction,
  pos: Pos
}

pub type IrFileCase = variant {
  file_base (),
  file_impl (),
  file_ffi ()
}

pub type IrResolvedImport = struct {
  module_id: ModuleID,
  resolved_filename: Filename,
  deps: Vector ModuleID
}

pub type IrFile = struct {
  case_val: IrFileCase,
  filename: Filename,
  file_imports: Vector IrImport,
  decls: Vector IrDecl,
  trait_impls: Vector IrTraitImpl,
  functions: Vector IrFunction
}

pub type IrModule = struct {
  module_id: ModuleID,
  mod_imports: Vector IrResolvedImport,
  mod_impls: Vector IrImpl,
  mod_flags: Vector String,
  import_decls: Vector IrDecl,
  files: Vector IrFile
}

pub type IrTypedModule = struct {
  module_id: ModuleID,
  mod_imports: Vector IrResolvedImport,
  mod_impls: Vector IrImpl,
  mod_flags: Vector String,
  import_decls: Vector IrDecl,
  ffi_decls: Vector IrDecl,
  decls: Vector IrDecl,
  trait_impls: Vector IrTraitImpl,
  functions: Vector IrFunction
}

impl IrDecl {
  fn new_term(id: String, typ: IrType, export_flag: bool, pos: Pos) -> IrDecl {
    struct {
      data = variant {
        IrDeclData term_decl = struct {
          id = id,
          typ = typ
        }
      },
      export_flag = export_flag,
      pos = pos
    }
  }

  fn new_alias(id: String, kind: IrKind, typ: IrType, export_flag: bool) -> IrDecl {
    struct {
      data = variant {
        IrDeclData alias_decl = struct {
          id = id,
          kind = kind,
          typ = typ
        }
      },
      export_flag = export_flag,
      pos = Pos::empty ()
    }
  }

  fn new_trait(id: String, type_params: Vector (TypeParam IrType), methods: Vector IrSignature, export_flag: bool, pos: Pos) -> IrDecl {
    struct {
      data = variant {
        IrDeclData trait_decl = struct {
          id = id,
          type_params = type_params,
          methods = methods
        }
      },
      export_flag = export_flag,
      pos = pos
    }
  }

  fn new_impl(case_val: ImplCase, type_params: Vector (TypeParam IrType), trait_type: IrType, type_name: IrType, methods: Vector IrSignature, pos: Pos) -> IrDecl {
    struct {
      data = variant {
        IrDeclData impl_decl = struct {
          case_val = case_val,
          type_params = type_params,
          trait_type = trait_type,
          type_name = type_name,
          methods = methods
        }
      },
      export_flag = false,
      pos = pos
    }
  }

  fn id(d: &Self) -> String {
    match (*d).data {
      term_decl t => t.id,
      alias_decl a => a.id,
      name_decl n => n.id,
      trait_decl tr => tr.id,
      impl_decl im => {
        let s: String = String::from_view "impl:";
        match im.case_val {
          inherent_impl _ => {
            let tn: String = im.type_name.to_string ();
            s.append (tn.view ());
          },
          trait_impl _ => {
            let tt: String = im.trait_type.to_string ();
            let tn: String = im.type_name.to_string ();
            s.append (tt.view ());
            s.append ":";
            s.append (tn.view ());
          }
        }
        s
      }
    }
  }
}

impl IrFunction {
  fn to_decl(f: &Self) -> IrDecl {
    let n_args: i64 = (*f).args.size ();
    let arg_type: IrType = if n_args == 0 {
      IrType::new_tuple (Vector::mk [IrType] ())
    } else if n_args == 1 {
      let a0: FunctionArg = (*f).args.get 0;
      a0.typ
    } else {
      let elems: Vector IrType = Vector::mk [IrType] ();
      let i: i64 = 0;
      for i < n_args {
        let ai: FunctionArg = (*f).args.get i;
        elems.push_back ai.typ;
        i <- i + 1;
      }
      IrType::new_tuple elems
    };
    let ft: IrType = IrType::new_fun (arg_type, (*f).ret_type);
    let nt: i64 = (*f).type_params.size ();
    let ti: i64 = nt - 1;
    for ti >= 0 {
      ft <- IrType::new_forall ((*f).type_params.get ti, ft);
      ti <- ti - 1;
    }
    IrDecl::new_term ((*f).id, ft, (*f).export_flag, (*f).pos)
  }

  fn to_bpl_string(f: &Self, with_pos: bool) -> String {
    let s: String = String::from_view "";
    if with_pos && !((*f).pos.filename.empty ()) {
      let ps: String = (*f).pos.to_comment_string true;
      s.append (ps.view ());
    }
    if (*f).export_flag {
      s.append "pub ";
    }
    s.append "fn ";
    s.append ((*f).id.view ());
    let nt: i64 = (*f).type_params.size ();
    if nt > 0 {
      s.append "[";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { s.append ", "; }
        let tp: TypeParam IrType = (*f).type_params.get i;
        s.append "'";
        s.append (tp.var.view ());
        s.append " ";
        let ks: String = tp.kind.to_bpl_string ();
        s.append (ks.view ());
        i <- i + 1;
      }
      s.append "]";
    }
    s.append "(";
    let na: i64 = (*f).args.size ();
    let j: i64 = 0;
    for j < na {
      if j > 0 { s.append ", "; }
      let a: FunctionArg = (*f).args.get j;
      let as_: String = ir_function_arg_to_string (&a);
      s.append (as_.view ());
      j <- j + 1;
    }
    s.append ") -> ";
    let rs: String = ir_type_to_string (&(*f).ret_type);
    s.append (rs.view ());
    s.append " ";
    let bs: String = (*f).body.to_bpl_string ();
    s.append (bs.view ());
    s
  }

  fn new_fn(
    export_flag: bool,
    id: String,
    type_params: Vector (TypeParam IrType),
    args: Vector FunctionArg,
    ret_type: IrType,
    body: IrTerm
  ) -> IrFunction {
    struct {
      id = id,
      type_params = type_params,
      args = args,
      ret_type = ret_type,
      body = body,
      export_flag = export_flag,
      pos = Pos::empty ()
    }
  }
}

impl IrTraitImpl {
  fn to_decl(ti: &Self) -> IrDecl {
    let sigs: Vector IrSignature = Vector::mk [IrSignature] ();
    let n: i64 = (*ti).methods.size ();
    let i: i64 = 0;
    for i < n {
      let m: IrFunction = (*ti).methods.get i;
      let sig: IrSignature = struct {
        id = m.id,
        type_params = m.type_params,
        args = m.args,
        ret_type = m.ret_type
      };
      sigs.push_back sig;
      i <- i + 1;
    }
    IrDecl::new_impl ((*ti).case_val, (*ti).type_params, (*ti).trait_type, (*ti).type_name, sigs, (*ti).pos)
  }
}
