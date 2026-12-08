implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
  bapel.stl
}

pub type IrKind = variant {
  type_kind (),
  region_kind (),
  arrow_kind struct {
    left: GlobalPtr IrKind,
    right: GlobalPtr IrKind
  }
}

impl IrKind {
  fn new_type() -> IrKind {
    variant { IrKind type_kind = () }
  }

  fn new_region() -> IrKind {
    variant { IrKind region_kind = () }
  }

  fn new_arrow(l: IrKind, r: IrKind) -> IrKind {
    let lp: GlobalMutPtr IrKind = Global::alloc [IrKind] l;
    let rp: GlobalMutPtr IrKind = Global::alloc [IrKind] r;
    variant {
      IrKind arrow_kind = struct {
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

  fn equals(a: &Self, b: &IrKind) -> bool {
    ir_kind_equals (a, b)
  }

  fn to_string(k: &Self) -> String {
    match *k {
      type_kind u => String::from_view "*",
      region_kind _ => String::from_view "Region",
      arrow_kind a => {
        let s: String = String::from_view "";
        let lk: IrKind = a.left.get ();
        let rk: IrKind = a.right.get ();
        if lk.is_arrow_kind () {
          s.append "(";
          let ls: String = lk.to_string ();
          s.append (ls.view ());
          s.append ")";
        } else {
          let ls: String = lk.to_string ();
          s.append (ls.view ());
        }
        s.append " -> ";
        let rs: String = rk.to_string ();
        s.append (rs.view ());
        s
      }
    }
  }

  fn to_bpl_string(k: &Self) -> String {
    match *k {
      type_kind _ => String::from_view "∗",
      region_kind _ => String::from_view "Region",
      arrow_kind a => {
        let s: String = String::from_view "";
        let lk: IrKind = a.left.get ();
        let rk: IrKind = a.right.get ();
        if lk.is_arrow_kind () {
          s.append "(";
          let ls: String = lk.to_bpl_string ();
          s.append (ls.view ());
          s.append ")";
        } else {
          let ls: String = lk.to_bpl_string ();
          s.append (ls.view ());
        }
        s.append " -> ";
        let rs: String = rk.to_bpl_string ();
        s.append (rs.view ());
        s
      }
    }
  }
}

pub fn ir_kind_equals(a: &IrKind, b: &IrKind) -> bool {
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
        let kal: IrKind = ka.left.get ();
        let kbl: IrKind = kb.left.get ();
        let kar: IrKind = ka.right.get ();
        let kbr: IrKind = kb.right.get ();
        ir_kind_equals (&kal, &kbl) && ir_kind_equals (&kar, &kbr)
      },
      _ => false
    }
  }
}
