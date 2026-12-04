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

  fn new_name(id: String, kind: IrKind, export_flag: bool) -> IrDecl {
    struct {
      data = variant {
        IrDeclData name_decl = struct {
          id = id,
          kind = kind
        }
      },
      export_flag = export_flag,
      pos = Pos::empty ()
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

  fn new_trait_impl(
    type_params: Vector (TypeParam IrType),
    trait_type: IrType,
    type_name: IrType,
    methods: Vector IrFunction,
    pos: Pos
  ) -> IrTraitImpl {
    struct {
      case_val = variant { ImplCase trait_impl = () },
      type_params = type_params,
      trait_type = trait_type,
      type_name = type_name,
      methods = methods,
      pos = pos
    }
  }

  fn new_inherent_impl(
    type_params: Vector (TypeParam IrType),
    type_name: IrType,
    methods: Vector IrFunction,
    pos: Pos
  ) -> IrTraitImpl {
    struct {
      case_val = variant { ImplCase inherent_impl = () },
      type_params = type_params,
      trait_type = IrType::new_tuple (Vector::mk [IrType] ()),
      type_name = type_name,
      methods = methods,
      pos = pos
    }
  }

  fn to_bpl_string(ti: &Self, with_pos: bool) -> String {
    let s: String = String::from_view "";
    if with_pos && !((*ti).pos.filename.empty ()) {
      let ps: String = (*ti).pos.to_comment_string true;
      s.append (ps.view ());
    }
    s.append "impl";
    let nt: i64 = (*ti).type_params.size ();
    if nt > 0 {
      s.append " [";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { s.append ", "; }
        let tp: TypeParam IrType = (*ti).type_params.get i;
        s.append "'";
        s.append (tp.var.view ());
        i <- i + 1;
      }
      s.append "]";
    }
    match (*ti).case_val {
      inherent_impl _ => {
        s.append " ";
        let tn: String = ir_type_to_string (&(*ti).type_name);
        s.append (tn.view ());
        s.append " {\n";
      },
      trait_impl _ => {
        s.append " ";
        let tt: String = ir_type_to_string (&(*ti).trait_type);
        s.append (tt.view ());
        s.append " for ";
        let tn: String = ir_type_to_string (&(*ti).type_name);
        s.append (tn.view ());
        s.append " {\n";
      }
    }
    let nm: i64 = (*ti).methods.size ();
    let j: i64 = 0;
    for j < nm {
      let m: IrFunction = (*ti).methods.get j;
      s.append "  ";
      let ms: String = m.to_bpl_string false;
      s.append (ms.view ());
      s.append "\n";
      j <- j + 1;
    }
    s.append "}";
    s
  }
}

impl IrSignature {
  fn to_bpl_string(sig: &Self) -> String {
    let s: String = String::from_view "fn ";
    s.append ((*sig).id.view ());
    let nt: i64 = (*sig).type_params.size ();
    if nt > 0 {
      s.append " [";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { s.append ", "; }
        let tp: TypeParam IrType = (*sig).type_params.get i;
        s.append "'";
        s.append (tp.var.view ());
        i <- i + 1;
      }
      s.append "]";
    }
    s.append "(";
    let na: i64 = (*sig).args.size ();
    let j: i64 = 0;
    for j < na {
      if j > 0 { s.append ", "; }
      let a: FunctionArg = (*sig).args.get j;
      let as_: String = ir_function_arg_to_string (&a);
      s.append (as_.view ());
      j <- j + 1;
    }
    s.append ") -> ";
    let rs: String = ir_type_to_string (&(*sig).ret_type);
    s.append (rs.view ());
    s
  }
}

pub fn ir_decl_to_bpl_string(d: &IrDecl, with_pos: bool) -> String {
  let s: String = String::from_view "";
  if with_pos && !((*d).pos.filename.empty ()) {
    let ps: String = (*d).pos.to_comment_string true;
    s.append (ps.view ());
    s.append " ";
  }
  if (*d).export_flag {
    s.append "pub ";
  }
  match (*d).data {
    term_decl term => {
      s.append (term.id.view ());
      s.append ": ";
      let ts: String = ir_type_to_string (&term.typ);
      s.append (ts.view ());
    },
    alias_decl alias => {
      s.append "type ";
      s.append (alias.id.view ());
      if alias.kind.is_type_kind () {
        s.append " = ";
      } else {
        s.append " :: ";
        let ks: String = alias.kind.to_bpl_string ();
        s.append (ks.view ());
        s.append " = ";
      }
      let ts: String = ir_type_to_string (&alias.typ);
      s.append (ts.view ());
    },
    name_decl name => {
      s.append "type ";
      s.append (name.id.view ());
      if !(name.kind.is_type_kind ()) {
        s.append " :: ";
        let ks: String = name.kind.to_bpl_string ();
        s.append (ks.view ());
      }
    },
    trait_decl tr => {
      s.append "trait ";
      s.append (tr.id.view ());
      let nt: i64 = tr.type_params.size ();
      if nt > 0 {
        s.append " [";
        let i: i64 = 0;
        for i < nt {
          if i > 0 { s.append ", "; }
          let tp: TypeParam IrType = tr.type_params.get i;
          s.append "'";
          s.append (tp.var.view ());
          i <- i + 1;
        }
        s.append "]";
      }
      s.append " {\n";
      let nm: i64 = tr.methods.size ();
      let j: i64 = 0;
      for j < nm {
        let m: IrSignature = tr.methods.get j;
        s.append "  ";
        let ms: String = m.to_bpl_string ();
        s.append (ms.view ());
        s.append "\n";
        j <- j + 1;
      }
      s.append "}";
    },
    impl_decl im => {
      s.append "impl";
      let nt: i64 = im.type_params.size ();
      if nt > 0 {
        s.append " [";
        let i: i64 = 0;
        for i < nt {
          if i > 0 { s.append ", "; }
          let tp: TypeParam IrType = im.type_params.get i;
          s.append "'";
          s.append (tp.var.view ());
          i <- i + 1;
        }
        s.append "]";
      }
      match im.case_val {
        inherent_impl _ => {
          s.append " ";
          let tn: String = ir_type_to_string (&im.type_name);
          s.append (tn.view ());
          s.append " {\n";
        },
        trait_impl _ => {
          s.append " ";
          let tt: String = ir_type_to_string (&im.trait_type);
          s.append (tt.view ());
          s.append " for ";
          let tn: String = ir_type_to_string (&im.type_name);
          s.append (tn.view ());
          s.append " {\n";
        }
      }
      let nm: i64 = im.methods.size ();
      let j: i64 = 0;
      for j < nm {
        let m: IrSignature = im.methods.get j;
        s.append "  ";
        let ms: String = m.to_bpl_string ();
        s.append (ms.view ());
        s.append "\n";
        j <- j + 1;
      }
      s.append "}";
    }
  }
  s
}

impl IrImport {
  fn new_import(id: ModuleID) -> IrImport {
    let p: Pos = id.pos;
    struct { module_id = id, pos = p }
  }
}

impl IrImpl {
  fn new_impl(filename: Filename) -> IrImpl {
    let p: Pos = filename.pos;
    struct { relative_filename = filename, pos = p }
  }
}

impl IrFile {
  fn case_string(f: &Self) -> String {
    match (*f).case_val {
      file_base _ => String::from_view "base",
      file_impl _ => String::from_view "impl",
      file_ffi _ => String::from_view "ffi"
    }
  }

  fn to_bpl_string(f: &Self, with_pos: bool) -> String {
    let s: String = String::from_view "file \"";
    s.append ((*f).filename.value.view ());
    s.append "\" (";
    let cs: String = IrFile::case_string f;
    s.append (cs.view ());
    s.append ") {\n";
    let ni: i64 = (*f).file_imports.size ();
    if ni > 0 {
      s.append "  imports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrImport = (*f).file_imports.get i;
        s.append "    ";
        let ms: String = imp.module_id.to_string with_pos;
        s.append (ms.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "  }\n";
    }
    let nd: i64 = (*f).decls.size ();
    if nd > 0 {
      s.append "  decls {\n";
      let i: i64 = 0;
      for i < nd {
        let d: IrDecl = (*f).decls.get i;
        s.append "    ";
        let ds: String = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "  }\n";
    }
    let nti: i64 = (*f).trait_impls.size ();
    if nti > 0 {
      s.append "  traitImpls {\n";
      let i: i64 = 0;
      for i < nti {
        let ti: IrTraitImpl = (*f).trait_impls.get i;
        s.append "    ";
        let tis: String = ti.to_bpl_string with_pos;
        s.append (tis.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "  }\n";
    }
    let nf: i64 = (*f).functions.size ();
    if nf > 0 {
      s.append "  functions {\n";
      let i: i64 = 0;
      for i < nf {
        let fn_: IrFunction = (*f).functions.get i;
        s.append "    ";
        let fns: String = fn_.to_bpl_string with_pos;
        s.append (fns.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "  }\n";
    }
    s.append "}\n";
    s
  }
}

impl IrModule {
  fn to_bpl_string(m: &Self, with_pos: bool) -> String {
    let s: String = String::from_view "module ";
    s.append ((*m).module_id.name.view ());
    s.append "\n";
    let ni: i64 = (*m).mod_imports.size ();
    if ni > 0 {
      s.append "\nimports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrResolvedImport = (*m).mod_imports.get i;
        s.append "  ";
        s.append (imp.module_id.name.view ());
        if !(imp.resolved_filename.value.empty ()) {
          s.append " \"";
          s.append (imp.resolved_filename.value.view ());
          s.append "\"";
        }
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nim: i64 = (*m).mod_impls.size ();
    if nim > 0 {
      s.append "\nimpls {\n";
      let i: i64 = 0;
      for i < nim {
        let im: IrImpl = (*m).mod_impls.get i;
        s.append "  \"";
        s.append (im.relative_filename.value.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nfl: i64 = (*m).mod_flags.size ();
    if nfl > 0 {
      s.append "\nflags {\n";
      let i: i64 = 0;
      for i < nfl {
        let fl: String = (*m).mod_flags.get i;
        s.append "  \"";
        s.append (fl.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nid: i64 = (*m).import_decls.size ();
    if nid > 0 {
      s.append "\nimportDecls {\n";
      let i: i64 = 0;
      for i < nid {
        let d: IrDecl = (*m).import_decls.get i;
        s.append "  ";
        let ds: String = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nf: i64 = (*m).files.size ();
    let fi: i64 = 0;
    for fi < nf {
      let f: IrFile = (*m).files.get fi;
      s.append "\n";
      let fs: String = f.to_bpl_string with_pos;
      s.append (fs.view ());
      fi <- fi + 1;
    }
    s
  }
}

impl IrTypedModule {
  fn to_bpl_string(m: &Self, with_pos: bool) -> String {
    let s: String = String::from_view "module ";
    s.append ((*m).module_id.name.view ());
    s.append "\n";
    let ni: i64 = (*m).mod_imports.size ();
    if ni > 0 {
      s.append "\nimports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrResolvedImport = (*m).mod_imports.get i;
        s.append "  ";
        s.append (imp.module_id.name.view ());
        s.append " \"";
        s.append (imp.resolved_filename.value.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nim: i64 = (*m).mod_impls.size ();
    if nim > 0 {
      s.append "\nimpls {\n";
      let i: i64 = 0;
      for i < nim {
        let im: IrImpl = (*m).mod_impls.get i;
        s.append "  \"";
        s.append (im.relative_filename.value.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nfl: i64 = (*m).mod_flags.size ();
    if nfl > 0 {
      s.append "\nflags {\n";
      let i: i64 = 0;
      for i < nfl {
        let fl: String = (*m).mod_flags.get i;
        s.append "  \"";
        s.append (fl.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nid: i64 = (*m).import_decls.size ();
    if nid > 0 {
      s.append "\nimportDecls {\n";
      let i: i64 = 0;
      for i < nid {
        let d: IrDecl = (*m).import_decls.get i;
        s.append "  ";
        let ds: String = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nffi: i64 = (*m).ffi_decls.size ();
    if nffi > 0 {
      s.append "\nffiDecls {\n";
      let i: i64 = 0;
      for i < nffi {
        let d: IrDecl = (*m).ffi_decls.get i;
        s.append "  ";
        let ds: String = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nd: i64 = (*m).decls.size ();
    if nd > 0 {
      s.append "\ndecls {\n";
      let i: i64 = 0;
      for i < nd {
        let d: IrDecl = (*m).decls.get i;
        s.append "  ";
        let ds: String = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nti: i64 = (*m).trait_impls.size ();
    if nti > 0 {
      s.append "\ntraitImpls {\n";
      let i: i64 = 0;
      for i < nti {
        let ti: IrTraitImpl = (*m).trait_impls.get i;
        s.append "  ";
        let tis: String = ti.to_bpl_string with_pos;
        s.append (tis.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nf: i64 = (*m).functions.size ();
    if nf > 0 {
      s.append "\nfunctions {\n";
      let i: i64 = 0;
      for i < nf {
        let f: IrFunction = (*m).functions.get i;
        s.append "  ";
        let fs: String = f.to_bpl_string with_pos;
        s.append (fs.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    s
  }
}

pub fn ir_clean_imports(imps: Vector IrImport) -> Vector IrImport {
  let out: Vector IrImport = Vector::mk [IrImport] ();
  let seen: Set String = Set::mk [String] ();
  let n: i64 = imps.size ();
  let i: i64 = 0;
  for i < n {
    let imp: IrImport = imps.get i;
    let norm: String = imp.module_id.to_filename ();
    if seen.insert norm {
      out.push_back imp;
    }
    i <- i + 1;
  }
  out
}

pub fn ir_clean_decls(decls: Vector IrDecl) -> Vector IrDecl {
  let out: Vector IrDecl = Vector::mk [IrDecl] ();
  let seen: Set String = Set::mk [String] ();
  let n: i64 = decls.size ();
  let i: i64 = 0;
  for i < n {
    let d: IrDecl = decls.get i;
    let key: String = d.id ();
    if seen.insert key {
      out.push_back d;
    }
    i <- i + 1;
  }
  out
}

pub fn ir_clean_trait_impls(trait_impls: Vector IrTraitImpl) -> Vector IrTraitImpl {
  let out: Vector IrTraitImpl = Vector::mk [IrTraitImpl] ();
  let seen: Set String = Set::mk [String] ();
  let n: i64 = trait_impls.size ();
  let i: i64 = 0;
  for i < n {
    let ti: IrTraitImpl = trait_impls.get i;
    let key: String = ti.to_bpl_string false;
    if seen.insert key {
      out.push_back ti;
    }
    i <- i + 1;
  }
  out
}
