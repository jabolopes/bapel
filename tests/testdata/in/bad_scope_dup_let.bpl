// @expect-error: typecheck
module bad_scope_dup_let

pub fn f() -> i64 {
  let x: i64 = 1;
  let x: i64 = 2;
  x
}
