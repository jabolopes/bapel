module bapel.core

impls {
  "core_array.h"
  "core_impl.h"
  "core_math.h"
  "core_pointer.h"
  "core_variant.h"
  "core_optional.h"
}

pub type Optional ['a]

impl ['a] (Optional 'a) {
  fn none() -> Optional 'a {
    OptionalImpl::none ()
  }
  fn make_optional(val: 'a) -> Optional 'a {
    OptionalImpl::make_optional val
  }
  fn has_value(opt: &Self) -> bool {
    OptionalImpl::has_value opt
  }
  fn get_value(opt: &Self) -> 'a {
    OptionalImpl::get_value opt
  }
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



