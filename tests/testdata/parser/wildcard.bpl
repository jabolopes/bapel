module /* tests/testdata/in/wildcard.bpl:1 */wildcard

in "tests/testdata/in/wildcard.bpl" in lines 3-5
imports {
  /* tests/testdata/in/wildcard.bpl:4 */bapel.core
}

in "tests/testdata/in/wildcard.bpl" in lines 7-9 pub fn make_ok(x: i64) -> Result i64 i32 {
  Result::ok [i64, i32] x
}

in "tests/testdata/in/wildcard.bpl" in lines 11-17 pub fn multiple_wildcards(x: i64) -> i64 {
  let _: i64 = + (x, 1)
  let _ = + (x, 2)
  let _: bool = > (x, 0)
  let _: i64 = ifelse (> (x, 0), {
  x
}, {
  0
})
  x
}

in "tests/testdata/in/wildcard.bpl" in lines 19-24 pub fn wildcard_with_try(x: i64) -> Result i64 i32 {
  let _: i64 = (make_ok x)?
  let _: i64 = (make_ok (+ (x, 1)))?
  (make_ok (+ (x, 2)))?
  Result::ok [i64, i32] x
}
