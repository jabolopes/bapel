module /* tests/testdata/in/multi_file_impl.bpl:1 */multi_file_impl

in "tests/testdata/in/multi_file_impl.bpl" in lines 3-5
imports {
  /* tests/testdata/in/multi_file_impl.bpl:4 */bapel.core
}

in "tests/testdata/in/multi_file_impl.bpl" in lines 7-9
impls {
  /* tests/testdata/in/multi_file_impl.bpl:8 */ "../impls/multi_file_impl_extra.bpl"
}

/* tests/testdata/in/multi_file_impl.bpl:11-13 */ pub type Counter = struct{val: i64}

in "tests/testdata/in/multi_file_impl.bpl" in lines 15-22 impl Counter {
  in "tests/testdata/in/multi_file_impl.bpl" in lines 16-18 fn mk(v: i64) -> Counter {
  struct{val = v}
}
  in "tests/testdata/in/multi_file_impl.bpl" in lines 19-21 fn get(self: Ptr Self) -> i64 {
  self.val
}
}

in "tests/testdata/in/multi_file_impl.bpl" in lines 24-27 pub fn test_counter() -> i64 {
  let c = Counter::mk 10
  c.add 5
}
