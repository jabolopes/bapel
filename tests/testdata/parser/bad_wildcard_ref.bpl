module /* tests/testdata/in/bad_wildcard_ref.bpl:2 */bad_wildcard_ref

in "tests/testdata/in/bad_wildcard_ref.bpl" in lines 4-7 pub fn f() -> i64 {
  let _: i64 = 1
  _
}
