implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
  bapel.stl
}

pub type IrFunction ['m: Region] = struct {
  id: stl::string,
  type_params: Vec 'm (TypeParam 'm (IrType 'm)),
  args: Vec 'm (FunctionArg 'm),
  ret_type: IrType 'm,
  body: IrTerm 'm,
  export_flag: bool,
  pos: Pos
}

pub type IrSignature ['m: Region] = struct {
  id: stl::string,
  type_params: Vec 'm (TypeParam 'm (IrType 'm)),
  args: Vec 'm (FunctionArg 'm),
  ret_type: IrType 'm
}

pub type ImplCase = variant {
  trait_impl (),
  inherent_impl ()
}

pub type IrDeclData ['m: Region] = variant {
  term_decl struct {
    id: stl::string,
    typ: IrType 'm
  },
  alias_decl struct {
    id: stl::string,
    kind: IrKind 'm,
    typ: IrType 'm
  },
  name_decl struct {
    id: stl::string,
    kind: IrKind 'm
  },
  trait_decl struct {
    id: stl::string,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    methods: Vec 'm (IrSignature 'm)
  },
  impl_decl struct {
    case_val: ImplCase,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    trait_type: IrType 'm,
    type_name: IrType 'm,
    methods: Vec 'm (IrSignature 'm)
  }
}

pub type IrDecl ['m: Region] = struct {
  data: IrDeclData 'm,
  export_flag: bool,
  pos: Pos
}

pub type IrTraitImpl ['m: Region] = struct {
  case_val: ImplCase,
  type_params: Vec 'm (TypeParam 'm (IrType 'm)),
  trait_type: IrType 'm,
  type_name: IrType 'm,
  methods: Vec 'm (IrFunction 'm),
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
  deps: stl::vector ModuleID
}

pub type IrFile ['m: Region] = struct {
  case_val: IrFileCase,
  filename: Filename,
  file_imports: stl::vector IrImport,
  decls: stl::vector (IrDecl 'm),
  trait_impls: stl::vector (IrTraitImpl 'm),
  functions: stl::vector (IrFunction 'm)
}

pub type IrModule ['m: Region] = struct {
  module_id: ModuleID,
  mod_imports: stl::vector IrResolvedImport,
  mod_impls: stl::vector IrImpl,
  mod_flags: stl::vector stl::string,
  import_decls: stl::vector (IrDecl 'm),
  files: stl::vector (IrFile 'm)
}

pub type IrTypedModule ['m: Region] = struct {
  module_id: ModuleID,
  mod_imports: stl::vector IrResolvedImport,
  mod_impls: stl::vector IrImpl,
  mod_flags: stl::vector stl::string,
  import_decls: stl::vector (IrDecl 'm),
  ffi_decls: stl::vector (IrDecl 'm),
  decls: stl::vector (IrDecl 'm),
  trait_impls: stl::vector (IrTraitImpl 'm),
  functions: stl::vector (IrFunction 'm)
}

impl ['m: Region] IrDecl 'm {
  fn new_term(id: stl::string, typ: IrType 'm, export_flag: bool, pos: Pos) -> IrDecl 'm {
    struct {
      data = variant { (IrDeclData 'm) term_decl = struct {
          id = id,
          typ = typ
        }
      },
      export_flag = export_flag,
      pos = pos
    }
  }

  fn new_alias(id: stl::string, kind: IrKind 'm, typ: IrType 'm, export_flag: bool) -> IrDecl 'm {
    struct {
      data = variant { (IrDeclData 'm) alias_decl = struct {
          id = id,
          kind = kind,
          typ = typ
        }
      },
      export_flag = export_flag,
      pos = Pos::empty ()
    }
  }

  fn new_trait(id: stl::string, type_params: Vec 'm (TypeParam 'm (IrType 'm)), methods: Vec 'm (IrSignature 'm), export_flag: bool, pos: Pos) -> IrDecl 'm {
    struct {
      data = variant { (IrDeclData 'm) trait_decl = struct {
          id = id,
          type_params = type_params,
          methods = methods
        }
      },
      export_flag = export_flag,
      pos = pos
    }
  }

  fn new_name(id: stl::string, kind: IrKind 'm, export_flag: bool) -> IrDecl 'm {
    struct {
      data = variant { (IrDeclData 'm) name_decl = struct {
          id = id,
          kind = kind
        }
      },
      export_flag = export_flag,
      pos = Pos::empty ()
    }
  }

  fn new_impl(case_val: ImplCase, type_params: Vec 'm (TypeParam 'm (IrType 'm)), trait_type: IrType 'm, type_name: IrType 'm, methods: Vec 'm (IrSignature 'm), pos: Pos) -> IrDecl 'm {
    struct {
      data = variant { (IrDeclData 'm) impl_decl = struct {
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

  fn id(d: &Self) -> stl::string {
    match d.data {
      term_decl t => t.id,
      alias_decl a => a.id,
      name_decl n => n.id,
      trait_decl tr => tr.id,
      impl_decl im => {
        let s: stl::string = stl::string::from_view "impl:";
        match im.case_val {
          inherent_impl _ => {
            let tn: stl::string = im.type_name.to_string ();
            s.append (tn.view ());
          },
          trait_impl _ => {
            let tt: stl::string = im.trait_type.to_string ();
            let tn: stl::string = im.type_name.to_string ();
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

impl ['m: Region] IrFunction 'm {
  fn to_decl(f: &Self, reg: RegionHandle 'm) -> IrDecl 'm {
    let n_args: i64 = f.args.size ();
    let arg_type: IrType 'm = if n_args == 0 {
      IrType::new_unit ()
    } else if n_args == 1 {
      let a0: FunctionArg 'm = f.args.get 0;
      a0.typ
    } else {
      let elems: Vec 'm (IrType 'm) = Vec::mk ['m, IrType 'm] reg;
      let i: i64 = 0;
      for i < n_args {
        let ai: FunctionArg 'm = f.args.get i;
        elems.push ai.typ;
        i <- i + 1;
      }
      IrType::new_tuple elems
    };
    let ft: IrType 'm = IrType::new_fun (reg, arg_type, f.ret_type);
    let nt: i64 = f.type_params.size ();
    let ti: i64 = nt - 1;
    for ti >= 0 {
      ft <- IrType::new_forall (reg, f.type_params.get ti, ft);
      ti <- ti - 1;
    }
    IrDecl::new_term (f.id, ft, f.export_flag, f.pos)
  }

  fn to_bpl_string(f: &Self, with_pos: bool) -> stl::string {
    let s: stl::string = stl::string::from_view "";
    if with_pos && !(f.pos.filename.empty ()) {
      let ps: stl::string = f.pos.to_comment_string true;
      s.append (ps.view ());
    }
    if f.export_flag {
      s.append "pub ";
    }
    s.append "fn ";
    s.append (f.id.view ());
    let nt: i64 = f.type_params.size ();
    if nt > 0 {
      s.append "[";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { s.append ", "; }
        let tp: TypeParam 'm (IrType 'm) = f.type_params.get i;
        s.append "'";
        s.append (tp.var.view ());
        s.append " ";
        let ks: stl::string = tp.kind.to_bpl_string ();
        s.append (ks.view ());
        i <- i + 1;
      }
      s.append "]";
    }
    s.append "(";
    let na: i64 = f.args.size ();
    let j: i64 = 0;
    for j < na {
      if j > 0 { s.append ", "; }
      let a: FunctionArg 'm = f.args.get j;
      let as_: stl::string = ir_function_arg_to_string (&a);
      s.append (as_.view ());
      j <- j + 1;
    }
    s.append ") -> ";
    let rs: stl::string = ir_type_to_string (&f.ret_type);
    s.append (rs.view ());
    s.append " ";
    let bs: stl::string = f.body.to_bpl_string ();
    s.append (bs.view ());
    s
  }

  fn new_fn(
    export_flag: bool,
    id: stl::string,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    args: Vec 'm (FunctionArg 'm),
    ret_type: IrType 'm,
    body: IrTerm 'm
  ) -> IrFunction 'm {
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

impl ['m: Region] IrTraitImpl 'm {
  fn to_decl(ti: &Self, reg: RegionHandle 'm) -> IrDecl 'm {
    let sigs: Vec 'm (IrSignature 'm) = Vec::mk ['m, IrSignature 'm] reg;
    let n: i64 = ti.methods.size ();
    let i: i64 = 0;
    for i < n {
      let m: IrFunction 'm = ti.methods.get i;
      let sig: IrSignature 'm = struct {
        id = m.id,
        type_params = m.type_params,
        args = m.args,
        ret_type = m.ret_type
      };
      sigs.push sig;
      i <- i + 1;
    }
    IrDecl::new_impl (ti.case_val, ti.type_params, ti.trait_type, ti.type_name, sigs, ti.pos)
  }

  fn new_trait_impl(
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    trait_type: IrType 'm,
    type_name: IrType 'm,
    methods: Vec 'm (IrFunction 'm),
    pos: Pos
  ) -> IrTraitImpl 'm {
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
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    type_name: IrType 'm,
    methods: Vec 'm (IrFunction 'm),
    pos: Pos
  ) -> IrTraitImpl 'm {
    struct {
      case_val = variant { ImplCase inherent_impl = () },
      type_params = type_params,
      trait_type = IrType::new_unit (),
      type_name = type_name,
      methods = methods,
      pos = pos
    }
  }

  fn to_bpl_string(ti: &Self, with_pos: bool) -> stl::string {
    let s: stl::string = stl::string::from_view "";
    if with_pos && !(ti.pos.filename.empty ()) {
      let ps: stl::string = ti.pos.to_comment_string true;
      s.append (ps.view ());
    }
    s.append "impl";
    let nt: i64 = ti.type_params.size ();
    if nt > 0 {
      s.append " [";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { s.append ", "; }
        let tp: TypeParam 'm (IrType 'm) = ti.type_params.get i;
        s.append "'";
        s.append (tp.var.view ());
        i <- i + 1;
      }
      s.append "]";
    }
    match ti.case_val {
      inherent_impl _ => {
        s.append " ";
        let tn: stl::string = ir_type_to_string (&ti.type_name);
        s.append (tn.view ());
        s.append " {\n";
      },
      trait_impl _ => {
        s.append " ";
        let tt: stl::string = ir_type_to_string (&ti.trait_type);
        s.append (tt.view ());
        s.append " for ";
        let tn: stl::string = ir_type_to_string (&ti.type_name);
        s.append (tn.view ());
        s.append " {\n";
      }
    }
    let nm: i64 = ti.methods.size ();
    let j: i64 = 0;
    for j < nm {
      let m: IrFunction 'm = ti.methods.get j;
      s.append "  ";
      let ms: stl::string = m.to_bpl_string false;
      s.append (ms.view ());
      s.append "\n";
      j <- j + 1;
    }
    s.append "}";
    s
  }
}

impl ['m: Region] IrSignature 'm {
  fn to_bpl_string(sig: &Self) -> stl::string {
    let s: stl::string = stl::string::from_view "fn ";
    s.append (sig.id.view ());
    let nt: i64 = sig.type_params.size ();
    if nt > 0 {
      s.append " [";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { s.append ", "; }
        let tp: TypeParam 'm (IrType 'm) = sig.type_params.get i;
        s.append "'";
        s.append (tp.var.view ());
        i <- i + 1;
      }
      s.append "]";
    }
    s.append "(";
    let na: i64 = sig.args.size ();
    let j: i64 = 0;
    for j < na {
      if j > 0 { s.append ", "; }
      let a: FunctionArg 'm = sig.args.get j;
      let as_: stl::string = ir_function_arg_to_string (&a);
      s.append (as_.view ());
      j <- j + 1;
    }
    s.append ") -> ";
    let rs: stl::string = ir_type_to_string (&sig.ret_type);
    s.append (rs.view ());
    s
  }
}

pub fn ir_decl_to_bpl_string ['m: Region](d: &IrDecl 'm, with_pos: bool) -> stl::string {
  let s: stl::string = stl::string::from_view "";
  if with_pos && !(d.pos.filename.empty ()) {
    let ps: stl::string = d.pos.to_comment_string true;
    s.append (ps.view ());
    s.append " ";
  }
  if d.export_flag {
    s.append "pub ";
  }
  match d.data {
    term_decl term => {
      s.append (term.id.view ());
      s.append ": ";
      let ts: stl::string = ir_type_to_string (&term.typ);
      s.append (ts.view ());
    },
    alias_decl alias => {
      s.append "type ";
      s.append (alias.id.view ());
      if alias.kind.is_type_kind () {
        s.append " = ";
      } else {
        s.append " :: ";
        let ks: stl::string = alias.kind.to_bpl_string ();
        s.append (ks.view ());
        s.append " = ";
      }
      let ts: stl::string = ir_type_to_string (&alias.typ);
      s.append (ts.view ());
    },
    name_decl name => {
      s.append "type ";
      s.append (name.id.view ());
      if !(name.kind.is_type_kind ()) {
        s.append " :: ";
        let ks: stl::string = name.kind.to_bpl_string ();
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
          let tp: TypeParam 'm (IrType 'm) = tr.type_params.get i;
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
        let m: IrSignature 'm = tr.methods.get j;
        s.append "  ";
        let ms: stl::string = m.to_bpl_string ();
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
          let tp: TypeParam 'm (IrType 'm) = im.type_params.get i;
          s.append "'";
          s.append (tp.var.view ());
          i <- i + 1;
        }
        s.append "]";
      }
      match im.case_val {
        inherent_impl _ => {
          s.append " ";
          let tn: stl::string = ir_type_to_string (&im.type_name);
          s.append (tn.view ());
          s.append " {\n";
        },
        trait_impl _ => {
          s.append " ";
          let tt: stl::string = ir_type_to_string (&im.trait_type);
          s.append (tt.view ());
          s.append " for ";
          let tn: stl::string = ir_type_to_string (&im.type_name);
          s.append (tn.view ());
          s.append " {\n";
        }
      }
      let nm: i64 = im.methods.size ();
      let j: i64 = 0;
      for j < nm {
        let m: IrSignature 'm = im.methods.get j;
        s.append "  ";
        let ms: stl::string = m.to_bpl_string ();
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

impl ['m: Region] IrFile 'm {
  fn case_string(f: &Self) -> stl::string {
    match f.case_val {
      file_base _ => stl::string::from_view "base",
      file_impl _ => stl::string::from_view "impl",
      file_ffi _ => stl::string::from_view "ffi"
    }
  }

  fn to_bpl_string(f: &Self, with_pos: bool) -> stl::string {
    let s: stl::string = stl::string::from_view "file \"";
    s.append (f.filename.value.view ());
    s.append "\" (";
    let cs: stl::string = IrFile::case_string f;
    s.append (cs.view ());
    s.append ") {\n";
    let ni: i64 = f.file_imports.size ();
    if ni > 0 {
      s.append "  imports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrImport = f.file_imports.get i;
        s.append "    ";
        let ms: stl::string = imp.module_id.to_string with_pos;
        s.append (ms.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "  }\n";
    }
    let nd: i64 = f.decls.size ();
    if nd > 0 {
      s.append "  decls {\n";
      let i: i64 = 0;
      for i < nd {
        let d: IrDecl 'm = f.decls.get i;
        s.append "    ";
        let ds: stl::string = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "  }\n";
    }
    let nti: i64 = f.trait_impls.size ();
    if nti > 0 {
      s.append "  traitImpls {\n";
      let i: i64 = 0;
      for i < nti {
        let ti: IrTraitImpl 'm = f.trait_impls.get i;
        s.append "    ";
        let tis: stl::string = ti.to_bpl_string with_pos;
        s.append (tis.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "  }\n";
    }
    let nf: i64 = f.functions.size ();
    if nf > 0 {
      s.append "  functions {\n";
      let i: i64 = 0;
      for i < nf {
        let fn_: IrFunction 'm = f.functions.get i;
        s.append "    ";
        let fns: stl::string = fn_.to_bpl_string with_pos;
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

impl ['m: Region] IrModule 'm {
  fn to_bpl_string(m: &Self, with_pos: bool) -> stl::string {
    let s: stl::string = stl::string::from_view "module ";
    s.append (m.module_id.name.view ());
    s.append "\n";
    let ni: i64 = m.mod_imports.size ();
    if ni > 0 {
      s.append "\nimports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrResolvedImport = m.mod_imports.get i;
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
    let nim: i64 = m.mod_impls.size ();
    if nim > 0 {
      s.append "\nimpls {\n";
      let i: i64 = 0;
      for i < nim {
        let im: IrImpl = m.mod_impls.get i;
        s.append "  \"";
        s.append (im.relative_filename.value.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nfl: i64 = m.mod_flags.size ();
    if nfl > 0 {
      s.append "\nflags {\n";
      let i: i64 = 0;
      for i < nfl {
        let fl: stl::string = m.mod_flags.get i;
        s.append "  \"";
        s.append (fl.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nid: i64 = m.import_decls.size ();
    if nid > 0 {
      s.append "\nimportDecls {\n";
      let i: i64 = 0;
      for i < nid {
        let d: IrDecl 'm = m.import_decls.get i;
        s.append "  ";
        let ds: stl::string = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nf: i64 = m.files.size ();
    let fi: i64 = 0;
    for fi < nf {
      let f: IrFile 'm = m.files.get fi;
      s.append "\n";
      let fs: stl::string = f.to_bpl_string with_pos;
      s.append (fs.view ());
      fi <- fi + 1;
    }
    s
  }
}

impl ['m: Region] IrTypedModule 'm {
  fn to_bpl_string(m: &Self, with_pos: bool) -> stl::string {
    let s: stl::string = stl::string::from_view "module ";
    s.append (m.module_id.name.view ());
    s.append "\n";
    let ni: i64 = m.mod_imports.size ();
    if ni > 0 {
      s.append "\nimports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrResolvedImport = m.mod_imports.get i;
        s.append "  ";
        s.append (imp.module_id.name.view ());
        s.append " \"";
        s.append (imp.resolved_filename.value.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nim: i64 = m.mod_impls.size ();
    if nim > 0 {
      s.append "\nimpls {\n";
      let i: i64 = 0;
      for i < nim {
        let im: IrImpl = m.mod_impls.get i;
        s.append "  \"";
        s.append (im.relative_filename.value.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nfl: i64 = m.mod_flags.size ();
    if nfl > 0 {
      s.append "\nflags {\n";
      let i: i64 = 0;
      for i < nfl {
        let fl: stl::string = m.mod_flags.get i;
        s.append "  \"";
        s.append (fl.view ());
        s.append "\"\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nid: i64 = m.import_decls.size ();
    if nid > 0 {
      s.append "\nimportDecls {\n";
      let i: i64 = 0;
      for i < nid {
        let d: IrDecl 'm = m.import_decls.get i;
        s.append "  ";
        let ds: stl::string = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nffi: i64 = m.ffi_decls.size ();
    if nffi > 0 {
      s.append "\nffiDecls {\n";
      let i: i64 = 0;
      for i < nffi {
        let d: IrDecl 'm = m.ffi_decls.get i;
        s.append "  ";
        let ds: stl::string = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nd: i64 = m.decls.size ();
    if nd > 0 {
      s.append "\ndecls {\n";
      let i: i64 = 0;
      for i < nd {
        let d: IrDecl 'm = m.decls.get i;
        s.append "  ";
        let ds: stl::string = ir_decl_to_bpl_string (&d, with_pos);
        s.append (ds.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nti: i64 = m.trait_impls.size ();
    if nti > 0 {
      s.append "\ntraitImpls {\n";
      let i: i64 = 0;
      for i < nti {
        let ti: IrTraitImpl 'm = m.trait_impls.get i;
        s.append "  ";
        let tis: stl::string = ti.to_bpl_string with_pos;
        s.append (tis.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    let nf: i64 = m.functions.size ();
    if nf > 0 {
      s.append "\nfunctions {\n";
      let i: i64 = 0;
      for i < nf {
        let f: IrFunction 'm = m.functions.get i;
        s.append "  ";
        let fs: stl::string = f.to_bpl_string with_pos;
        s.append (fs.view ());
        s.append "\n";
        i <- i + 1;
      }
      s.append "}\n";
    }
    s
  }
}

pub fn ir_clean_imports(imps: stl::vector IrImport) -> stl::vector IrImport {
  let out: stl::vector IrImport = stl::vector::mk [IrImport] ();
  region tmp : Global {
    let seen: Set tmp stl::string = Set::mk [tmp, stl::string] tmp;
    let n: i64 = imps.size ();
    let i: i64 = 0;
    for i < n {
      let imp: IrImport = imps.get i;
      let norm: stl::string = imp.module_id.to_filename ();
      if !(seen.contains &norm) {
        seen.insert norm;
        out.push_back imp;
      }
      i <- i + 1;
    }
    ()
  };
  out
}

pub fn ir_clean_decls ['m: Region](decls: stl::vector (IrDecl 'm)) -> stl::vector (IrDecl 'm) {
  let out: stl::vector (IrDecl 'm) = stl::vector::mk [IrDecl 'm] ();
  region tmp : Global {
    let seen: Set tmp stl::string = Set::mk [tmp, stl::string] tmp;
    let n: i64 = decls.size ();
    let i: i64 = 0;
    for i < n {
      let d: IrDecl 'm = decls.get i;
      let key: stl::string = d.id ();
      if !(seen.contains &key) {
        seen.insert key;
        out.push_back d;
      }
      i <- i + 1;
    }
    ()
  };
  out
}

pub fn ir_clean_trait_impls ['m: Region](trait_impls: stl::vector (IrTraitImpl 'm)) -> stl::vector (IrTraitImpl 'm) {
  let out: stl::vector (IrTraitImpl 'm) = stl::vector::mk [IrTraitImpl 'm] ();
  region tmp : Global {
    let seen: Set tmp stl::string = Set::mk [tmp, stl::string] tmp;
    let n: i64 = trait_impls.size ();
    let i: i64 = 0;
    for i < n {
      let ti: IrTraitImpl 'm = trait_impls.get i;
      let key: stl::string = ti.to_bpl_string false;
      if !(seen.contains &key) {
        seen.insert key;
        out.push_back ti;
      }
      i <- i + 1;
    }
    ()
  };
  out
}
