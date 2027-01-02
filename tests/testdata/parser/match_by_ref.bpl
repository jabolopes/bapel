module /* tests/testdata/in/match_by_ref.bpl:1 */match_by_ref

/* tests/testdata/in/match_by_ref.bpl:4-7 */ pub type Counter = variant{empty (), value struct{n: i64}}

in "tests/testdata/in/match_by_ref.bpl" in lines 9-17 pub fn increment(c: Ptr Counter) -> i64 {
  case Ptr::get c {
    empty _ -> 0
    value &v -> {
  v.n <- + (v.n, 1)
  v.n
}
}
}

in "tests/testdata/in/match_by_ref.bpl" in lines 19-24 pub fn peek(c: Ptr Counter) -> i64 {
  case Ptr::get c {
    empty _ -> 0
    value &v -> v.n
}
}
