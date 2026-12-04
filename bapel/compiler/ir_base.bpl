implements bapel.compiler.ir

imports {
  bapel.core
  bapel.stl
}

pub type Pos = struct {
  filename: String,
  begin_line: i64,
  end_line: i64
}

impl Pos {
  fn empty() -> Pos {
    struct {
      filename = String::from_view "",
      begin_line = 0,
      end_line = 0
    }
  }

  fn mk(filename: String, begin_line: i64, end_line: i64) -> Pos {
    struct {
      filename = filename,
      begin_line = begin_line,
      end_line = end_line
    }
  }

  fn is_empty(p: &Self) -> bool {
    (*p).filename.empty() && (*p).begin_line == 0 && (*p).end_line == 0
  }

  fn to_string(p: &Self) -> String {
    if (*p).filename.empty () && (*p).begin_line == 0 {
      return String::from_view "";
    }
    let s: String = String::from_view "in \"";
    s.append ((*p).filename.view ());
    s.append "\" ";
    if (*p).begin_line == (*p).end_line {
      s.append "in line ";
      let ls: String = i64_to_string (*p).begin_line;
      s.append (ls.view ());
    } else {
      s.append "in lines ";
      let b: String = i64_to_string (*p).begin_line;
      let e: String = i64_to_string (*p).end_line;
      s.append (b.view ());
      s.append "-";
      s.append (e.view ());
    }
    s
  }

  fn to_comment_string(p: &Self) -> String {
    if (*p).filename.empty () && (*p).begin_line == 0 {
      return String::from_view "";
    }
    let s: String = String::from_view "/* ";
    s.append ((*p).filename.view ());
    s.append ":";
    let b: String = i64_to_string (*p).begin_line;
    s.append (b.view ());
    if (*p).begin_line != (*p).end_line {
      s.append "-";
      let e: String = i64_to_string (*p).end_line;
      s.append (e.view ());
    }
    s.append " */";
    s
  }
}

pub type ModuleID = struct {
  name: String,
  pos: Pos
}

impl ModuleID {
  fn mk(name: String) -> ModuleID {
    struct { name = name, pos = Pos::empty () }
  }

  fn to_filename(self: &Self) -> String {
    let s: String = String::from_view "";
    let n: i64 = (*self).name.size ();
    let i: i64 = 0;
    for i < n {
      let c: i8 = (*self).name.at i;
      if c == '.' {
        s.push_back '/';
      } else {
        s.push_back c;
      }
      i <- i + 1;
    }
    s
  }

  fn to_string(self: &Self, with_pos: bool) -> String {
    if with_pos && !((*self).pos.filename.empty ()) {
      let s: String = (*self).pos.to_comment_string ();
      s.append ((*self).name.view ());
      return s;
    }
    (*self).name
  }
}

pub type Filename = struct {
  value: String,
  pos: Pos
}

impl Filename {
  fn to_string(self: &Self, with_pos: bool) -> String {
    let s: String = String::from_view "";
    if with_pos && !((*self).pos.filename.empty ()) {
      let ps: String = (*self).pos.to_comment_string ();
      s.append (ps.view ());
      s.append " ";
    }
    s.append "\"";
    s.append ((*self).value.view ());
    s.append "\"";
    s
  }
}

pub type IrImport = struct {
  module_id: ModuleID,
  pos: Pos
}

pub type IrImpl = struct {
  relative_filename: Filename,
  pos: Pos
}

pub type FloatLit = struct {
  integer: i64,
  decimal: i64
}

pub type IrLiteral = variant {
  int_lit i64,
  float_lit FloatLit,
  rune_lit String,
  str_lit String
}

impl IrLiteral {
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

  fn to_string(l: &Self) -> String {
    match *l {
      int_lit v => i64_to_string v,
      float_lit fl => {
        let s: String = i64_to_string fl.integer;
        s.append ".";
        let d: String = i64_to_string fl.decimal;
        s.append (d.view ());
        s
      },
      rune_lit r => {
        let s: String = String::from_view "'";
        s.append (r.view ());
        s.append "'";
        s
      },
      str_lit st => {
        let s: String = String::from_view "\"";
        s.append (st.view ());
        s.append "\"";
        s
      }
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

pub fn i64_to_string(n: i64) -> String {
  if n == 0 {
    return String::from_view "0"
  }
  let neg: bool = n < 0;
  let v: i64 = if neg { 0 - n } else { n };
  let digits: String = String::from_view "0123456789";
  let rev: String = String::from_view "";
  for v > 0 {
    let d: i64 = v - (v / 10) * 10;
    rev.push_back (digits.at d);
    v <- v / 10;
  }
  let out: String = String::from_view "";
  if neg {
    out.push_back '-';
  }
  let i: i64 = rev.size () - 1;
  for i >= 0 {
    out.push_back (rev.at i);
    i <- i - 1;
  }
  out
}
