module /* tests/testdata/in/bad_is_if_else.bpl:2 */bad_is_if_else

in "tests/testdata/in/bad_is_if_else.bpl" in lines 5-11 pub fn f(opt: Optional i64) -> i64 {
  ifelse ((opt is some x), {
  x
}, {
  0
})
}
