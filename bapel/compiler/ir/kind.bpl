implements bapel.compiler.ir

imports {
  bapel.core
  bapel.format
  bapel.region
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
    let lp = reg.alloc l;
    let rp = reg.alloc r;
    variant {
      (IrKind 'm) arrow_kind = struct {
        left = lp.as_ptr (),
        right = rp.as_ptr ()
      }
    }
  }

  fn is_type_kind(k: &Self) -> bool {
    match *k {
      type_kind _ => true,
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
      arrow_kind _ => true,
      _ => false
    }
  }

  fn equals(a: &Self, b: &IrKind 'm) -> bool {
    match *a {
      type_kind _ => match *b {
        type_kind _ => true,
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
          kal.equals &kbl && kar.equals &kbr
        },
        _ => false
      }
    }
  }

  fn write_str ['r: Region](k: &Self, sb: &StringBuilder 'r) -> () {
    match *k {
      type_kind _ => { sb.append "*"; () },
      region_kind _ => { sb.append "Region"; () },
      arrow_kind a => {
        let lk: IrKind 'm = a.left.get ();
        let rk: IrKind 'm = a.right.get ();
        if lk.is_arrow_kind () {
          sb.append "(";
          lk.write_str sb;
          sb.append ")";
          ()
        } else {
          lk.write_str sb;
        }
        sb.append " -> ";
        rk.write_str sb;
      }
    }
  }

  fn write_bpl ['r: Region](k: &Self, sb: &StringBuilder 'r) -> () {
    match *k {
      type_kind _ => { sb.append "∗"; () },
      region_kind _ => { sb.append "Region"; () },
      arrow_kind a => {
        let lk: IrKind 'm = a.left.get ();
        let rk: IrKind 'm = a.right.get ();
        if lk.is_arrow_kind () {
          sb.append "(";
          lk.write_bpl sb;
          sb.append ")";
          ()
        } else {
          lk.write_bpl sb;
        }
        sb.append " -> ";
        rk.write_bpl sb;
      }
    }
  }

  fn count_type_vars(k: &Self) -> i64 {
    match *k {
      arrow_kind ak => {
        let rk: IrKind 'm = ak.right.get ();
        1 + rk.count_type_vars ()
      },
      type_kind _ => 0,
      region_kind _ => 0
    }
  }
}

impl ['m: Region] Formatter for (IrKind 'm) {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    match *self {
      type_kind _ => w.write_str "*",
      region_kind _ => w.write_str "Region",
      arrow_kind a => {
        let lk: IrKind 'm = a.left.get ();
        let rk: IrKind 'm = a.right.get ();
        if lk.is_arrow_kind () {
          format (w, "({lk}) -> {rk}");
        } else {
          format (w, "{lk} -> {rk}");
        }
      }
    }
  }
}
