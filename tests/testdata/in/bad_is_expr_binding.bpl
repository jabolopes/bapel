// @expect-error: normalize
module bad_is_expr_binding

imports {
  bapel.core
}

pub fn f(opt: Optional i64) -> bool {
  let b = opt is some x;
  b
}
