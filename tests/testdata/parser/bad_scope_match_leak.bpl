module /* tests/testdata/in/bad_scope_match_leak.bpl:2 */bad_scope_match_leak

/* tests/testdata/in/bad_scope_match_leak.bpl:4-7 */ pub type Opt = variant{none (), some i64}

in "tests/testdata/in/bad_scope_match_leak.bpl" in lines 9-15 pub fn f(o: Opt) -> i64 {
  let _: i64 = case o {
    none _ -> 0
    some v -> v
}
  v
}
