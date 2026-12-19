// @expect-error: infer
module bad_wildcard_ref

pub fn f() -> i64 {
  let _: i64 = 1;
  _
}
