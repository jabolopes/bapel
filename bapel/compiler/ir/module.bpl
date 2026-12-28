implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
}

pub type IrFileCase = variant {
  file_base (),
  file_impl ()
}

scope ['m: Region] {
  pub type IrImport = struct {
    module_id: ModuleID 'm,
    pos: Pos 'm
  }

  pub type IrImpl = struct {
    relative_filename: Filename 'm,
    pos: Pos 'm
  }

  pub type IrResolvedImport = struct {
    module_id: ModuleID 'm,
    resolved_filename: Filename 'm,
    deps: Vec 'm (ModuleID 'm)
  }

  pub type IrFile = struct {
    case_val: IrFileCase,
    filename: Filename 'm,
    file_imports: Vec 'm (IrImport 'm),
    decls: Vec 'm (IrDecl 'm),
    trait_impls: Vec 'm (IrTraitImpl 'm),
    functions: Vec 'm (IrFunction 'm)
  }

  pub type IrModule = struct {
    module_id: ModuleID 'm,
    mod_imports: Vec 'm (IrResolvedImport 'm),
    mod_impls: Vec 'm (IrImpl 'm),
    mod_flags: Vec 'm (String 'm),
    import_decls: Vec 'm (IrDecl 'm),
    decls: Vec 'm (IrDecl 'm),
    trait_impls: Vec 'm (IrTraitImpl 'm),
    functions: Vec 'm (IrFunction 'm)
  }

  pub type IrTypedModule = struct {
    module_id: ModuleID 'm,
    mod_imports: Vec 'm (IrResolvedImport 'm),
    mod_impls: Vec 'm (IrImpl 'm),
    mod_flags: Vec 'm (String 'm),
    import_decls: Vec 'm (IrDecl 'm),
    decls: Vec 'm (IrDecl 'm),
    trait_impls: Vec 'm (IrTraitImpl 'm),
    functions: Vec 'm (IrFunction 'm)
  }

  impl IrImport 'm {
    fn new_import(id: ModuleID 'm) -> IrImport 'm {
      let p = id.pos;
      struct IrImport { module_id = id, pos = p }
    }
  }

  impl IrImpl 'm {
    fn new_impl(filename: Filename 'm) -> IrImpl 'm {
      let p = filename.pos;
      struct IrImpl { relative_filename = filename, pos = p }
    }
  }

  impl IrFile 'm {
    fn case_string(f: &Self) -> String Static {
      match f.case_val {
        file_base _ => "base",
        file_impl _ => "impl"
      }
    }

    fn write_bpl ['r: Region](f: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
      sb.append "file \"";
      sb.append f.filename.value;
      sb.append "\" (";
      sb.append (f.case_string ());
      sb.append ") {\n";
      let ni = f.file_imports.size ();
      if ni > 0 {
        sb.append "  imports {\n";
        for imp in f.file_imports {
          sb.append "    ";
          sb.append (imp.module_id.to_string (reg, with_pos));
          sb.append "\n";
        }
        sb.append "  }\n";
        ()
      }
      let nd = f.decls.size ();
      if nd > 0 {
        sb.append "  decls {\n";
        for d in f.decls {
          sb.append "    ";
          d.write_bpl (sb, with_pos);
          sb.append "\n";
        }
        sb.append "  }\n";
        ()
      }
      let nti = f.trait_impls.size ();
      if nti > 0 {
        sb.append "  traitImpls {\n";
        for ti in f.trait_impls {
          sb.append "    ";
          ti.write_bpl (reg, sb, with_pos);
          sb.append "\n";
        }
        sb.append "  }\n";
        ()
      }
      let nf = f.functions.size ();
      if nf > 0 {
        sb.append "  functions {\n";
        for fn_ in f.functions {
          sb.append "    ";
          fn_.write_bpl (reg, sb, with_pos);
          sb.append "\n";
        }
        sb.append "  }\n";
        ()
      }
      sb.append "}\n";
      ()
    }

  }

  impl IrModule 'm {
    fn to_bpl_string ['r: Region](m: &Self, tmp: RegionHandle 'r, with_pos: bool) -> String 'r {
      let sb = StringBuilder.mk tmp;
      sb.append "module ";
      sb.append m.module_id.name;
      sb.append "\n";
      let ni = m.mod_imports.size ();
      if ni > 0 {
        sb.append "\nimports {\n";
        for imp in m.mod_imports {
          sb.append "  ";
          sb.append imp.module_id.name;
          if !(imp.resolved_filename.value.empty ()) {
            sb.append " \"";
            sb.append imp.resolved_filename.value;
            sb.append "\"";
            ()
          }
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      let nim = m.mod_impls.size ();
      if nim > 0 {
        sb.append "\nimpls {\n";
        for im in m.mod_impls {
          sb.append "  \"";
          sb.append im.relative_filename.value;
          sb.append "\"\n";
        }
        sb.append "}\n";
        ()
      }
      let nfl = m.mod_flags.size ();
      if nfl > 0 {
        sb.append "\nflags {\n";
        for fl in m.mod_flags {
          sb.append "  \"";
          sb.append fl;
          sb.append "\"\n";
        }
        sb.append "}\n";
        ()
      }
      let nid = m.import_decls.size ();
      if nid > 0 {
        sb.append "\nimportDecls {\n";
        for d in m.import_decls {
          sb.append "  ";
          d.write_bpl (&sb, with_pos);
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      let nd = m.decls.size ();
      if nd > 0 {
        sb.append "\ndecls {\n";
        for d in m.decls {
          sb.append "  ";
          d.write_bpl (&sb, with_pos);
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      let nti = m.trait_impls.size ();
      if nti > 0 {
        sb.append "\ntraitImpls {\n";
        for ti in m.trait_impls {
          sb.append "  ";
          ti.write_bpl (tmp, &sb, with_pos);
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      let nf = m.functions.size ();
      if nf > 0 {
        sb.append "\nfunctions {\n";
        for f in m.functions {
          sb.append "  ";
          f.write_bpl (tmp, &sb, with_pos);
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      sb.freeze ()
    }
  }

  impl IrTypedModule 'm {
    fn to_bpl_string ['r: Region](m: &Self, tmp: RegionHandle 'r, with_pos: bool) -> String 'r {
      let sb = StringBuilder.mk tmp;
      sb.append "module ";
      sb.append m.module_id.name;
      sb.append "\n";
      let ni = m.mod_imports.size ();
      if ni > 0 {
        sb.append "\nimports {\n";
        for imp in m.mod_imports {
          sb.append "  ";
          sb.append imp.module_id.name;
          sb.append " \"";
          sb.append imp.resolved_filename.value;
          sb.append "\"\n";
        }
        sb.append "}\n";
        ()
      }
      let nim = m.mod_impls.size ();
      if nim > 0 {
        sb.append "\nimpls {\n";
        for im in m.mod_impls {
          sb.append "  \"";
          sb.append im.relative_filename.value;
          sb.append "\"\n";
        }
        sb.append "}\n";
        ()
      }
      let nfl = m.mod_flags.size ();
      if nfl > 0 {
        sb.append "\nflags {\n";
        for fl in m.mod_flags {
          sb.append "  \"";
          sb.append fl;
          sb.append "\"\n";
        }
        sb.append "}\n";
        ()
      }
      let nid = m.import_decls.size ();
      if nid > 0 {
        sb.append "\nimportDecls {\n";
        for d in m.import_decls {
          sb.append "  ";
          d.write_bpl (&sb, with_pos);
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      let nd = m.decls.size ();
      if nd > 0 {
        sb.append "\ndecls {\n";
        for d in m.decls {
          sb.append "  ";
          d.write_bpl (&sb, with_pos);
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      let nti = m.trait_impls.size ();
      if nti > 0 {
        sb.append "\ntraitImpls {\n";
        for ti in m.trait_impls {
          sb.append "  ";
          ti.write_bpl (tmp, &sb, with_pos);
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      let nf = m.functions.size ();
      if nf > 0 {
        sb.append "\nfunctions {\n";
        for f in m.functions {
          sb.append "  ";
          f.write_bpl (tmp, &sb, with_pos);
          sb.append "\n";
        }
        sb.append "}\n";
        ()
      }
      sb.freeze ()
    }
  }

  impl Formatter for (IrModule 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      region tmp : Global {
        w.write_str (self.to_bpl_string (tmp, spec == "pos"));
      }
    }
  }

  impl Formatter for (IrTypedModule 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      region tmp : Global {
        w.write_str (self.to_bpl_string (tmp, spec == "pos"));
      }
    }
  }
}
