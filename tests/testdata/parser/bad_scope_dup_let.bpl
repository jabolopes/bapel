module /* tests/testdata/in/bad_scope_dup_let.in:2 */bad_scope_dup_let

in "tests/testdata/in/bad_scope_dup_let.in" in lines 4-8 pub fn f() -> i64 {
  let x: i64 = 1
  let x: i64 = 2
  x
}
