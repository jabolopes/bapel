implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
  bapel.stl
}

pub type IrKind ['m: Region] = variant {
  type_kind (),
  region_kind (),
  arrow_kind struct {
    left: 'm.Ptr (IrKind 'm),
    right: 'm.Ptr (IrKind 'm)
  }
}

impl ['m: Region] IrKind 'm {
  fn new_type() -> IrKind 'm {
    variant { (IrKind 'm) type_kind = () }
  }

  fn new_region() -> IrKind 'm {
    variant { (IrKind 'm) region_kind = () }
  }

  fn new_arrow(reg: RegionHandle 'm, l: IrKind 'm, r: IrKind 'm) -> IrKind 'm {
    let lp: 'm.MutPtr (IrKind 'm) = reg.alloc l;
    let rp: 'm.MutPtr (IrKind 'm) = reg.alloc r;
    variant {
      (IrKind 'm) arrow_kind = struct {
        left = lp.as_ptr (),
        right = rp.as_ptr ()
      }
    }
  }

  fn is_type_kind(k: &Self) -> bool {
    match *k {
      type_kind u => true,
      _ => false
    }
  }

  fn is_region_kind(k: &Self) -> bool {
    match *k {
      region_kind _ => true,
      _ => false
    }
  }

  fn is_arrow_kind(k: &Self) -> bool {
    match *k {
      arrow_kind a => true,
      _ => false
    }
  }

  fn equals(a: &Self, b: &IrKind 'm) -> bool {
    ir_kind_equals ['m] (a, b)
  }

  fn to_string(k: &Self) -> stl::string {
    match *k {
      type_kind u => stl::string::from_view "*",
      region_kind _ => stl::string::from_view "Region",
      arrow_kind a => {
        let s: stl::string = stl::string::from_view "";
        let lk: IrKind 'm = a.left.get ();
        let rk: IrKind 'm = a.right.get ();
        if lk.is_arrow_kind () {
          s.append "(";
          let ls: stl::string = lk.to_string ();
          s.append (ls.view ());
          s.append ")";
        } else {
          let ls: stl::string = lk.to_string ();
          s.append (ls.view ());
        }
        s.append " -> ";
        let rs: stl::string = rk.to_string ();
        s.append (rs.view ());
        s
      }
    }
  }

  fn to_bpl_string(k: &Self) -> stl::string {
    match *k {
      type_kind _ => stl::string::from_view "∗",
      region_kind _ => stl::string::from_view "Region",
      arrow_kind a => {
        let s: stl::string = stl::string::from_view "";
        let lk: IrKind 'm = a.left.get ();
        let rk: IrKind 'm = a.right.get ();
        if lk.is_arrow_kind () {
          s.append "(";
          let ls: stl::string = lk.to_bpl_string ();
          s.append (ls.view ());
          s.append ")";
        } else {
          let ls: stl::string = lk.to_bpl_string ();
          s.append (ls.view ());
        }
        s.append " -> ";
        let rs: stl::string = rk.to_bpl_string ();
        s.append (rs.view ());
        s
      }
    }
  }
}

pub fn ir_kind_equals ['m: Region](a: &IrKind 'm, b: &IrKind 'm) -> bool {
  match *a {
    type_kind u => match *b {
      type_kind v => true,
      _ => false
    },
    region_kind _ => match *b {
      region_kind _ => true,
      _ => false
    },
    arrow_kind ka => match *b {
      arrow_kind kb => {
        let kal: IrKind 'm = ka.left.get ();
        let kbl: IrKind 'm = kb.left.get ();
        let kar: IrKind 'm = ka.right.get ();
        let kbr: IrKind 'm = kb.right.get ();
        ir_kind_equals ['m] (&kal, &kbl) && ir_kind_equals ['m] (&kar, &kbr)
      },
      _ => false
    }
  }
}
