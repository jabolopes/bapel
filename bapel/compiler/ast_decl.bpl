implements bapel.compiler.ast

imports {
  bapel.core
  bapel.region
  bapel.stl
  bapel.compiler.ir
}

pub type AstSignature ['m: Region] = struct {
  id: String 'm,
  args: Vec 'm (FunctionArg 'm),
  ret_type: IrType 'm,
  pos: Pos 'm
}

pub type AstFunction ['m: Region] = struct {
  export_flag: bool,
  id: String 'm,
  type_params: Vec 'm (TypeParam 'm (IrType 'm)),
  args: Vec 'm (FunctionArg 'm),
  ret_type: IrType 'm,
  body: AstExpr 'm,
  pos: Pos 'm
}

pub type AstTrait ['m: Region] = struct {
  export_flag: bool,
  id: String 'm,
  type_params: Vec 'm (TypeParam 'm (IrType 'm)),
  methods: Vec 'm (AstSignature 'm),
  pos: Pos 'm
}

pub type AstImpl ['m: Region] = struct {
  case_val: ImplCase,
  type_params: Vec 'm (TypeParam 'm (IrType 'm)),
  trait_type: IrType 'm,
  type_name: IrType 'm,
  methods: Vec 'm (AstFunction 'm),
  pos: Pos 'm
}

pub type AstSource ['m: Region] = variant {
  ast_decl_source IrDecl 'm,
  ast_fn_source AstFunction 'm,
  ast_trait_source AstTrait 'm,
  ast_impl_source AstImpl 'm
}

pub type AstSourceFileCase = variant {
  ast_base_file (),
  ast_impl_file ()
}

pub type AstSourceFile ['m: Region] = struct {
  case_val: AstSourceFileCase,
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

impl ['m: Region] AstFunction 'm {
  fn write_bpl ['r: Region](self: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
    if with_pos {
      let ps = self.pos.to_string reg;
      sb.append ps;
      sb.append " ";
      ()
    }
    if self.export_flag { sb.append "pub "; () }
    sb.append "fn ";
    sb.append (self.id.view ());
    let tpn = self.type_params.size ();
    if tpn > 0 {
      sb.append " [";
      let ti = 0;
      for ti < tpn {
        if ti > 0 { sb.append ", "; () }
        let tp = self.type_params.get ti;
        sb.append "'";
        sb.append (tp.var.view ());
        let bn = tp.bounds.size ();
        if bn > 0 {
          sb.append ": ";
          let bi = 0;
          for bi < bn {
            if bi > 0 { sb.append " + "; () }
            let b = tp.bounds.get bi;
            ir_type_write ['m, 'r] (sb, &b);
            bi <- bi + 1;
          }
        }
        ti <- ti + 1;
      }
      sb.append "]";
      ()
    }
    sb.append "(";
    let an = self.args.size ();
    let ai = 0;
    for ai < an {
      if ai > 0 { sb.append ", "; () }
      let a = self.args.get ai;
      sb.append (a.id.view ());
      sb.append ": ";
      ir_type_write ['m, 'r] (sb, &(a.typ));
      ai <- ai + 1;
    }
    sb.append ") -> ";
    ir_type_write ['m, 'r] (sb, &(self.ret_type));
    sb.append " ";
    self.body.write_bpl (reg, sb);
  }
}

impl ['m: Region] AstSourceFile 'm {
  fn to_string ['r: Region](self: &Self, tmp: RegionHandle 'r, with_pos: bool) -> String 'r {
      let sb = StringBuilder::mk tmp;
      match self.case_val {
        ast_base_file _ => { sb.append "module "; () },
        ast_impl_file _ => { sb.append "implements "; () }
      }
      let mids = self.module_id.to_string (tmp, with_pos);
      sb.append (mids.view ());
      sb.append "\n";

      let imn = self.file_imports.size ();
      if imn > 0 {
        sb.append "\n";
        if with_pos {
          let ps = self.imports_pos.to_string tmp;
          sb.append (ps.view ());
          sb.append "\n";
          ()
        }
        sb.append "imports {\n";
        let i = 0;
        for i < imn {
          let id = self.file_imports.get i;
          let ids = id.to_string (tmp, with_pos);
          sb.append "  ";
          sb.append (ids.view ());
          sb.append "\n";
          i <- i + 1;
        }
        sb.append "}\n";
        ()
      }

      let inn = self.file_impls.size ();
      if inn > 0 {
        sb.append "\n";
        if with_pos {
          let ps = self.impls_pos.to_string tmp;
          sb.append (ps.view ());
          sb.append "\n";
          ()
        }
        sb.append "impls {\n";
        let i = 0;
        for i < inn {
          let fn_v = self.file_impls.get i;
          let fns = fn_v.to_string (tmp, with_pos);
          sb.append "  ";
          sb.append (fns.view ());
          sb.append "\n";
          i <- i + 1;
        }
        sb.append "}\n";
        ()
      }

      let fln = self.file_flags.size ();
      if fln > 0 {
        sb.append "\n";
        if with_pos {
          let ps = self.flags_pos.to_string tmp;
          sb.append (ps.view ());
          sb.append "\n";
          ()
        }
        sb.append "flags {\n";
        let i = 0;
        for i < fln {
          let fl_v = self.file_flags.get i;
          let fls = fl_v.to_string (tmp, with_pos);
          sb.append "  ";
          sb.append (fls.view ());
          sb.append "\n";
          i <- i + 1;
        }
        sb.append "}\n";
        ()
      }

      let bn = self.body.size ();
      let bi = 0;
      for bi < bn {
        sb.append "\n";
        let s = self.body.get bi;
        match s {
          ast_decl_source d => {
            let ds = d.to_bpl_string (tmp, with_pos);
            sb.append (ds.view ());
            ()
          },
          ast_fn_source f => {
            f.write_bpl (tmp, &sb, with_pos);
          },
          ast_trait_source tr => {
            if with_pos {
              let ps = tr.pos.to_string tmp;
              sb.append ps;
              sb.append " ";
              ()
            }
            if tr.export_flag { sb.append "pub "; () }
            sb.append "trait ";
            sb.append (tr.id.view ());
            let tpn = tr.type_params.size ();
            if tpn > 0 {
              sb.append " [";
              let ti = 0;
              for ti < tpn {
                if ti > 0 { sb.append ", "; () }
                let tp = tr.type_params.get ti;
                sb.append "'";
                sb.append (tp.var.view ());
                ti <- ti + 1;
              }
              sb.append "]";
              ()
            }
            sb.append " {\n";
            let mn = tr.methods.size ();
            let mi = 0;
            for mi < mn {
              let m = tr.methods.get mi;
              sb.append "  ";
              if with_pos {
                let ps = m.pos.to_string tmp;
                sb.append ps;
                sb.append " ";
                ()
              }
              sb.append "fn ";
              sb.append (m.id.view ());
              sb.append "(";
              let an = m.args.size ();
              let ai = 0;
              for ai < an {
                if ai > 0 { sb.append ", "; () }
                let a = m.args.get ai;
                sb.append (a.id.view ());
                sb.append ": ";
                ir_type_write ['m, 'r] (&sb, &(a.typ));
                ai <- ai + 1;
              }
              sb.append ") -> ";
              ir_type_write ['m, 'r] (&sb, &(m.ret_type));
              sb.append "\n";
              mi <- mi + 1;
            }
            sb.append "}";
            ()
          },
          ast_impl_source im => {
            if with_pos {
              let ps = im.pos.to_string tmp;
              sb.append ps;
              sb.append " ";
              ()
            }
            sb.append "impl";
            let tpn = im.type_params.size ();
            if tpn > 0 {
              sb.append " [";
              let ti = 0;
              for ti < tpn {
                if ti > 0 { sb.append ", "; () }
                let tp = im.type_params.get ti;
                sb.append "'";
                sb.append (tp.var.view ());
                ti <- ti + 1;
              }
              sb.append "]";
              ()
            }
            sb.append " ";
            match im.case_val {
              trait_impl _ => {
                ir_type_write ['m, 'r] (&sb, &(im.trait_type));
                sb.append " for ";
                ()
              },
              inherent_impl _ => ()
            }
            ir_type_write ['m, 'r] (&sb, &(im.type_name));
            sb.append " {\n";
            let mn = im.methods.size ();
            let mi = 0;
            for mi < mn {
              let m = im.methods.get mi;
              sb.append "  ";
              m.write_bpl (tmp, &sb, with_pos);
              sb.append "\n";
              mi <- mi + 1;
            }
            sb.append "}";
            ()
          }
        }
        sb.append "\n";
        bi <- bi + 1;
      }
      sb.freeze ()
  }

  fn validate(self: &Self, reg: RegionHandle 'm) -> Optional (String 'm) {
    let is_impl = match self.case_val { ast_impl_file _ => true, _ => false };
    if is_impl && self.file_impls.size () > 0 {
      let sb = StringBuilder::mk reg;
      sb.append "implementation file \"";
      sb.append (self.module_id.name.view ());
      sb.append "\" has an 'impls' section. The 'impls' section can only be used in base files";
      return Optional::make_optional (sb.freeze ());
    }
    region tmp : Global {
      let seen = Set::mk [tmp, String tmp] tmp;
      let n = self.file_impls.size ();
      let i = 0;
      for i < n {
        let f = self.file_impls.get i;
        let k = String::from_view (tmp, f.value.view ());
        if seen.contains (&k) {
          let sb = StringBuilder::mk reg;
          sb.append "file \"";
          sb.append (self.module_id.name.view ());
          sb.append "\" has an 'impls' section that contains duplicated implementation files";
          return Optional::make_optional (sb.freeze ());
        }
        seen.insert k;
        i <- i + 1;
      }
      Optional::none ()
    }
  }
}
