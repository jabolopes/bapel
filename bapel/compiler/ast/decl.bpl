implements bapel.compiler.ast

imports {
  bapel.collections
  bapel.compiler.ir
  bapel.core
  bapel.format
  bapel.region
}

pub type AstSourceFileCase = variant {
  ast_base_file (),
  ast_impl_file ()
}

scope ['m: Region] {
  pub type AstSignature = struct {
    id: String 'm,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    args: Vec 'm (FunctionArg 'm),
    ret_type: IrType 'm,
    pos: Pos 'm
  }

  pub type AstFunction = struct {
    export_flag: bool,
    id: String 'm,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    args: Vec 'm (FunctionArg 'm),
    ret_type: IrType 'm,
    body: AstExpr 'm,
    pos: Pos 'm
  }

  pub type AstTrait = struct {
    export_flag: bool,
    is_extern: bool,
    id: String 'm,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    methods: Vec 'm (AstSignature 'm),
    pos: Pos 'm
  }

  pub type AstImpl = struct {
    case_val: ImplCase,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    trait_type: IrType 'm,
    type_name: IrType 'm,
    methods: Vec 'm (AstFunction 'm),
    is_extern: bool,
    pos: Pos 'm
  }

  pub type AstSource = variant {
    ast_decl_source IrDecl 'm,
    ast_fn_source AstFunction 'm,
    ast_trait_source AstTrait 'm,
    ast_impl_source AstImpl 'm
  }

  pub type AstSourceFile = struct {
    case_val: AstSourceFileCase,
    is_pub: bool,
    module_id: ModuleID 'm,
    filename: Filename 'm,
    file_imports: Vec 'm (ModuleID 'm),
    imports_pos: Pos 'm,
    file_impls: Vec 'm (Filename 'm),
    impls_pos: Pos 'm,
    file_flags: Vec 'm (Filename 'm),
    flags_pos: Pos 'm,
    body: Vec 'm (AstSource 'm)
  }

  pub type AstFile = struct {
    case_val: IrFileCase,
    filename: Filename 'm,
    file_imports: Vec 'm (IrImport 'm),
    decls: Vec 'm (IrDecl 'm),
    raw_decls: Vec 'm (IrDecl 'm),
    trait_impls: Vec 'm (AstImpl 'm),
    synth_trait_impls: Vec 'm (IrTraitImpl 'm),
    functions: Vec 'm (AstFunction 'm)
  }

  pub type CompAstFile = struct {
    module_id: ModuleID 'm,
    mod_impls: Vec 'm (IrImpl 'm),
    mod_flags: Vec 'm (String 'm),
    file: AstFile 'm
  }

  pub type AstModule = struct {
    module_id: ModuleID 'm,
    mod_imports: Vec 'm (IrResolvedImport 'm),
    mod_impls: Vec 'm (IrImpl 'm),
    mod_flags: Vec 'm (String 'm),
    import_decls: Vec 'm (IrDecl 'm),
    files: Vec 'm (AstFile 'm)
  }

  impl AstFunction 'm {
    fn write_bpl ['r: Region](self: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
      if with_pos {
        let ps = self.pos.to_string reg;
        sb.append ps;
        sb.append " ";
      }
      if self.export_flag { sb.append "pub "; () }
      sb.append "fn ";
      sb.append self.id;
      let tpn = self.type_params.size ();
      if tpn > 0 {
        sb.append " [";
        for ti in Range.mk (0, tpn) {
          if ti > 0 { sb.append ", "; () }
          let tp = self.type_params.get ti;
          sb.append "'";
          sb.append tp.var;
          let bn = tp.bounds.size ();
          if bn > 0 {
            sb.append ": ";
            for bi in Range.mk (0, bn) {
              if bi > 0 { sb.append " + "; () }
              let b = tp.bounds.get bi;
              b.format (sb, "");
            }
          }
        }
        sb.append "]";
      }
      sb.append "(";
      let an = self.args.size ();
      for ai in Range.mk (0, an) {
        if ai > 0 { sb.append ", "; () }
        let a = self.args.get ai;
        format (sb, "{a.id}: {a.typ}");
      }
      format (sb, ") -> {self.ret_type} ");
      self.body.write_bpl (reg, sb);
    }
  }

  impl AstSourceFile 'm {
    fn to_string ['r: Region](self: &Self, tmp: RegionHandle 'r, with_pos: bool) -> String 'r {
        let sb = StringBuilder.mk tmp;
        match self.case_val {
          ast_base_file _ => { sb.append "module "; () },
          ast_impl_file _ => { sb.append "implements "; () }
        }
        let mids = self.module_id.to_string (tmp, with_pos);
        sb.append mids;
        sb.append "\n";

        let imn = self.file_imports.size ();
        if imn > 0 {
          sb.append "\n";
          if with_pos {
            let ps = self.imports_pos.to_string tmp;
            sb.append ps;
            sb.append "\n";
          }
          sb.append "imports {\n";
          for id in self.file_imports {
            let ids = id.to_string (tmp, with_pos);
            sb.append "  ";
            sb.append ids;
            sb.append "\n";
          }
          sb.append "}\n";
        }

        let inn = self.file_impls.size ();
        if inn > 0 {
          sb.append "\n";
          if with_pos {
            let ps = self.impls_pos.to_string tmp;
            sb.append ps;
            sb.append "\n";
          }
          sb.append "impls {\n";
          for fn_v in self.file_impls {
            let fns = fn_v.to_string (tmp, with_pos);
            sb.append "  ";
            sb.append fns;
            sb.append "\n";
          }
          sb.append "}\n";
        }

        let fln = self.file_flags.size ();
        if fln > 0 {
          sb.append "\n";
          if with_pos {
            let ps = self.flags_pos.to_string tmp;
            sb.append ps;
            sb.append "\n";
          }
          sb.append "flags {\n";
          for fl_v in self.file_flags {
            let fls = fl_v.to_string (tmp, with_pos);
            sb.append "  ";
            sb.append fls;
            sb.append "\n";
          }
          sb.append "}\n";
        }

        for s in self.body {
          sb.append "\n";
          match s {
            ast_decl_source d => {
              let ds = d.to_bpl_string (tmp, with_pos);
              sb.append ds;
            },
            ast_fn_source f => {
              f.write_bpl (tmp, &sb, with_pos);
            },
            ast_trait_source tr => {
              if with_pos {
                let ps = tr.pos.to_string tmp;
                sb.append ps;
                sb.append " ";
              }
              if tr.export_flag { sb.append "pub "; () }
              sb.append "trait ";
              sb.append tr.id;
              let tpn = tr.type_params.size ();
              if tpn > 0 {
                sb.append " [";
                for ti in Range.mk (0, tpn) {
                  if ti > 0 { sb.append ", "; () }
                  let tp = tr.type_params.get ti;
                  sb.append "'";
                  sb.append tp.var;
                }
                sb.append "]";
              }
              sb.append " {\n";
              for m in tr.methods {
                sb.append "  ";
                if with_pos {
                  let ps = m.pos.to_string tmp;
                  sb.append ps;
                  sb.append " ";
                }
                sb.append "fn ";
                sb.append m.id;
                let mtn = m.type_params.size ();
                if mtn > 0 {
                  sb.append " [";
                  for mti in Range.mk (0, mtn) {
                    if mti > 0 { sb.append ", "; () }
                    let tp = m.type_params.get mti;
                    sb.append "'";
                    sb.append tp.var;
                  }
                  sb.append "]";
                }
                sb.append "(";
                let an = m.args.size ();
                for ai in Range.mk (0, an) {
                  if ai > 0 { sb.append ", "; () }
                  let a = m.args.get ai;
                  format (&sb, "{a.id}: {a.typ}");
                }
                format (&sb, ") -> {m.ret_type}\n");
              }
              sb.append "}";
            },
            ast_impl_source im => {
              if with_pos {
                let ps = im.pos.to_string tmp;
                sb.append ps;
                sb.append " ";
              }
              sb.append "impl";
              let tpn = im.type_params.size ();
              if tpn > 0 {
                sb.append " [";
                for ti in Range.mk (0, tpn) {
                  if ti > 0 { sb.append ", "; () }
                  let tp = im.type_params.get ti;
                  sb.append "'";
                  sb.append tp.var;
                }
                sb.append "]";
              }
              sb.append " ";
              if im.case_val is trait_impl {
                format (&sb, "{im.trait_type} for ");
              }
              im.type_name.format (&sb, "");
              sb.append " {\n";
              for m in im.methods {
                sb.append "  ";
                m.write_bpl (tmp, &sb, with_pos);
                sb.append "\n";
              }
              sb.append "}";
            }
          }
          sb.append "\n";
        }
        sb.freeze ()
    }

    fn validate(self: &Self, reg: RegionHandle 'm) -> Optional (String 'm) {
      if self.case_val is ast_impl_file && self.file_impls.size () > 0 {
        let sb = StringBuilder.mk reg;
        sb.append "implementation file \"";
        sb.append self.module_id.name;
        sb.append "\" has an 'impls' section. The 'impls' section can only be used in base files";
        return Optional.some (sb.freeze ());
      }
      region tmp : Global {
        let seen = Set.mk tmp;
        for f in self.file_impls {
          let k = f.value.clone_into tmp;
          if seen.contains &k {
            let sb = StringBuilder.mk reg;
            sb.append "file \"";
            sb.append self.module_id.name;
            sb.append "\" has an 'impls' section that contains duplicated implementation files";
            return Optional.some (sb.freeze ());
          }
          seen.insert k;
        }
        Optional.none ()
      }
    }

    fn format_ast ['r: Region](self: &Self, reg: RegionHandle 'r) -> String 'r {
      format_ast_source_file (reg, self)
    }
  }

  impl Formatter for (AstSourceFile 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      region tmp : Global {
        w.write_str (self.to_string (tmp, spec == "pos"));
      }
    }
  }
}
