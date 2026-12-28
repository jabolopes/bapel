implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
}

pub type ImplCase = variant {
  trait_impl (),
  inherent_impl ()
}

scope ['m: Region] {
  pub type IrFunction = struct {
    id: String 'm,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    args: Vec 'm (FunctionArg 'm),
    ret_type: IrType 'm,
    body: IrTerm 'm,
    export_flag: bool,
    pos: Pos 'm
  }

  pub type IrSignature = struct {
    id: String 'm,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    args: Vec 'm (FunctionArg 'm),
    ret_type: IrType 'm
  }

  pub type IrDeclData = variant {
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

  pub type IrDecl = struct {
    data: IrDeclData 'm,
    module_id: String 'm,
    export_flag: bool,
    is_extern: bool,
    pos: Pos 'm
  }

  pub type IrTraitImpl = struct {
    case_val: ImplCase,
    type_params: Vec 'm (TypeParam 'm (IrType 'm)),
    trait_type: IrType 'm,
    type_name: IrType 'm,
    methods: Vec 'm (IrFunction 'm),
    is_extern: bool,
    pos: Pos 'm
  }

  impl IrSignature 'm {
    fn write_bpl(sig: &Self, sb: &StringBuilder) -> () {
      sb.append "fn ";
      sb.append sig.id;
      let nt = sig.type_params.size ();
      if nt > 0 {
        sb.append " [";
        for i in Range.mk (0, nt) {
          if i > 0 { sb.append ", "; () }
          let tp = sig.type_params.get i;
          sb.append "'";
          sb.append tp.var;
        }
        sb.append "]";
        ()
      }
      sb.append "(";
      let na = sig.args.size ();
      for j in Range.mk (0, na) {
        if j > 0 { sb.append ", "; () }
        let a = sig.args.get j;
        a.write_str sb;
      }
      sb.append ") -> ";
      sig.ret_type.format (sb, "");
    }
  }

  impl IrDecl 'm {
    fn new_term(id: String 'm, typ: IrType 'm, export_flag: bool, pos: Pos 'm) -> IrDecl 'm {
      struct IrDecl {
        data = variant { (IrDeclData 'm) term_decl = struct IrDeclData.term_decl {
            id = id,
            typ = typ
          }
        },
        module_id = "",
        export_flag = export_flag,
        is_extern = false,
        pos = pos
      }
    }

    fn new_alias(id: String 'm, kind: IrKind 'm, typ: IrType 'm, export_flag: bool) -> IrDecl 'm {
      struct IrDecl {
        data = variant { (IrDeclData 'm) alias_decl = struct IrDeclData.alias_decl {
            id = id,
            kind = kind,
            typ = typ
          }
        },
        module_id = "",
        export_flag = export_flag,
        is_extern = false,
        pos = Pos.empty ()
      }
    }

    fn new_trait(id: String 'm, type_params: Vec 'm (TypeParam 'm (IrType 'm)), methods: Vec 'm (IrSignature 'm), export_flag: bool, pos: Pos 'm) -> IrDecl 'm {
      struct IrDecl {
        data = variant { (IrDeclData 'm) trait_decl = struct IrDeclData.trait_decl {
            id = id,
            type_params = type_params,
            methods = methods
          }
        },
        module_id = "",
        export_flag = export_flag,
        is_extern = false,
        pos = pos
      }
    }

    fn new_name(id: String 'm, kind: IrKind 'm, export_flag: bool) -> IrDecl 'm {
      struct IrDecl {
        data = variant { (IrDeclData 'm) name_decl = struct IrDeclData.name_decl {
            id = id,
            kind = kind
          }
        },
        module_id = "",
        export_flag = export_flag,
        is_extern = false,
        pos = Pos.empty ()
      }
    }

    fn new_impl(case_val: ImplCase, type_params: Vec 'm (TypeParam 'm (IrType 'm)), trait_type: IrType 'm, type_name: IrType 'm, methods: Vec 'm (IrSignature 'm), pos: Pos 'm) -> IrDecl 'm {
      struct IrDecl {
        data = variant { (IrDeclData 'm) impl_decl = struct IrDeclData.impl_decl {
            case_val = case_val,
            type_params = type_params,
            trait_type = trait_type,
            type_name = type_name,
            methods = methods
          }
        },
        module_id = "",
        export_flag = false,
        is_extern = false,
        pos = pos
      }
    }

    fn is_type_decl(self: &Self) -> bool {
      self.data is name_decl || self.data is alias_decl
    }

    fn id(d: &Self, reg: RegionHandle 'm) -> String 'm {
      match d.data {
        term_decl t => t.id,
        alias_decl a => a.id,
        name_decl n => n.id,
        trait_decl tr => tr.id,
        impl_decl im => {
          let sb = StringBuilder.mk reg;
          sb.append "impl:";
          match im.case_val {
            inherent_impl _ => {
              im.type_name.write_str &sb;
            },
            trait_impl _ => {
              im.trait_type.write_str &sb;
              sb.append ":";
              im.type_name.write_str &sb;
            }
          }
          sb.freeze ()
        }
      }
    }

    fn write_bpl(d: &Self, sb: &StringBuilder, with_pos: bool) -> () {
      if with_pos && !(d.pos.filename.empty ()) {
        d.pos.format (sb, "comment");
        sb.append " ";
        ()
      }
      if d.export_flag {
        sb.append "pub ";
        ()
      }
      match d.data {
        term_decl term => {
          sb.append term.id;
          sb.append ": ";
          term.typ.format (sb, "");
        },
        alias_decl alias => {
          sb.append "type ";
          sb.append alias.id;
          if alias.kind.is_type_kind () {
            sb.append " = ";
            ()
          } else {
            sb.append " :: ";
            alias.kind.write_bpl sb;
            sb.append " = ";
            ()
          }
          alias.typ.format (sb, "");
        },
        name_decl name => {
          sb.append "type ";
          sb.append name.id;
          if !(name.kind.is_type_kind ()) {
            sb.append " :: ";
            name.kind.write_bpl sb;
          }
          ()
        },
        trait_decl tr => {
          sb.append "trait ";
          sb.append tr.id;
          let nt = tr.type_params.size ();
          if nt > 0 {
            sb.append " [";
            for i in Range.mk (0, nt) {
              if i > 0 { sb.append ", "; () }
              let tp = tr.type_params.get i;
              sb.append "'";
              sb.append tp.var;
            }
            sb.append "]";
            ()
          }
          sb.append " {\n";
          for m in tr.methods {
            sb.append "  ";
            m.write_bpl sb;
            sb.append "\n";
          }
          sb.append "}";
          ()
        },
        impl_decl im => {
          sb.append "impl";
          let nt = im.type_params.size ();
          if nt > 0 {
            sb.append " [";
            for i in Range.mk (0, nt) {
              if i > 0 { sb.append ", "; () }
              let tp = im.type_params.get i;
              sb.append "'";
              sb.append tp.var;
            }
            sb.append "]";
            ()
          }
          match im.case_val {
            inherent_impl _ => {
              sb.append " ";
              im.type_name.format (sb, "");
              sb.append " {\n";
              ()
            },
            trait_impl _ => {
              sb.append " ";
              im.trait_type.format (sb, "");
              sb.append " for ";
              im.type_name.format (sb, "");
              sb.append " {\n";
              ()
            }
          }
          for m in im.methods {
            sb.append "  ";
            m.write_bpl sb;
            sb.append "\n";
          }
          sb.append "}";
          ()
        }
      }
    }

    fn to_bpl_string ['r: Region](d: &Self, reg: RegionHandle 'r, with_pos: bool) -> String 'r {
      let sb = StringBuilder.mk reg;
      d.write_bpl (&sb, with_pos);
      sb.freeze ()
    }
  }

  impl IrFunction 'm {
    fn to_decl(f: &Self, reg: RegionHandle 'm) -> IrDecl 'm {
      let n_args = f.args.size ();
      let arg_type = if n_args == 0 {
        IrType.new_unit ()
      } else if n_args == 1 {
        let a0 = f.args.get 0;
        a0.typ
      } else {
        let elems = Vec.mk reg;
        for ai in f.args {
          elems.push ai.typ;
        }
        IrType.new_tuple elems
      };
      let ft = IrType.new_fun (reg, arg_type, f.ret_type);
      let nt = f.type_params.size ();
      let ti = nt - 1;
      for ti >= 0 {
        ft <- IrType.new_forall (reg, f.type_params.get ti, ft);
        ti <- ti - 1;
      }
      IrDecl.new_term (f.id, ft, f.export_flag, f.pos)
    }

    fn write_bpl ['r: Region](f: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
      if with_pos && !(f.pos.filename.empty ()) {
        f.pos.format (sb, "comment");
        ()
      }
      if f.export_flag {
        sb.append "pub ";
        ()
      }
      sb.append "fn ";
      sb.append f.id;
      let nt = f.type_params.size ();
      if nt > 0 {
        sb.append "[";
        for i in Range.mk (0, nt) {
          if i > 0 { sb.append ", "; () }
          let tp = f.type_params.get i;
          sb.append "'";
          sb.append tp.var;
          sb.append " ";
          tp.kind.write_bpl sb;
        }
        sb.append "]";
        ()
      }
      sb.append "(";
      let na = f.args.size ();
      for j in Range.mk (0, na) {
        if j > 0 { sb.append ", "; () }
        let a = f.args.get j;
        a.write_str sb;
      }
      sb.append ") -> ";
      f.ret_type.format (sb, "");
      sb.append " ";
      f.body.write_bpl (reg, sb);
    }

    fn new_fn(
      export_flag: bool,
      id: String 'm,
      type_params: Vec 'm (TypeParam 'm (IrType 'm)),
      args: Vec 'm (FunctionArg 'm),
      ret_type: IrType 'm,
      body: IrTerm 'm
    ) -> IrFunction 'm {
      struct IrFunction {
        id = id,
        type_params = type_params,
        args = args,
        ret_type = ret_type,
        body = body,
        export_flag = export_flag,
        pos = Pos.empty ()
      }
    }
  }

  impl IrTraitImpl 'm {
    fn to_decl(ti: &Self, reg: RegionHandle 'm) -> IrDecl 'm {
      let sigs = Vec.mk reg;
      for m in ti.methods {
        let sig = struct IrSignature {
          id = m.id,
          type_params = m.type_params,
          args = m.args,
          ret_type = m.ret_type
        };
        sigs.push sig;
      }
      IrDecl.new_impl (ti.case_val, ti.type_params, ti.trait_type, ti.type_name, sigs, ti.pos)
    }

    fn new_trait_impl(
      type_params: Vec 'm (TypeParam 'm (IrType 'm)),
      trait_type: IrType 'm,
      type_name: IrType 'm,
      methods: Vec 'm (IrFunction 'm),
      pos: Pos 'm
    ) -> IrTraitImpl 'm {
      struct IrTraitImpl {
        case_val = variant { ImplCase trait_impl = () },
        type_params = type_params,
        trait_type = trait_type,
        type_name = type_name,
        methods = methods,
        is_extern = false,
        pos = pos
      }
    }

    fn new_inherent_impl(
      type_params: Vec 'm (TypeParam 'm (IrType 'm)),
      type_name: IrType 'm,
      methods: Vec 'm (IrFunction 'm),
      pos: Pos 'm
    ) -> IrTraitImpl 'm {
      struct IrTraitImpl {
        case_val = variant { ImplCase inherent_impl = () },
        type_params = type_params,
        trait_type = IrType.new_unit (),
        type_name = type_name,
        methods = methods,
        is_extern = false,
        pos = pos
      }
    }

    fn write_bpl ['r: Region](ti: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
      if with_pos && !(ti.pos.filename.empty ()) {
        ti.pos.format (sb, "comment");
        ()
      }
      sb.append "impl";
      let nt = ti.type_params.size ();
      if nt > 0 {
        sb.append " [";
        for i in Range.mk (0, nt) {
          if i > 0 { sb.append ", "; () }
          let tp = ti.type_params.get i;
          sb.append "'";
          sb.append tp.var;
        }
        sb.append "]";
        ()
      }
      match ti.case_val {
        inherent_impl _ => {
          sb.append " ";
          ti.type_name.format (sb, "");
          sb.append " {\n";
          ()
        },
        trait_impl _ => {
          sb.append " ";
          ti.trait_type.format (sb, "");
          sb.append " for ";
          ti.type_name.format (sb, "");
          sb.append " {\n";
          ()
        }
      }
      for m in ti.methods {
        sb.append "  ";
        m.write_bpl (reg, sb, false);
        sb.append "\n";
      }
      sb.append "}";
      ()
    }

    fn key ['r: Region](ti: &Self, reg: RegionHandle 'r) -> String 'r {
      let sb = StringBuilder.mk reg;
      match ti.case_val {
        inherent_impl _ => {
          sb.append "inherent:";
          ti.type_name.format (&sb, "");
        },
        trait_impl _ => {
          sb.append "trait:";
          ti.trait_type.format (&sb, "");
          sb.append ":";
          ti.type_name.format (&sb, "");
        }
      }
      for m in ti.methods {
        sb.append ":";
        sb.append m.id;
      }
      sb.freeze ()
    }
  }

  impl Formatter for (IrDecl 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      region tmp : Global {
        let sb = StringBuilder.mk tmp;
        self.write_bpl (&sb, spec == "pos");
        w.write_str (sb.freeze ());
      }
    }
  }

  impl Formatter for (IrFunction 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      region tmp : Global {
        let sb = StringBuilder.mk tmp;
        self.write_bpl (tmp, &sb, spec == "pos");
        w.write_str (sb.freeze ());
      }
    }
  }
}
