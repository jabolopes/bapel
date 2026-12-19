implements bapel.compiler.ir

imports {
  bapel.core
  bapel.region
}

pub type IrSymbol ['m: Region] = struct {
  module_id: String 'm,
  name: String 'm,
  is_internal: bool
}

impl ['m: Region] IrSymbol 'm {
  fn mk(name: String 'm) -> IrSymbol 'm {
    struct { module_id = "", name = name, is_internal = false }
  }

  fn resolved(module_id: String 'm, name: String 'm, is_internal: bool) -> IrSymbol 'm {
    struct { module_id = module_id, name = name, is_internal = is_internal }
  }

  fn equals(a: &Self, b: &Self) -> bool {
    a.name == b.name && (a.module_id.empty () || b.module_id.empty () || a.module_id == b.module_id)
  }
}

pub type Pos ['m: Region] = struct {
  filename: String 'm,
  begin_line: i64,
  end_line: i64
}

impl ['m: Region] Pos 'm {
  fn empty() -> Pos 'm {
    struct {
      filename = "",
      begin_line = 0,
      end_line = 0
    }
  }

  fn mk(filename: String 'm, begin_line: i64, end_line: i64) -> Pos 'm {
    struct {
      filename = filename,
      begin_line = begin_line,
      end_line = end_line
    }
  }

  fn is_empty(p: &Self) -> bool {
    p.filename.empty() && p.begin_line == 0 && p.end_line == 0
  }

  fn to_string ['r: Region](p: &Self, reg: RegionHandle 'r) -> String 'r {
    let s = StringBuilder::mk reg;
    p.format (&s, "");
    s.freeze ()
  }

  fn write_comment_string ['r: Region](p: &Self, s: &StringBuilder 'r) -> () {
    p.format (s, "comment");
  }

  fn to_comment_string ['r: Region](p: &Self, reg: RegionHandle 'r) -> String 'r {
    let s = StringBuilder::mk reg;
    p.write_comment_string (&s);
    s.freeze ()
  }

  fn to_error_string ['r: Region](p: &Self, reg: RegionHandle 'r) -> String 'r {
    if p.filename.empty () {
      return String::from_view (reg, "");
    }
    let s = StringBuilder::mk reg;
    s.append "in \"";
    s.append p.filename;
    s.append "\" in ";
    if p.begin_line == p.end_line {
      s.append "line ";
      s.append (i64_to_string (reg, p.begin_line));
      ()
    } else {
      s.append "lines ";
      s.append (i64_to_string (reg, p.begin_line));
      s.append "-";
      s.append (i64_to_string (reg, p.end_line));
      ()
    }
    s.freeze ()
  }
}

impl ['m: Region] Formatter for (Pos 'm) {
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

pub type ModuleID ['m: Region] = struct {
  name: String 'm,
  pos: Pos 'm
}

impl ['m: Region] ModuleID 'm {
  fn mk(name: String 'm) -> ModuleID 'm {
    struct { name = name, pos = Pos::empty () }
  }

  fn to_filename ['r: Region](self: &Self, reg: RegionHandle 'r) -> String 'r {
    let s = StringBuilder::mk reg;
    let n = self.name.size ();
    let i = 0;
    for i < n {
      let c = self.name.at i;
      if c == '.' {
        s.append_char '/';
      } else {
        s.append_char c;
      }
      i <- i + 1;
    }
    s.freeze ()
  }

  fn to_string ['r: Region](self: &Self, reg: RegionHandle 'r, with_pos: bool) -> String 'r {
    let s = StringBuilder::mk reg;
    if with_pos {
      self.format (&s, "pos");
    } else {
      self.format (&s, "");
    }
    s.freeze ()
  }
}

impl ['m: Region] Formatter for (ModuleID 'm) {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    if spec == "pos" && !(self.pos.filename.empty ()) {
      format (w, "{self.pos:comment}");
    }
    w.write_str self.name;
  }
}

pub type Filename ['m: Region] = struct {
  value: String 'm,
  pos: Pos 'm
}

impl ['m: Region] Filename 'm {
  fn to_string ['r: Region](self: &Self, reg: RegionHandle 'r, with_pos: bool) -> String 'r {
    let s = StringBuilder::mk reg;
    if with_pos {
      self.format (&s, "pos");
    } else {
      self.format (&s, "");
    }
    s.freeze ()
  }
}

impl ['m: Region] Formatter for (Filename 'm) {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    if spec == "pos" && !(self.pos.filename.empty ()) {
      format (w, "{self.pos:comment} ");
    }
    format (w, "\"{self.value}\"");
  }
}

pub type FloatLit = struct {
  integer: i64,
  decimal: i64
}

pub type IrLiteral ['m: Region] = variant {
  int_lit i64,
  float_lit FloatLit,
  rune_lit (String 'm),
  str_lit (String 'm)
}

impl ['m: Region] IrLiteral 'm {
  fn is_int(l: &Self) -> bool {
    match *l {
      int_lit v => true,
      _ => false
    }
  }

  fn is_float(l: &Self) -> bool {
    match *l {
      float_lit v => true,
      _ => false
    }
  }

  fn is_rune(l: &Self) -> bool {
    match *l {
      rune_lit v => true,
      _ => false
    }
  }

  fn is_str(l: &Self) -> bool {
    match *l {
      str_lit v => true,
      _ => false
    }
  }

  fn to_string ['r: Region](l: &Self, reg: RegionHandle 'r) -> String 'r {
    let s = StringBuilder::mk reg;
    l.format (&s, "");
    s.freeze ()
  }
}

impl ['m: Region] Formatter for (IrLiteral 'm) {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    match *self {
      int_lit v => format (w, "{v}"),
      float_lit fl => format (w, "{fl.integer}.{fl.decimal}"),
      rune_lit r => format (w, "'{r}'"),
      str_lit st => format (w, "\"{st}\"")
    }
  }
}

pub type PrinterMode = variant {
  mode_public_header (),
  mode_private_header (),
  mode_source ()
}

pub type Position = variant {
  type_position (),
  bind_position ()
}

pub fn i64_to_string ['r: Region](reg: RegionHandle 'r, n: i64) -> String 'r {
  let out = StringBuilder::mk reg;
  out.append_i64 n;
  out.freeze ()
}
