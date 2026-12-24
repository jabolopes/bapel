module /* tests/testdata/in/bad_match_cond_unreachable.bpl:2 */bad_match_cond_unreachable

in "tests/testdata/in/bad_match_cond_unreachable.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_match_cond_unreachable.bpl:5 */bapel.core
}

in "tests/testdata/in/bad_match_cond_unreachable.bpl" in lines 8-13 pub fn f(x: i64) -> i64 {
  match {
    _ => 0
    > (x, 0) => 1
}
}
