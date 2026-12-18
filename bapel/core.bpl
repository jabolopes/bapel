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
  pub Ptr::mk: forall ['a] 'a -> Ptr 'a
  pub Ptr::get: forall ['a] Ptr 'a -> 'a
  pub Ptr::set: forall ['a] (Ptr 'a, 'a) -> ()

  pub String::from_view: forall ['r: Region, 's: Region] (RegionHandle 'r, String 's) -> String 'r
  pub String::size: forall ['r: Region] String 'r -> i64
  pub String::empty: forall ['r: Region] String 'r -> bool
  pub String::at: forall ['r: Region] (String 'r, i64) -> i8
  pub String::substr: forall ['r: Region] (String 'r, i64, i64) -> String 'r
  pub String::find: forall ['r: Region, 's: Region] (String 'r, String 's, i64) -> i64
  pub String::starts_with: forall ['r: Region, 's: Region] (String 'r, String 's) -> bool
  pub String::ends_with: forall ['r: Region, 's: Region] (String 'r, String 's) -> bool
  pub String::eq: forall ['r: Region, 's: Region] (String 'r, String 's) -> bool

  pub type StringBuilder ['r: Region]
  pub StringBuilder::mk: forall ['r: Region] RegionHandle 'r -> StringBuilder 'r
  pub StringBuilder::append: forall ['r: Region, 's: Region] (Ptr (StringBuilder 'r), String 's) -> bool
  pub StringBuilder::append_char: forall ['r: Region] (Ptr (StringBuilder 'r), i8) -> bool
  pub StringBuilder::append_i64: forall ['r: Region] (Ptr (StringBuilder 'r), i64) -> bool
  pub StringBuilder::size: forall ['r: Region] Ptr (StringBuilder 'r) -> i64
  pub StringBuilder::freeze: forall ['r: Region] Ptr (StringBuilder 'r) -> String 'r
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



