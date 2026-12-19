module /* tests/testdata/in/bad_for_in_ptr_only.bpl:2 */bad_for_in_ptr_only

in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_for_in_ptr_only.bpl:5 */bapel.core
}

/* tests/testdata/in/bad_for_in_ptr_only.bpl:8-11 */ pub type Range = struct{cur: i64, end: i64}

in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 13-23 impl Iterator i64 for Range {
  in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 14-22 fn next(self: Ptr Self) -> Optional i64 {
  ifelse (< (self.cur, self.end), {
  let v = self.cur
  self.cur <- + (v, 1)
  Optional::some v
}, {
  Optional::none ()
})
}
}

in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 25-29 impl Iterable Range for Range {
  in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 26-28 fn iter(self: Ptr Self) -> Range {
  Ptr::get self
}
}

in "tests/testdata/in/bad_for_in_ptr_only.bpl" in lines 31-38 pub fn bad() -> i64 {
  let rng: Range = struct{cur = 0, end = 5}
  let s = 0
  for &i in rng {
  s <- + (s, 1)
  ()
}
  s
}
