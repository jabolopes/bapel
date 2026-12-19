module /* tests/testdata/in/bad_scope_dup_let.bpl:2 */bad_scope_dup_let

in "tests/testdata/in/bad_scope_dup_let.bpl" in lines 4-8 pub fn f() -> i64 {
  let x: i64 = 1
  let x: i64 = 2
  x
}
