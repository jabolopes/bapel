module /* tests/testdata/in/returns_bad3.bpl:2 */returns_bad3

in "tests/testdata/in/returns_bad3.bpl" in lines 4-8 fn return_if_no_else(cond: bool) -> i64 {
  ifelse (cond, {
  return 1
}, {
  ()
})
}
