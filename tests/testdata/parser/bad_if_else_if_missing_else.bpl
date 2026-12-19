module /* tests/testdata/in/bad_if_else_if_missing_else.bpl:2 */bad_if_else_if_missing_else

in "tests/testdata/in/bad_if_else_if_missing_else.bpl" in lines 4-10 pub fn f(a: bool, b: bool) -> bool {
  ifelse (a, {
  false
}, ifelse (b, {
  true
}, {
  ()
}))
}
