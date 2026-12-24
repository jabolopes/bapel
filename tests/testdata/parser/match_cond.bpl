module /* tests/testdata/in/match_cond.bpl:1 */match_cond

in "tests/testdata/in/match_cond.bpl" in lines 3-5
imports {
  /* tests/testdata/in/match_cond.bpl:4 */bapel.core
}

in "tests/testdata/in/match_cond.bpl" in lines 7-14 pub fn classify(a: Optional i64, b: Optional i64, c: i64) -> i64 {
  match {
    && (&& ((a is some x), (b is some y)), > (x, y)) => + (x, y)
    && ((a is some x), > (x, 0)) => x
    == (c, 42) => 42
    _ => 0
}
}

in "tests/testdata/in/match_cond.bpl" in lines 16-21 pub fn update_first(a: Ptr (Optional i64), b: Ptr (Optional i64)) -> () {
  match {
    (Ptr::get a is some &x) => {
  Ptr::get x <- + (Ptr::get x, 1)
  ()
}
    (Ptr::get b is some &y) => {
  Ptr::get y <- + (Ptr::get y, 2)
  ()
}
}
}
