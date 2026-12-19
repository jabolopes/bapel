module /* tests/testdata/in/returns_bad1.bpl:2 */returns_bad1

in "tests/testdata/in/returns_bad1.bpl" in lines 4-12 fn return1() -> i8 {
  let x: i32 = 0
  ifelse (> (x, 0), {
  return x
}, {
  ()
})
  0
}
