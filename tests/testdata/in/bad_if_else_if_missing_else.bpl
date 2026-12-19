// @expect-error: typecheck
module bad_if_else_if_missing_else

pub fn f(a: bool, b: bool) -> bool {
  if a {
    false
  } else if b {
    true
  }
}
