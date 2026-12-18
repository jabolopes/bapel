module /* tests/testdata/in/bad_let_infer.in:2 */bad_let_infer

in "tests/testdata/in/bad_let_infer.in" in lines 4-8
imports {
  /* tests/testdata/in/bad_let_infer.in:5 */bapel.collections
  /* tests/testdata/in/bad_let_infer.in:6 */bapel.core
  /* tests/testdata/in/bad_let_infer.in:7 */bapel.region
}

in "tests/testdata/in/bad_let_infer.in" in lines 10-15 pub fn test_unconstrained() -> () {
  region r : Global {
  let v = Vec::mk r
  ()
}
}
