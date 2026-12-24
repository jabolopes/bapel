module /* tests/testdata/in/bad_is_if_else.bpl:2 */bad_is_if_else

in "tests/testdata/in/bad_is_if_else.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_is_if_else.bpl:5 */bapel.core
}

in "tests/testdata/in/bad_is_if_else.bpl" in lines 8-14 pub fn f(opt: Optional i64) -> i64 {
  ifelse ((opt is some x), {
  x
}, {
  0
})
}
