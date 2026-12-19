module bapel.core

impls {
  "core_impl.h"
  "core_pointer.h"
  "core_string.h"
  "core_variant.h"
  "region_runtime.h"
}

extern {
  pub type String ['r: Region] = struct { data: 'r.Ptr i8, len: i64 }
  pub abort: forall ['a] () -> 'a
  pub parse_i64_raw: forall ['r: Region] String 'r -> (bool, i64)
  pub i8_to_i32: i8 -> i32
  pub i16_to_i32: i16 -> i32
  pub i8_to_i64: i8 -> i64
  pub i16_to_i64: i16 -> i64
  pub i32_to_i64: i32 -> i64
  pub i64_to_i32: i64 -> i32
  pub print: forall ['a] 'a -> ()
  pub eprint: forall ['a] 'a -> ()

  pub type Ptr ['a]
  impl ['a] (Ptr 'a) {
    fn mk(a: 'a) -> Ptr 'a
    fn get(p: Ptr 'a) -> 'a
    fn set(p: Ptr 'a, a: 'a) -> ()
  }

  impl ['r: Region] (String 'r) {
    fn from_view ['s: Region](r: RegionHandle 'r, s: String 's) -> String 'r
    fn size(s: String 'r) -> i64
    fn empty(s: String 'r) -> bool
    fn at(s: String 'r, i: i64) -> i8
    fn substr(s: String 'r, pos: i64, len: i64) -> String 'r
    fn find ['s: Region](s: String 'r, needle: String 's, pos: i64) -> i64
    fn starts_with ['s: Region](s: String 'r, pfx: String 's) -> bool
    fn ends_with ['s: Region](s: String 'r, suffix: String 's) -> bool
    fn eq ['s: Region](a: String 'r, b: String 's) -> bool
  }

  pub type StringBuilder ['r: Region]
  impl ['r: Region] (StringBuilder 'r) {
    fn mk(r: RegionHandle 'r) -> StringBuilder 'r
    fn append ['s: Region](sb: Ptr (StringBuilder 'r), s: String 's) -> bool
    fn append_char(sb: Ptr (StringBuilder 'r), c: i8) -> bool
    fn append_i64(sb: Ptr (StringBuilder 'r), n: i64) -> bool
    fn size(sb: Ptr (StringBuilder 'r)) -> i64
    fn freeze(sb: Ptr (StringBuilder 'r)) -> String 'r
  }

  pub type Stdout
  impl Stdout {
    fn mk() -> Stdout
    fn write_raw ['s: Region](out: Ptr Stdout, s: String 's) -> ()
    fn write_char_raw(out: Ptr Stdout, c: i8) -> ()
  }

  pub type Stderr
  impl Stderr {
    fn mk() -> Stderr
    fn write_raw ['s: Region](out: Ptr Stderr, s: String 's) -> ()
    fn write_char_raw(out: Ptr Stderr, c: i8) -> ()
  }

  pub format_i64_to: forall ['W: Writer] (Ptr 'W, i64, String Static) -> ()
  pub format_f32_to: forall ['W: Writer] (Ptr 'W, f32, String Static) -> ()
  pub format_f64_to: forall ['W: Writer] (Ptr 'W, f64, String Static) -> ()
}

pub type Optional ['a] = variant {
  none (),
  some 'a
}

pub fn parse_i64 ['r: Region](s: String 'r) -> Optional i64 {
  let r = parse_i64_raw s;
  if r.0 { Optional::some r.1 } else { Optional::none () }
}

pub type Result ['t, 'e] = variant {
  ok 't,
  err 'e
}

impl ['t, 'e] (Result 't 'e) {
  fn is_ok(self: &Self) -> bool {
    match *self {
      ok _ => true,
      err _ => false
    }
  }
  fn is_err(self: &Self) -> bool {
    match *self {
      ok _ => false,
      err _ => true
    }
  }
  fn unwrap_or(self: &Self, default_val: 't) -> 't {
    match *self {
      ok v => v,
      err _ => default_val
    }
  }
  fn map['u](self: &Self, func: 't -> 'u) -> Result 'u 'e {
    match *self {
      ok v => variant { (Result 'u 'e) ok = func v },
      err err_val => variant { (Result 'u 'e) err = err_val }
    }
  }
  fn map_err['f](self: &Self, func: 'e -> 'f) -> Result 't 'f {
    match *self {
      ok v => variant { (Result 't 'f) ok = v },
      err err_val => variant { (Result 't 'f) err = func err_val }
    }
  }
  fn and_then['u](self: &Self, func: 't -> Result 'u 'e) -> Result 'u 'e {
    match *self {
      ok v => func v,
      err err_val => variant { (Result 'u 'e) err = err_val }
    }
  }
}

pub type ErrorCode = variant {
  ok (),
  cancelled (),
  unknown (),
  invalid_argument (),
  deadline_exceeded (),
  not_found (),
  already_exists (),
  permission_denied (),
  resource_exhausted (),
  failed_precondition (),
  aborted (),
  out_of_range (),
  unimplemented (),
  internal (),
  unavailable (),
  data_loss (),
  unauthenticated ()
}

impl ErrorCode {
  fn to_i32(self: &Self) -> i32 {
    match *self {
      ok _ => 0,
      cancelled _ => 1,
      unknown _ => 2,
      invalid_argument _ => 3,
      deadline_exceeded _ => 4,
      not_found _ => 5,
      already_exists _ => 6,
      permission_denied _ => 7,
      resource_exhausted _ => 8,
      failed_precondition _ => 9,
      aborted _ => 10,
      out_of_range _ => 11,
      unimplemented _ => 12,
      internal _ => 13,
      unavailable _ => 14,
      data_loss _ => 15,
      unauthenticated _ => 16
    }
  }
}

pub trait Error {
  fn error_code(self: &Self) -> ErrorCode
}

impl ['t, 'e: Error] Error for (Result 't 'e) {
  fn error_code(self: &Self) -> ErrorCode {
    match *self {
      ok _ => ErrorCode::ok (),
      err err_val => err_val.error_code ()
    }
  }
}

pub trait Iterator ['item] {
  fn next(self: &Self) -> Optional 'item
}

pub trait Iterable ['iter] {
  fn iter(self: &Self) -> 'iter
}

pub trait IterablePtr ['iter] {
  fn iter_ptr(self: &Self) -> 'iter
}

pub trait Writer {
  fn write_str ['s: Region](self: &Self, s: String 's) -> ()
  fn write_char(self: &Self, c: i8) -> ()
}

pub trait Formatter {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> ()
}

impl ['r: Region] Writer for (StringBuilder 'r) {
  fn write_str ['s: Region](self: &Self, s: String 's) -> () {
    self.append s;
  }
  fn write_char(self: &Self, c: i8) -> () {
    self.append_char c;
  }
}

impl Writer for Stdout {
  fn write_str ['s: Region](self: &Self, s: String 's) -> () {
    self.write_raw s;
  }
  fn write_char(self: &Self, c: i8) -> () {
    self.write_char_raw c;
  }
}

impl Writer for Stderr {
  fn write_str ['s: Region](self: &Self, s: String 's) -> () {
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
    format_i64_to ['W] (w, i8_to_i64 (*self), spec);
  }
}

impl Formatter for i16 {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    format_i64_to ['W] (w, i16_to_i64 (*self), spec);
  }
}

impl Formatter for i32 {
  fn format ['W: Writer](self: &Self, w: &'W, spec: String Static) -> () {
    format_i64_to ['W] (w, i32_to_i64 (*self), spec);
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
  let sb = StringBuilder::mk reg;
  x.format (&sb, spec);
  sb.freeze ()
}

pub fn to_string ['r: Region, 'T: Formatter](reg: RegionHandle 'r, x: &'T) -> String 'r {
  to_string_spec ['r, 'T] (reg, x, "")
}



