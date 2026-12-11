implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
  bapel.stl
}

pub type IrFunction ['m: Region] = struct {
  id: String 'm,
  type_params: Vec 'm (TypeParam 'm (IrType 'm)),
  args: Vec 'm (FunctionArg 'm),
  ret_type: IrType 'm,
  body: IrTerm 'm,
  export_flag: bool,
  pos: Pos
}

pub type IrSignature ['m: Region] = struct {
  id: String 'm,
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
    id: String 'm,
    typ: IrType 'm
  },
  alias_decl struct {
    id: String 'm,
    kind: IrKind 'm,
    typ: IrType 'm
  },
  name_decl struct {
    id: String 'm,
    kind: IrKind 'm
  },
  trait_decl struct {
    id: String 'm,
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

pub type IrResolvedImport ['m: Region] = struct {
  module_id: ModuleID,
  resolved_filename: Filename,
  deps: Vec 'm ModuleID
}

pub type IrFile ['m: Region] = struct {
  case_val: IrFileCase,
  filename: Filename,
  file_imports: Vec 'm IrImport,
  decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (IrFunction 'm)
}

pub type IrModule ['m: Region] = struct {
  module_id: ModuleID,
  mod_imports: Vec 'm (IrResolvedImport 'm),
  mod_impls: Vec 'm IrImpl,
  mod_flags: Vec 'm stl::string,
  import_decls: Vec 'm (IrDecl 'm),
  files: Vec 'm (IrFile 'm)
}

pub type IrTypedModule ['m: Region] = struct {
  module_id: ModuleID,
  mod_imports: Vec 'm (IrResolvedImport 'm),
  mod_impls: Vec 'm IrImpl,
  mod_flags: Vec 'm stl::string,
  import_decls: Vec 'm (IrDecl 'm),
  ffi_decls: Vec 'm (IrDecl 'm),
  decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (IrFunction 'm)
}

impl ['m: Region] IrSignature 'm {
  fn write_bpl ['r: Region](sig: &Self, sb: &StringBuilder 'r) -> () {
    sb.append "fn ";
    sb.append (sig.id.view ());
    let nt: i64 = sig.type_params.size ();
    if nt > 0 {
      sb.append " [";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { sb.append ", "; () }
        let tp: TypeParam 'm (IrType 'm) = sig.type_params.get i;
        sb.append "'";
        sb.append (tp.var.view ());
        i <- i + 1;
      }
      sb.append "]";
      ()
    }
    sb.append "(";
    let na: i64 = sig.args.size ();
    let j: i64 = 0;
    for j < na {
      if j > 0 { sb.append ", "; () }
      let a: FunctionArg 'm = sig.args.get j;
      ir_function_arg_write ['m, 'r] (sb, &a);
      j <- j + 1;
    }
    sb.append ") -> ";
    ir_type_write ['m, 'r] (sb, &sig.ret_type);
  }

  fn to_bpl_string(sig: &Self) -> stl::string {
    region tmp : Global {
      let sb: StringBuilder tmp = StringBuilder::mk tmp;
      sig.write_bpl &sb;
      sb.to_string ()
    }
  }
}

impl ['m: Region] IrDecl 'm {
  fn new_term(id: String 'm, typ: IrType 'm, export_flag: bool, pos: Pos) -> IrDecl 'm {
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

  fn new_alias(id: String 'm, kind: IrKind 'm, typ: IrType 'm, export_flag: bool) -> IrDecl 'm {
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

  fn new_trait(id: String 'm, type_params: Vec 'm (TypeParam 'm (IrType 'm)), methods: Vec 'm (IrSignature 'm), export_flag: bool, pos: Pos) -> IrDecl 'm {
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

  fn new_name(id: String 'm, kind: IrKind 'm, export_flag: bool) -> IrDecl 'm {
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
      term_decl t => stl::string::from_view (t.id.view ()),
      alias_decl a => stl::string::from_view (a.id.view ()),
      name_decl n => stl::string::from_view (n.id.view ()),
      trait_decl tr => stl::string::from_view (tr.id.view ()),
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

  fn write_bpl ['r: Region](d: &Self, sb: &StringBuilder 'r, with_pos: bool) -> () {
    if with_pos && !(d.pos.filename.empty ()) {
      let ps: stl::string = d.pos.to_comment_string true;
      sb.append (ps.view ());
      sb.append " ";
      ()
    }
    if d.export_flag {
      sb.append "pub ";
      ()
    }
    match d.data {
      term_decl term => {
        sb.append (term.id.view ());
        sb.append ": ";
        ir_type_write ['m, 'r] (sb, &term.typ);
      },
      alias_decl alias => {
        sb.append "type ";
        sb.append (alias.id.view ());
        if alias.kind.is_type_kind () {
          sb.append " = ";
          ()
        } else {
          sb.append " :: ";
          alias.kind.write_bpl sb;
          sb.append " = ";
          ()
        }
        ir_type_write ['m, 'r] (sb, &alias.typ);
      },
      name_decl name => {
        sb.append "type ";
        sb.append (name.id.view ());
        if !(name.kind.is_type_kind ()) {
          sb.append " :: ";
          name.kind.write_bpl sb;
        }
        ()
      },
      trait_decl tr => {
        sb.append "trait ";
        sb.append (tr.id.view ());
        let nt: i64 = tr.type_params.size ();
        if nt > 0 {
          sb.append " [";
          let i: i64 = 0;
          for i < nt {
            if i > 0 { sb.append ", "; () }
            let tp: TypeParam 'm (IrType 'm) = tr.type_params.get i;
            sb.append "'";
            sb.append (tp.var.view ());
            i <- i + 1;
          }
          sb.append "]";
          ()
        }
        sb.append " {\n";
        let nm: i64 = tr.methods.size ();
        let j: i64 = 0;
        for j < nm {
          let m: IrSignature 'm = tr.methods.get j;
          sb.append "  ";
          m.write_bpl sb;
          sb.append "\n";
          j <- j + 1;
        }
        sb.append "}";
        ()
      },
      impl_decl im => {
        sb.append "impl";
        let nt: i64 = im.type_params.size ();
        if nt > 0 {
          sb.append " [";
          let i: i64 = 0;
          for i < nt {
            if i > 0 { sb.append ", "; () }
            let tp: TypeParam 'm (IrType 'm) = im.type_params.get i;
            sb.append "'";
            sb.append (tp.var.view ());
            i <- i + 1;
          }
          sb.append "]";
          ()
        }
        match im.case_val {
          inherent_impl _ => {
            sb.append " ";
            ir_type_write ['m, 'r] (sb, &im.type_name);
            sb.append " {\n";
            ()
          },
          trait_impl _ => {
            sb.append " ";
            ir_type_write ['m, 'r] (sb, &im.trait_type);
            sb.append " for ";
            ir_type_write ['m, 'r] (sb, &im.type_name);
            sb.append " {\n";
            ()
          }
        }
        let nm: i64 = im.methods.size ();
        let j: i64 = 0;
        for j < nm {
          let m: IrSignature 'm = im.methods.get j;
          sb.append "  ";
          m.write_bpl sb;
          sb.append "\n";
          j <- j + 1;
        }
        sb.append "}";
        ()
      }
    }
  }

  fn to_bpl_string(d: &Self, with_pos: bool) -> stl::string {
    region tmp : Global {
      let sb: StringBuilder tmp = StringBuilder::mk tmp;
      d.write_bpl (&sb, with_pos);
      sb.to_string ()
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

  fn write_bpl ['r: Region](f: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
    if with_pos && !(f.pos.filename.empty ()) {
      let ps: stl::string = f.pos.to_comment_string true;
      sb.append (ps.view ());
      ()
    }
    if f.export_flag {
      sb.append "pub ";
      ()
    }
    sb.append "fn ";
    sb.append (f.id.view ());
    let nt: i64 = f.type_params.size ();
    if nt > 0 {
      sb.append "[";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { sb.append ", "; () }
        let tp: TypeParam 'm (IrType 'm) = f.type_params.get i;
        sb.append "'";
        sb.append (tp.var.view ());
        sb.append " ";
        tp.kind.write_bpl sb;
        i <- i + 1;
      }
      sb.append "]";
      ()
    }
    sb.append "(";
    let na: i64 = f.args.size ();
    let j: i64 = 0;
    for j < na {
      if j > 0 { sb.append ", "; () }
      let a: FunctionArg 'm = f.args.get j;
      ir_function_arg_write ['m, 'r] (sb, &a);
      j <- j + 1;
    }
    sb.append ") -> ";
    ir_type_write ['m, 'r] (sb, &f.ret_type);
    sb.append " ";
    f.body.write_bpl (reg, sb);
  }

  fn to_bpl_string(f: &Self, with_pos: bool) -> stl::string {
    region tmp : Global {
      let sb: StringBuilder tmp = StringBuilder::mk tmp;
      f.write_bpl (tmp, &sb, with_pos);
      sb.to_string ()
    }
  }

  fn new_fn(
    export_flag: bool,
    id: String 'm,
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

  fn write_bpl ['r: Region](ti: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
    if with_pos && !(ti.pos.filename.empty ()) {
      let ps: stl::string = ti.pos.to_comment_string true;
      sb.append (ps.view ());
      ()
    }
    sb.append "impl";
    let nt: i64 = ti.type_params.size ();
    if nt > 0 {
      sb.append " [";
      let i: i64 = 0;
      for i < nt {
        if i > 0 { sb.append ", "; () }
        let tp: TypeParam 'm (IrType 'm) = ti.type_params.get i;
        sb.append "'";
        sb.append (tp.var.view ());
        i <- i + 1;
      }
      sb.append "]";
      ()
    }
    match ti.case_val {
      inherent_impl _ => {
        sb.append " ";
        ir_type_write ['m, 'r] (sb, &ti.type_name);
        sb.append " {\n";
        ()
      },
      trait_impl _ => {
        sb.append " ";
        ir_type_write ['m, 'r] (sb, &ti.trait_type);
        sb.append " for ";
        ir_type_write ['m, 'r] (sb, &ti.type_name);
        sb.append " {\n";
        ()
      }
    }
    let nm: i64 = ti.methods.size ();
    let j: i64 = 0;
    for j < nm {
      let m: IrFunction 'm = ti.methods.get j;
      sb.append "  ";
      m.write_bpl (reg, sb, false);
      sb.append "\n";
      j <- j + 1;
    }
    sb.append "}";
    ()
  }

  fn to_bpl_string(ti: &Self, with_pos: bool) -> stl::string {
    region tmp : Global {
      let sb: StringBuilder tmp = StringBuilder::mk tmp;
      ti.write_bpl (tmp, &sb, with_pos);
      sb.to_string ()
    }
  }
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

  fn write_bpl ['r: Region](f: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
    sb.append "file \"";
    sb.append (f.filename.value.view ());
    sb.append "\" (";
    let cs: stl::string = IrFile::case_string f;
    sb.append (cs.view ());
    sb.append ") {\n";
    let ni: i64 = f.file_imports.size ();
    if ni > 0 {
      sb.append "  imports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrImport = f.file_imports.get i;
        sb.append "    ";
        let ms: stl::string = imp.module_id.to_string with_pos;
        sb.append (ms.view ());
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "  }\n";
      ()
    }
    let nd: i64 = f.decls.size ();
    if nd > 0 {
      sb.append "  decls {\n";
      let i: i64 = 0;
      for i < nd {
        let d: IrDecl 'm = f.decls.get i;
        sb.append "    ";
        d.write_bpl (sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "  }\n";
      ()
    }
    let nti: i64 = f.trait_impls.size ();
    if nti > 0 {
      sb.append "  traitImpls {\n";
      let i: i64 = 0;
      for i < nti {
        let ti: IrTraitImpl 'm = f.trait_impls.get i;
        sb.append "    ";
        ti.write_bpl (reg, sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "  }\n";
      ()
    }
    let nf: i64 = f.functions.size ();
    if nf > 0 {
      sb.append "  functions {\n";
      let i: i64 = 0;
      for i < nf {
        let fn_: IrFunction 'm = f.functions.get i;
        sb.append "    ";
        fn_.write_bpl (reg, sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "  }\n";
      ()
    }
    sb.append "}\n";
    ()
  }

  fn to_bpl_string(f: &Self, with_pos: bool) -> stl::string {
    region tmp : Global {
      let sb: StringBuilder tmp = StringBuilder::mk tmp;
      f.write_bpl (tmp, &sb, with_pos);
      sb.to_string ()
    }
  }
}

impl ['m: Region] IrModule 'm {
  fn to_bpl_string(m: &Self, with_pos: bool) -> stl::string {
    region tmp : Global {
    let sb: StringBuilder tmp = StringBuilder::mk tmp;
    sb.append "module ";
    sb.append (m.module_id.name.view ());
    sb.append "\n";
    let ni: i64 = m.mod_imports.size ();
    if ni > 0 {
      sb.append "\nimports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrResolvedImport 'm = m.mod_imports.get i;
        sb.append "  ";
        sb.append (imp.module_id.name.view ());
        if !(imp.resolved_filename.value.empty ()) {
          sb.append " \"";
          sb.append (imp.resolved_filename.value.view ());
          sb.append "\"";
          ()
        }
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nim: i64 = m.mod_impls.size ();
    if nim > 0 {
      sb.append "\nimpls {\n";
      let i: i64 = 0;
      for i < nim {
        let im: IrImpl = m.mod_impls.get i;
        sb.append "  \"";
        sb.append (im.relative_filename.value.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nfl: i64 = m.mod_flags.size ();
    if nfl > 0 {
      sb.append "\nflags {\n";
      let i: i64 = 0;
      for i < nfl {
        let fl: stl::string = m.mod_flags.get i;
        sb.append "  \"";
        sb.append (fl.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nid: i64 = m.import_decls.size ();
    if nid > 0 {
      sb.append "\nimportDecls {\n";
      let i: i64 = 0;
      for i < nid {
        let d: IrDecl 'm = m.import_decls.get i;
        sb.append "  ";
        d.write_bpl (&sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nf: i64 = m.files.size ();
    let fi: i64 = 0;
    for fi < nf {
      let f: IrFile 'm = m.files.get fi;
      sb.append "\n";
      f.write_bpl (tmp, &sb, with_pos);
      fi <- fi + 1;
    }
    sb.to_string ()
    }
  }
}

impl ['m: Region] IrTypedModule 'm {
  fn to_bpl_string(m: &Self, with_pos: bool) -> stl::string {
    region tmp : Global {
    let sb: StringBuilder tmp = StringBuilder::mk tmp;
    sb.append "module ";
    sb.append (m.module_id.name.view ());
    sb.append "\n";
    let ni: i64 = m.mod_imports.size ();
    if ni > 0 {
      sb.append "\nimports {\n";
      let i: i64 = 0;
      for i < ni {
        let imp: IrResolvedImport 'm = m.mod_imports.get i;
        sb.append "  ";
        sb.append (imp.module_id.name.view ());
        sb.append " \"";
        sb.append (imp.resolved_filename.value.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nim: i64 = m.mod_impls.size ();
    if nim > 0 {
      sb.append "\nimpls {\n";
      let i: i64 = 0;
      for i < nim {
        let im: IrImpl = m.mod_impls.get i;
        sb.append "  \"";
        sb.append (im.relative_filename.value.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nfl: i64 = m.mod_flags.size ();
    if nfl > 0 {
      sb.append "\nflags {\n";
      let i: i64 = 0;
      for i < nfl {
        let fl: stl::string = m.mod_flags.get i;
        sb.append "  \"";
        sb.append (fl.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nid: i64 = m.import_decls.size ();
    if nid > 0 {
      sb.append "\nimportDecls {\n";
      let i: i64 = 0;
      for i < nid {
        let d: IrDecl 'm = m.import_decls.get i;
        sb.append "  ";
        d.write_bpl (&sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nffi: i64 = m.ffi_decls.size ();
    if nffi > 0 {
      sb.append "\nffiDecls {\n";
      let i: i64 = 0;
      for i < nffi {
        let d: IrDecl 'm = m.ffi_decls.get i;
        sb.append "  ";
        d.write_bpl (&sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nd: i64 = m.decls.size ();
    if nd > 0 {
      sb.append "\ndecls {\n";
      let i: i64 = 0;
      for i < nd {
        let d: IrDecl 'm = m.decls.get i;
        sb.append "  ";
        d.write_bpl (&sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nti: i64 = m.trait_impls.size ();
    if nti > 0 {
      sb.append "\ntraitImpls {\n";
      let i: i64 = 0;
      for i < nti {
        let ti: IrTraitImpl 'm = m.trait_impls.get i;
        sb.append "  ";
        ti.write_bpl (tmp, &sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nf: i64 = m.functions.size ();
    if nf > 0 {
      sb.append "\nfunctions {\n";
      let i: i64 = 0;
      for i < nf {
        let f: IrFunction 'm = m.functions.get i;
        sb.append "  ";
        f.write_bpl (tmp, &sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    sb.to_string ()
    }
  }
}

pub fn ir_clean_imports ['m: Region](reg: RegionHandle 'm, imps: Vec 'm IrImport) -> Vec 'm IrImport {
  let out: Vec 'm IrImport = Vec::mk ['m, IrImport] reg;
  region tmp : Global {
    let seen: Set tmp stl::string = Set::mk [tmp, stl::string] tmp;
    let n: i64 = imps.size ();
    let i: i64 = 0;
    for i < n {
      let imp: IrImport = imps.get i;
      let norm: stl::string = imp.module_id.to_filename ();
      if !(seen.contains &norm) {
        seen.insert norm;
        out.push imp;
        ()
      }
      i <- i + 1;
    }
    ()
  };
  out
}

pub fn ir_clean_decls ['m: Region](reg: RegionHandle 'm, decls: Vec 'm (IrDecl 'm)) -> Vec 'm (IrDecl 'm) {
  let out: Vec 'm (IrDecl 'm) = Vec::mk ['m, IrDecl 'm] reg;
  region tmp : Global {
    let seen: Set tmp stl::string = Set::mk [tmp, stl::string] tmp;
    let n: i64 = decls.size ();
    let i: i64 = 0;
    for i < n {
      let d: IrDecl 'm = decls.get i;
      let key: stl::string = d.id ();
      if !(seen.contains &key) {
        seen.insert key;
        out.push d;
        ()
      }
      i <- i + 1;
    }
    ()
  };
  out
}

pub fn ir_clean_trait_impls ['m: Region](reg: RegionHandle 'm, trait_impls: Vec 'm (IrTraitImpl 'm)) -> Vec 'm (IrTraitImpl 'm) {
  let out: Vec 'm (IrTraitImpl 'm) = Vec::mk ['m, IrTraitImpl 'm] reg;
  region tmp : Global {
    let seen: Set tmp stl::string = Set::mk [tmp, stl::string] tmp;
    let n: i64 = trait_impls.size ();
    let i: i64 = 0;
    for i < n {
      let ti: IrTraitImpl 'm = trait_impls.get i;
      let key: stl::string = ti.to_bpl_string false;
      if !(seen.contains &key) {
        seen.insert key;
        out.push ti;
        ()
      }
      i <- i + 1;
    }
    ()
  };
  out
}
