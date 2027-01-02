module /* tests/testdata/in/bad_let_infer.bpl:2 */bad_let_infer

in "tests/testdata/in/bad_let_infer.bpl" in lines 4-7
imports {
  /* tests/testdata/in/bad_let_infer.bpl:5 */bapel.collections
  /* tests/testdata/in/bad_let_infer.bpl:6 */bapel.region
}

in "tests/testdata/in/bad_let_infer.bpl" in lines 9-14 pub fn test_unconstrained() -> () {
  region r : Global {
  let v = Vec.mk r
  ()
}
}
