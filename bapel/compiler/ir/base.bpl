implements bapel.compiler.ir

imports {
  bapel.collections
  bapel.core
  bapel.format
  bapel.region
}

pub type FloatLit = struct {
  integer: i64,
  decimal: i64
}

pub type PrinterMode = variant {
  mode_public_header (),
  mode_source ()
}

pub type Position = variant {
  type_position (),
  bind_position ()
}

scope ['m: Region] {
  pub type IrSymbol = struct {
    module_id: String 'm,
    name: String 'm,
    is_internal: bool
  }

  impl IrSymbol 'm {
    fn mk(name: String 'm) -> IrSymbol 'm {
      struct (IrSymbol 'm) { module_id = "", name = name, is_internal = false }
    }

    fn resolved(module_id: String 'm, name: String 'm, is_internal: bool) -> IrSymbol 'm {
      struct IrSymbol { module_id = module_id, name = name, is_internal = is_internal }
    }

    fn equals(a: &Self, b: &Self) -> bool {
      a.name == b.name && (a.module_id.empty () || b.module_id.empty () || a.module_id == b.module_id)
    }
  }

  pub type Pos = struct {
    filename: String 'm,
    begin_line: i64,
    end_line: i64
  }

  impl Pos 'm {
    fn empty() -> Pos 'm {
      struct (Pos 'm) {
        filename = "",
        begin_line = 0,
        end_line = 0
      }
    }

    fn mk(filename: String 'm, begin_line: i64, end_line: i64) -> Pos 'm {
      struct Pos {
        filename = filename,
        begin_line = begin_line,
        end_line = end_line
      }
    }

    fn is_empty(p: &Self) -> bool {
      p.filename.empty() && p.begin_line == 0 && p.end_line == 0
    }

    fn to_string ['r: Region](p: &Self, reg: RegionHandle 'r) -> String 'r {
      let s = StringBuilder.mk reg;
      p.format (&s, "");
      s.freeze ()
    }

    fn to_error_string ['r: Region](p: &Self, reg: RegionHandle 'r) -> String 'r {
      if p.filename.empty () {
        return "".clone_into reg;
      }
      let s = StringBuilder.mk reg;
      if p.begin_line == p.end_line {
        format (&s, "in \"{p.filename}\" in line {p.begin_line}");
      } else {
        format (&s, "in \"{p.filename}\" in lines {p.begin_line}-{p.end_line}");
      }
      s.freeze ()
    }
  }

  impl Formatter for (Pos 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      if self.filename.empty () && self.begin_line == 0 {
        return ();
      }
      if spec == "comment" {
        if self.begin_line == self.end_line {
          format (w, "/* {self.filename}:{self.begin_line} */");
        } else {
          format (w, "/* {self.filename}:{self.begin_line}-{self.end_line} */");
        }
        return ();
      }
      if self.begin_line == self.end_line {
        format (w, "in \"{self.filename}\" in line {self.begin_line}");
      } else {
        format (w, "in \"{self.filename}\" in lines {self.begin_line}-{self.end_line}");
      }
    }
  }

  pub type ModuleID = struct {
    name: String 'm,
    pos: Pos 'm
  }

  impl ModuleID 'm {
    fn mk(name: String 'm) -> ModuleID 'm {
      struct ModuleID { name = name, pos = Pos.empty () }
    }

    fn to_filename ['r: Region](self: &Self, reg: RegionHandle 'r) -> String 'r {
      let s = StringBuilder.mk reg;
      for i in Range.mk (0, self.name.size ()) {
        let c = self.name.at i;
        if c == '.' {
          s.append_char '/';
        } else {
          s.append_char c;
        }
      }
      s.freeze ()
    }

    fn to_string ['r: Region](self: &Self, reg: RegionHandle 'r, with_pos: bool) -> String 'r {
      let s = StringBuilder.mk reg;
      if with_pos {
        self.format (&s, "pos");
      } else {
        self.format (&s, "");
      }
      s.freeze ()
    }
  }

  impl Formatter for (ModuleID 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      if spec == "pos" && !(self.pos.filename.empty ()) {
        format (w, "{self.pos:comment}");
      }
      w.write_str self.name;
    }
  }

  pub type Filename = struct {
    value: String 'm,
    pos: Pos 'm
  }

  impl Filename 'm {
    fn to_string ['r: Region](self: &Self, reg: RegionHandle 'r, with_pos: bool) -> String 'r {
      let s = StringBuilder.mk reg;
      if with_pos {
        self.format (&s, "pos");
      } else {
        self.format (&s, "");
      }
      s.freeze ()
    }
  }

  impl Formatter for (Filename 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      if spec == "pos" && !(self.pos.filename.empty ()) {
        format (w, "{self.pos:comment} ");
      }
      format (w, "\"{self.value}\"");
    }
  }

  pub type IrLiteral = variant {
    int_lit i64,
    float_lit FloatLit,
    rune_lit (String 'm),
    str_lit (String 'm)
  }

  impl IrLiteral 'm {
    fn is_int(l: &Self) -> bool {
      *l is int_lit
    }

    fn is_float(l: &Self) -> bool {
      *l is float_lit
    }

    fn is_rune(l: &Self) -> bool {
      *l is rune_lit
    }

    fn is_str(l: &Self) -> bool {
      *l is str_lit
    }
  }

  impl Formatter for (IrLiteral 'm) {
    fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
      match *self {
        int_lit v => format (w, "{v}"),
        float_lit fl => format (w, "{fl.integer}.{fl.decimal}"),
        rune_lit r => format (w, "'{r}'"),
        str_lit st => format (w, "\"{st}\"")
      }
    }
  }
}
