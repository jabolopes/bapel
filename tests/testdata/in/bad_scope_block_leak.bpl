// @expect-error: infer
module bad_scope_block_leak

pub fn f() -> i64 {
  let _: i64 = {
    let inner: i64 = 1;
    inner
  };
  inner
}
