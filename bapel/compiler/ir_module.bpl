implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.region
}

pub type IrImport ['m: Region] = struct {
  module_id: ModuleID 'm,
  pos: Pos 'm
}

pub type IrImpl ['m: Region] = struct {
  relative_filename: Filename 'm,
  pos: Pos 'm
}

pub type IrFileCase = variant {
  file_base (),
  file_impl (),
  file_ffi ()
}

pub type IrResolvedImport ['m: Region] = struct {
  module_id: ModuleID 'm,
  resolved_filename: Filename 'm,
  deps: Vec 'm (ModuleID 'm)
}

pub type ParsedFile ['m: Region] = struct {
  module_id: ModuleID 'm,
  file_imports: Vec 'm (ModuleID 'm),
  file_impls: Vec 'm (Filename 'm),
  file_flags: Vec 'm (Filename 'm),
  decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (IrFunction 'm)
}

pub type IrFile ['m: Region] = struct {
  case_val: IrFileCase,
  filename: Filename 'm,
  file_imports: Vec 'm (IrImport 'm),
  decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (IrFunction 'm)
}

pub type IrModule ['m: Region] = struct {
  module_id: ModuleID 'm,
  mod_imports: Vec 'm (IrResolvedImport 'm),
  mod_impls: Vec 'm (IrImpl 'm),
  mod_flags: Vec 'm (String 'm),
  import_decls: Vec 'm (IrDecl 'm),
  ffi_decls: Vec 'm (IrDecl 'm),
  decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (IrFunction 'm)
}

pub type IrTypedModule ['m: Region] = struct {
  module_id: ModuleID 'm,
  mod_imports: Vec 'm (IrResolvedImport 'm),
  mod_impls: Vec 'm (IrImpl 'm),
  mod_flags: Vec 'm (String 'm),
  import_decls: Vec 'm (IrDecl 'm),
  ffi_decls: Vec 'm (IrDecl 'm),
  decls: Vec 'm (IrDecl 'm),
  trait_impls: Vec 'm (IrTraitImpl 'm),
  functions: Vec 'm (IrFunction 'm)
}

impl ['m: Region] IrImport 'm {
  fn new_import(id: ModuleID 'm) -> IrImport 'm {
    let p = id.pos;
    struct { module_id = id, pos = p }
  }
}

impl ['m: Region] IrImpl 'm {
  fn new_impl(filename: Filename 'm) -> IrImpl 'm {
    let p = filename.pos;
    struct { relative_filename = filename, pos = p }
  }
}

impl ['m: Region] IrFile 'm {
  fn case_string(f: &Self) -> String Static {
    match f.case_val {
      file_base _ => "base",
      file_impl _ => "impl",
      file_ffi _ => "ffi"
    }
  }

  fn write_bpl ['r: Region](f: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
    sb.append "file \"";
    sb.append f.filename.value;
    sb.append "\" (";
    let cs = IrFile::case_string f;
    sb.append cs;
    sb.append ") {\n";
    let ni = f.file_imports.size ();
    if ni > 0 {
      sb.append "  imports {\n";
      let i = 0;
      for i < ni {
        let imp = f.file_imports.get i;
        sb.append "    ";
        let ms = imp.module_id.to_string (reg, with_pos);
        sb.append ms;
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

}

impl ['m: Region] IrModule 'm {
  fn to_bpl_string ['r: Region](m: &Self, tmp: RegionHandle 'r, with_pos: bool) -> String 'r {
    let sb = StringBuilder::mk tmp;
    sb.append "module ";
    sb.append m.module_id.name;
    sb.append "\n";
    let ni = m.mod_imports.size ();
    if ni > 0 {
      sb.append "\nimports {\n";
      let i = 0;
      for i < ni {
        let imp = m.mod_imports.get i;
        sb.append "  ";
        sb.append imp.module_id.name;
        if !(imp.resolved_filename.value.empty ()) {
          sb.append " \"";
          sb.append imp.resolved_filename.value;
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
        sb.append im.relative_filename.value;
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
        sb.append fl;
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
    sb.freeze ()
  }
}

impl ['m: Region] IrTypedModule 'm {
  fn to_bpl_string ['r: Region](m: &Self, tmp: RegionHandle 'r, with_pos: bool) -> String 'r {
    let sb = StringBuilder::mk tmp;
    sb.append "module ";
    sb.append m.module_id.name;
    sb.append "\n";
    let ni = m.mod_imports.size ();
    if ni > 0 {
      sb.append "\nimports {\n";
      let i = 0;
      for i < ni {
        let imp = m.mod_imports.get i;
        sb.append "  ";
        sb.append imp.module_id.name;
        sb.append " \"";
        sb.append imp.resolved_filename.value;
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
        sb.append im.relative_filename.value;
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
        sb.append fl;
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
    sb.freeze ()
  }
}
