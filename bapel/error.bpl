pub module bapel.error

imports {
  bapel.core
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

impl Eq ErrorCode for ErrorCode {
  fn eq(self: &Self, other: &ErrorCode) -> bool {
    self.to_i32 () == other.to_i32 ()
  }
}
