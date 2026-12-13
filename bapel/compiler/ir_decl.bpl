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

impl ['m: Region] IrSignature 'm {
  fn write_bpl ['r: Region](sig: &Self, sb: &StringBuilder 'r) -> () {
    sb.append "fn ";
    sb.append (sig.id.view ());
    let nt = sig.type_params.size ();
    if nt > 0 {
      sb.append " [";
      let i = 0;
      for i < nt {
        if i > 0 { sb.append ", "; () }
        let tp = sig.type_params.get i;
        sb.append "'";
        sb.append (tp.var.view ());
        i <- i + 1;
      }
      sb.append "]";
      ()
    }
    sb.append "(";
    let na = sig.args.size ();
    let j = 0;
    for j < na {
      if j > 0 { sb.append ", "; () }
      let a = sig.args.get j;
      a.write_str sb;
      j <- j + 1;
    }
    sb.append ") -> ";
    ir_type_write ['m, 'r] (sb, &sig.ret_type);
  }

  fn to_bpl_string(sig: &Self) -> stl::string {
    region tmp : Global {
      let sb = StringBuilder::mk tmp;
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
        let s = stl::string::from_view "impl:";
        match im.case_val {
          inherent_impl _ => {
            let tn = im.type_name.to_string ();
            s.append (tn.view ());
          },
          trait_impl _ => {
            let tt = im.trait_type.to_string ();
            let tn = im.type_name.to_string ();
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
      let ps = d.pos.to_comment_string true;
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
        let nt = tr.type_params.size ();
        if nt > 0 {
          sb.append " [";
          let i = 0;
          for i < nt {
            if i > 0 { sb.append ", "; () }
            let tp = tr.type_params.get i;
            sb.append "'";
            sb.append (tp.var.view ());
            i <- i + 1;
          }
          sb.append "]";
          ()
        }
        sb.append " {\n";
        let nm = tr.methods.size ();
        let j = 0;
        for j < nm {
          let m = tr.methods.get j;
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
        let nt = im.type_params.size ();
        if nt > 0 {
          sb.append " [";
          let i = 0;
          for i < nt {
            if i > 0 { sb.append ", "; () }
            let tp = im.type_params.get i;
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
        let nm = im.methods.size ();
        let j = 0;
        for j < nm {
          let m = im.methods.get j;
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
      let sb = StringBuilder::mk tmp;
      d.write_bpl (&sb, with_pos);
      sb.to_string ()
    }
  }
}

impl ['m: Region] IrFunction 'm {
  fn to_decl(f: &Self, reg: RegionHandle 'm) -> IrDecl 'm {
    let n_args = f.args.size ();
    let arg_type = if n_args == 0 {
      IrType::new_unit ()
    } else if n_args == 1 {
      let a0 = f.args.get 0;
      a0.typ
    } else {
      let elems = Vec::mk reg;
      let i = 0;
      for i < n_args {
        let ai = f.args.get i;
        elems.push ai.typ;
        i <- i + 1;
      }
      IrType::new_tuple elems
    };
    let ft = IrType::new_fun (reg, arg_type, f.ret_type);
    let nt = f.type_params.size ();
    let ti = nt - 1;
    for ti >= 0 {
      ft <- IrType::new_forall (reg, f.type_params.get ti, ft);
      ti <- ti - 1;
    }
    IrDecl::new_term (f.id, ft, f.export_flag, f.pos)
  }

  fn write_bpl ['r: Region](f: &Self, reg: RegionHandle 'r, sb: &StringBuilder 'r, with_pos: bool) -> () {
    if with_pos && !(f.pos.filename.empty ()) {
      let ps = f.pos.to_comment_string true;
      sb.append (ps.view ());
      ()
    }
    if f.export_flag {
      sb.append "pub ";
      ()
    }
    sb.append "fn ";
    sb.append (f.id.view ());
    let nt = f.type_params.size ();
    if nt > 0 {
      sb.append "[";
      let i = 0;
      for i < nt {
        if i > 0 { sb.append ", "; () }
        let tp = f.type_params.get i;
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
    let na = f.args.size ();
    let j = 0;
    for j < na {
      if j > 0 { sb.append ", "; () }
      let a = f.args.get j;
      a.write_str sb;
      j <- j + 1;
    }
    sb.append ") -> ";
    ir_type_write ['m, 'r] (sb, &f.ret_type);
    sb.append " ";
    f.body.write_bpl (reg, sb);
  }

  fn to_bpl_string(f: &Self, with_pos: bool) -> stl::string {
    region tmp : Global {
      let sb = StringBuilder::mk tmp;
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
    let sigs = Vec::mk reg;
    let n = ti.methods.size ();
    let i = 0;
    for i < n {
      let m = ti.methods.get i;
      let sig = struct {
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
      let ps = ti.pos.to_comment_string true;
      sb.append (ps.view ());
      ()
    }
    sb.append "impl";
    let nt = ti.type_params.size ();
    if nt > 0 {
      sb.append " [";
      let i = 0;
      for i < nt {
        if i > 0 { sb.append ", "; () }
        let tp = ti.type_params.get i;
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
    let nm = ti.methods.size ();
    let j = 0;
    for j < nm {
      let m = ti.methods.get j;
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
      let sb = StringBuilder::mk tmp;
      ti.write_bpl (tmp, &sb, with_pos);
      sb.to_string ()
    }
  }

  fn key ['r: Region](ti: &Self, reg: RegionHandle 'r) -> String 'r {
    let sb = StringBuilder::mk reg;
    match ti.case_val {
      inherent_impl _ => {
        sb.append "inherent:";
        ir_type_write ['m, 'r] (&sb, &ti.type_name);
      },
      trait_impl _ => {
        sb.append "trait:";
        ir_type_write ['m, 'r] (&sb, &ti.trait_type);
        sb.append ":";
        ir_type_write ['m, 'r] (&sb, &ti.type_name);
      }
    }
    let n = ti.methods.size ();
    let i = 0;
    for i < n {
      let m = ti.methods.get i;
      sb.append ":";
      sb.append (m.id.view ());
      i <- i + 1;
    }
    sb.freeze ()
  }
}
