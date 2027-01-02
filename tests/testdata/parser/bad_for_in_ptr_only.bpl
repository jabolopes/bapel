module /* tests/testdata/in/bad_for_in_ptr_only.bpl:2 */bad_for_in_ptr_only

/* tests/testdata/in/bad_for_in_ptr_only.bpl:5-8 */ pub type Range = struct{cur: i64, end: i64}

in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 10-20 impl Iterator i64 for Range {
  in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 11-19 fn next(self: Ptr Self) -> Optional i64 {
  ifelse (< (self.cur, self.end), {
  let v = self.cur
  self.cur <- + (v, 1)
  Optional.some v
}, {
  Optional.none ()
})
}
}

in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 22-26 impl Iterable Range for Range {
  in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 23-25 fn iter(self: Ptr Self) -> Range {
  Ptr::get self
}
}

in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 28-35 pub fn bad() -> i64 {
  let rng: Range = struct{cur = 0, end = 5}
  let s = 0
  for &i in rng {
  s <- + (s, 1)
  ()
}
  s
}
