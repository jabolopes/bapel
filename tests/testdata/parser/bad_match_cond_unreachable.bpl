module /* tests/testdata/in/bad_match_cond_unreachable.bpl:2 */bad_match_cond_unreachable

in "tests/testdata/in/bad_match_cond_unreachable.bpl" in lines 5-10 pub fn f(x: i64) -> i64 {
  match {
    _ => 0
    > (x, 0) => 1
}
}
