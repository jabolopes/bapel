implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
  bapel.stl
}

pub type IrImport = struct {
  module_id: ModuleID,
  pos: Pos
}

pub type IrImpl = struct {
  relative_filename: Filename,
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

pub type ParsedFile ['m: Region] = struct {
  module_id: ModuleID,
  file_imports: Vec 'm ModuleID,
  file_impls: Vec 'm Filename,
  file_flags: Vec 'm Filename,
  decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (IrFunction 'm)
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
  mod_flags: Vec 'm (String 'm),
  import_decls: Vec 'm (IrDecl 'm),
  files: Vec 'm (IrFile 'm)
}

pub type IrTypedModule ['m: Region] = struct {
  module_id: ModuleID,
  mod_imports: Vec 'm (IrResolvedImport 'm),
  mod_impls: Vec 'm IrImpl,
  mod_flags: Vec 'm (String 'm),
  import_decls: Vec 'm (IrDecl 'm),
  ffi_decls: Vec 'm (IrDecl 'm),
  decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (IrFunction 'm)
}

impl IrImport {
  fn new_import(id: ModuleID) -> IrImport {
    let p = id.pos;
    struct { module_id = id, pos = p }
  }
}

impl IrImpl {
  fn new_impl(filename: Filename) -> IrImpl {
    let p = filename.pos;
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
    let cs = IrFile::case_string f;
    sb.append (cs.view ());
    sb.append ") {\n";
    let ni = f.file_imports.size ();
    if ni > 0 {
      sb.append "  imports {\n";
      let i = 0;
      for i < ni {
        let imp = f.file_imports.get i;
        sb.append "    ";
        let ms = imp.module_id.to_string with_pos;
        sb.append (ms.view ());
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "  }\n";
      ()
    }
    let nd = f.decls.size ();
    if nd > 0 {
      sb.append "  decls {\n";
      let i = 0;
      for i < nd {
        let d = f.decls.get i;
        sb.append "    ";
        d.write_bpl (sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "  }\n";
      ()
    }
    let nti = f.trait_impls.size ();
    if nti > 0 {
      sb.append "  traitImpls {\n";
      let i = 0;
      for i < nti {
        let ti = f.trait_impls.get i;
        sb.append "    ";
        ti.write_bpl (reg, sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "  }\n";
      ()
    }
    let nf = f.functions.size ();
    if nf > 0 {
      sb.append "  functions {\n";
      let i = 0;
      for i < nf {
        let fn_ = f.functions.get i;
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
      let sb = StringBuilder::mk tmp;
      f.write_bpl (tmp, &sb, with_pos);
      sb.to_string ()
    }
  }
}

impl ['m: Region] IrModule 'm {
  fn to_bpl_string(m: &Self, with_pos: bool) -> stl::string {
    region tmp : Global {
    let sb = StringBuilder::mk tmp;
    sb.append "module ";
    sb.append (m.module_id.name.view ());
    sb.append "\n";
    let ni = m.mod_imports.size ();
    if ni > 0 {
      sb.append "\nimports {\n";
      let i = 0;
      for i < ni {
        let imp = m.mod_imports.get i;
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
    let nim = m.mod_impls.size ();
    if nim > 0 {
      sb.append "\nimpls {\n";
      let i = 0;
      for i < nim {
        let im = m.mod_impls.get i;
        sb.append "  \"";
        sb.append (im.relative_filename.value.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nfl = m.mod_flags.size ();
    if nfl > 0 {
      sb.append "\nflags {\n";
      let i = 0;
      for i < nfl {
        let fl = m.mod_flags.get i;
        sb.append "  \"";
        sb.append (fl.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nid = m.import_decls.size ();
    if nid > 0 {
      sb.append "\nimportDecls {\n";
      let i = 0;
      for i < nid {
        let d = m.import_decls.get i;
        sb.append "  ";
        d.write_bpl (&sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nf = m.files.size ();
    let fi = 0;
    for fi < nf {
      let f = m.files.get fi;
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
    let sb = StringBuilder::mk tmp;
    sb.append "module ";
    sb.append (m.module_id.name.view ());
    sb.append "\n";
    let ni = m.mod_imports.size ();
    if ni > 0 {
      sb.append "\nimports {\n";
      let i = 0;
      for i < ni {
        let imp = m.mod_imports.get i;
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
    let nim = m.mod_impls.size ();
    if nim > 0 {
      sb.append "\nimpls {\n";
      let i = 0;
      for i < nim {
        let im = m.mod_impls.get i;
        sb.append "  \"";
        sb.append (im.relative_filename.value.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nfl = m.mod_flags.size ();
    if nfl > 0 {
      sb.append "\nflags {\n";
      let i = 0;
      for i < nfl {
        let fl = m.mod_flags.get i;
        sb.append "  \"";
        sb.append (fl.view ());
        sb.append "\"\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nid = m.import_decls.size ();
    if nid > 0 {
      sb.append "\nimportDecls {\n";
      let i = 0;
      for i < nid {
        let d = m.import_decls.get i;
        sb.append "  ";
        d.write_bpl (&sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nffi = m.ffi_decls.size ();
    if nffi > 0 {
      sb.append "\nffiDecls {\n";
      let i = 0;
      for i < nffi {
        let d = m.ffi_decls.get i;
        sb.append "  ";
        d.write_bpl (&sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nd = m.decls.size ();
    if nd > 0 {
      sb.append "\ndecls {\n";
      let i = 0;
      for i < nd {
        let d = m.decls.get i;
        sb.append "  ";
        d.write_bpl (&sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nti = m.trait_impls.size ();
    if nti > 0 {
      sb.append "\ntraitImpls {\n";
      let i = 0;
      for i < nti {
        let ti = m.trait_impls.get i;
        sb.append "  ";
        ti.write_bpl (tmp, &sb, with_pos);
        sb.append "\n";
        i <- i + 1;
      }
      sb.append "}\n";
      ()
    }
    let nf = m.functions.size ();
    if nf > 0 {
      sb.append "\nfunctions {\n";
      let i = 0;
      for i < nf {
        let f = m.functions.get i;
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
