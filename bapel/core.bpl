pub module bapel.core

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
  pub parse_i64_raw: String -> (bool, i64)
  pub i8_to_i32: i8 -> i32
  pub i16_to_i32: i16 -> i32
  pub i8_to_i64: i8 -> i64
  pub i16_to_i64: i16 -> i64
  pub i32_to_i64: i32 -> i64
  pub i64_to_i32: i64 -> i32
  decl cast_raw: forall ['to, 'from] 'from -> 'to
  decl bit_and_raw: forall ['a] ('a, 'a) -> 'a
  decl bit_or_raw: forall ['a] ('a, 'a) -> 'a
  decl bit_xor_raw: forall ['a] ('a, 'a) -> 'a
  decl bit_not_raw: forall ['a] 'a -> 'a
  decl shl_raw: forall ['a] ('a, i64) -> 'a
  decl shr_raw: forall ['a] ('a, i64) -> 'a
  decl eq_raw: forall ['a] ('a, 'a) -> bool
  decl lt_raw: forall ['a] ('a, 'a) -> bool
  decl gt_raw: forall ['a] ('a, 'a) -> bool
  pub print: forall ['a] 'a -> ()
  pub eprint: forall ['a] 'a -> ()

  pub type Ptr ['a]
  impl ['a] (Ptr 'a) {
    fn mk(a: 'a) -> Ptr 'a
    fn get(p: Ptr 'a) -> 'a
    fn set(p: Ptr 'a, a: 'a) -> ()
  }

  impl ['r: Region] (String 'r) {
    fn clone_into ['dst: Region](s: String 'r, dst: RegionHandle 'dst) -> String 'dst
    fn size(s: String 'r) -> i64
    fn empty(s: String 'r) -> bool
    fn at(s: String 'r, i: i64) -> i8
    fn substr(s: String 'r, pos: i64, len: i64) -> String 'r
    fn find(s: String 'r, needle: String, pos: i64) -> i64
    fn starts_with(s: String 'r, pfx: String) -> bool
    fn ends_with(s: String 'r, suffix: String) -> bool
    fn eq(a: String 'r, b: String) -> bool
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
}

pub type Optional ['a] = variant {
  none (),
  some 'a
}

pub fn parse_i64(s: String) -> Optional i64 {
  let r = parse_i64_raw s;
  if r.0 { Optional.some r.1 } else { Optional.none () }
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
      ok _ => ErrorCode.ok (),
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

pub trait Eq {
  fn eq(self: &Self, other: &Self) -> bool
}

pub fn ne['a: Eq](a: &'a, b: &'a) -> bool {
  !(a.eq b)
}

impl Eq for bool {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [bool] (*self, *other) }
}
impl Eq for i8 {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [i8] (*self, *other) }
}
impl Eq for i16 {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [i16] (*self, *other) }
}
impl Eq for i32 {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [i32] (*self, *other) }
}
impl Eq for i64 {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [i64] (*self, *other) }
}
impl Eq for f32 {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [f32] (*self, *other) }
}
impl Eq for f64 {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [f64] (*self, *other) }
}
impl ['r: Region] Eq for (String 'r) {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [String 'r] (*self, *other) }
}
impl Eq for ErrorCode {
  fn eq(self: &Self, other: &Self) -> bool { eq_raw [i32] (self.to_i32 (), other.to_i32 ()) }
}

pub type Ordering = variant {
  less (),
  equal (),
  greater ()
}

pub trait Ord {
  fn cmp(self: &Self, other: &Self) -> Ordering
}

pub fn lt['a: Ord](a: &'a, b: &'a) -> bool {
  match a.cmp b { less _ => true, equal _ => false, greater _ => false }
}

pub fn le['a: Ord](a: &'a, b: &'a) -> bool {
  match a.cmp b { less _ => true, equal _ => true, greater _ => false }
}

pub fn gt['a: Ord](a: &'a, b: &'a) -> bool {
  match a.cmp b { less _ => false, equal _ => false, greater _ => true }
}

pub fn ge['a: Ord](a: &'a, b: &'a) -> bool {
  match a.cmp b { less _ => false, equal _ => true, greater _ => true }
}

impl Ord for i8 {
  fn cmp(self: &Self, other: &Self) -> Ordering {
    if lt_raw [i8] (*self, *other) { Ordering.less () } else if gt_raw [i8] (*self, *other) { Ordering.greater () } else { Ordering.equal () }
  }
}
impl Ord for i16 {
  fn cmp(self: &Self, other: &Self) -> Ordering {
    if lt_raw [i16] (*self, *other) { Ordering.less () } else if gt_raw [i16] (*self, *other) { Ordering.greater () } else { Ordering.equal () }
  }
}
impl Ord for i32 {
  fn cmp(self: &Self, other: &Self) -> Ordering {
    if lt_raw [i32] (*self, *other) { Ordering.less () } else if gt_raw [i32] (*self, *other) { Ordering.greater () } else { Ordering.equal () }
  }
}
impl Ord for i64 {
  fn cmp(self: &Self, other: &Self) -> Ordering {
    if lt_raw [i64] (*self, *other) { Ordering.less () } else if gt_raw [i64] (*self, *other) { Ordering.greater () } else { Ordering.equal () }
  }
}
impl Ord for f32 {
  fn cmp(self: &Self, other: &Self) -> Ordering {
    if lt_raw [f32] (*self, *other) { Ordering.less () } else if gt_raw [f32] (*self, *other) { Ordering.greater () } else { Ordering.equal () }
  }
}
impl Ord for f64 {
  fn cmp(self: &Self, other: &Self) -> Ordering {
    if lt_raw [f64] (*self, *other) { Ordering.less () } else if gt_raw [f64] (*self, *other) { Ordering.greater () } else { Ordering.equal () }
  }
}
impl ['r: Region] Ord for (String 'r) {
  fn cmp(self: &Self, other: &Self) -> Ordering {
    if lt_raw [String 'r] (*self, *other) { Ordering.less () } else if gt_raw [String 'r] (*self, *other) { Ordering.greater () } else { Ordering.equal () }
  }
}

pub trait Numeric {}

impl Numeric for i8 {}
impl Numeric for i16 {}
impl Numeric for i32 {}
impl Numeric for i64 {}
impl Numeric for f32 {}
impl Numeric for f64 {}

pub trait Integer {}

impl Integer for i8 {}
impl Integer for i16 {}
impl Integer for i32 {}
impl Integer for i64 {}

pub trait Float {}

impl Float for f32 {}
impl Float for f64 {}

pub fn cast['to: Numeric, 'from: Numeric](v: 'from) -> 'to {
  cast_raw ['to, 'from] v
}

pub fn bit_and['a: Integer](a: 'a, b: 'a) -> 'a {
  bit_and_raw ['a] (a, b)
}

pub fn bit_or['a: Integer](a: 'a, b: 'a) -> 'a {
  bit_or_raw ['a] (a, b)
}

pub fn bit_xor['a: Integer](a: 'a, b: 'a) -> 'a {
  bit_xor_raw ['a] (a, b)
}

pub fn bit_not['a: Integer](a: 'a) -> 'a {
  bit_not_raw ['a] a
}

pub fn shl['a: Integer](a: 'a, n: i64) -> 'a {
  shl_raw ['a] (a, n)
}

pub fn shr['a: Integer](a: 'a, n: i64) -> 'a {
  shr_raw ['a] (a, n)
}



