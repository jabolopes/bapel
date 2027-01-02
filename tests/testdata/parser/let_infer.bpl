module /* tests/testdata/in/let_infer.bpl:1 */let_infer

in "tests/testdata/in/let_infer.bpl" in lines 3-8
imports {
  /* tests/testdata/in/let_infer.bpl:4 */bapel.collections
  /* tests/testdata/in/let_infer.bpl:5 */bapel.core
  /* tests/testdata/in/let_infer.bpl:6 */bapel.format
  /* tests/testdata/in/let_infer.bpl:7 */bapel.region
}

in "tests/testdata/in/let_infer.bpl" in lines 10-27 pub fn test_let_infer() -> i64 {
  let i = 0
  let x = 1.5
  let _ = x
  region r : Global {
  let v = Vec.mk r
  v.push 42
  let n = v.size ()
  let sb = StringBuilder.mk r
  sb.append "hi"
  let s = sb.freeze ()
  let j = 0
  for < (j, n) {
  j <- + (j, 1)
  ()
}
  + (+ (i, j), s.size ())
}
}
