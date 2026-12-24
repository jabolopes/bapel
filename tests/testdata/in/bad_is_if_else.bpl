// @expect-error: normalize
module bad_is_if_else

imports {
  bapel.core
}

pub fn f(opt: Optional i64) -> i64 {
  if opt is some x {
    x
  } else {
    0
  }
}
