pub module bapel.format

imports {
  bapel.core
  bapel.region
}

impls {
  "format_impl.h"
}

extern {
  pub type Stdout
  impl Stdout {
    fn mk() -> Stdout
    fn write_raw(out: Ptr Stdout, s: String) -> ()
    fn write_char_raw(out: Ptr Stdout, c: i8) -> ()
  }

  pub type Stderr
  impl Stderr {
    fn mk() -> Stderr
    fn write_raw(out: Ptr Stderr, s: String) -> ()
    fn write_char_raw(out: Ptr Stderr, c: i8) -> ()
  }

  pub type StringBuilder ['r: Region]
  impl ['r: Region] (StringBuilder 'r) {
    fn mk(r: RegionHandle 'r) -> StringBuilder 'r
    fn append(sb: Ptr (StringBuilder 'r), s: String) -> bool
    fn append_char(sb: Ptr (StringBuilder 'r), c: i8) -> bool
    fn append_i64(sb: Ptr (StringBuilder 'r), n: i64) -> bool
    fn size(sb: Ptr (StringBuilder 'r)) -> i64
    fn freeze(sb: Ptr (StringBuilder 'r)) -> String 'r
  }

  pub format_i64_to: forall ['W: Writer] (Ptr 'W, i64, String Static) -> ()
  pub format_f32_to: forall ['W: Writer] (Ptr 'W, f32, String Static) -> ()
  pub format_f64_to: forall ['W: Writer] (Ptr 'W, f64, String Static) -> ()
  pub print: forall ['a] 'a -> ()
  pub eprint: forall ['a] 'a -> ()
}

pub trait Writer {
  fn write_str(self: &Self, s: String) -> ()
  fn write_char(self: &Self, c: i8) -> ()
}

pub trait Formatter {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> ()
}

impl ['r: Region] Writer for (StringBuilder 'r) {
  fn write_str(self: &Self, s: String) -> () {
    self.append s;
  }
  fn write_char(self: &Self, c: i8) -> () {
    self.append_char c;
  }
}

impl Writer for Stdout {
  fn write_str(self: &Self, s: String) -> () {
    self.write_raw s;
  }
  fn write_char(self: &Self, c: i8) -> () {
    self.write_char_raw c;
  }
}

impl Writer for Stderr {
  fn write_str(self: &Self, s: String) -> () {
    self.write_raw s;
  }
  fn write_char(self: &Self, c: i8) -> () {
    self.write_char_raw c;
  }
}

impl ['s: Region] Formatter for (String 's) {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    w.write_str (*self);
  }
}

impl Formatter for i8 {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    format_i64_to ['W] (w, cast [i64, i8] (*self), spec);
  }
}

impl Formatter for i16 {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    format_i64_to ['W] (w, cast [i64, i16] (*self), spec);
  }
}

impl Formatter for i32 {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    format_i64_to ['W] (w, cast [i64, i32] (*self), spec);
  }
}

impl Formatter for i64 {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    format_i64_to ['W] (w, *self, spec);
  }
}

impl Formatter for f32 {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    format_f32_to ['W] (w, *self, spec);
  }
}

impl Formatter for f64 {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    format_f64_to ['W] (w, *self, spec);
  }
}

impl Formatter for bool {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    if *self {
      w.write_str "true";
    } else {
      w.write_str "false";
    }
  }
}

pub fn to_string_spec ['r: Region, 'T: Formatter](reg: RegionHandle 'r, x: &'T, spec: String Static) -> String 'r {
  let sb = StringBuilder.mk reg;
  x.format (&sb, spec);
  sb.freeze ()
}

pub fn to_string ['r: Region, 'T: Formatter](reg: RegionHandle 'r, x: &'T) -> String 'r {
  to_string_spec ['r, 'T] (reg, x, "")
}
