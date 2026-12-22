module /* tests/testdata/in/match_by_ref.bpl:1 */match_by_ref

in "tests/testdata/in/match_by_ref.bpl" in lines 3-5
imports {
  /* tests/testdata/in/match_by_ref.bpl:4 */bapel.core
}

/* tests/testdata/in/match_by_ref.bpl:7-10 */ pub type Counter = variant{empty (), value struct{n: i64}}

in "tests/testdata/in/match_by_ref.bpl" in lines 12-20 pub fn increment(c: Ptr Counter) -> i64 {
  case Ptr::get c {
    empty _ -> 0
    value &v -> {
  v.n <- + (v.n, 1)
  v.n
}
}
}

in "tests/testdata/in/match_by_ref.bpl" in lines 22-27 pub fn peek(c: Ptr Counter) -> i64 {
  case Ptr::get c {
    empty _ -> 0
    value &v -> v.n
}
}
