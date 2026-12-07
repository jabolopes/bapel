module /* tests/testdata/in/bad_scope_block_leak.in:2 */bad_scope_block_leak

in "tests/testdata/in/bad_scope_block_leak.in" in lines 4-10 pub fn f() -> i64 {
  let _: i64 = {
  let inner: i64 = 1
  inner
}
  inner
}
