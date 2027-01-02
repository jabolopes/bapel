module /* tests/testdata/in/multi_file_impl.bpl:1 */multi_file_impl

in "tests/testdata/in/multi_file_impl.bpl" in lines 4-6
impls {
  /* tests/testdata/in/multi_file_impl.bpl:5 */ "../impls/multi_file_impl_extra.bpl"
}

/* tests/testdata/in/multi_file_impl.bpl:8-10 */ pub type Counter = struct{val: i64}

in "tests/testdata/in/multi_file_impl.bpl" in lines 12-19 impl Counter {
  in "tests/testdata/in/multi_file_impl.bpl" in lines 13-15 fn mk(v: i64) -> Counter {
  struct{val = v}
}
  in "tests/testdata/in/multi_file_impl.bpl" in lines 16-18 fn get(self: Ptr Self) -> i64 {
  self.val
}
}

in "tests/testdata/in/multi_file_impl.bpl" in lines 21-24 pub fn test_counter() -> i64 {
  let c = Counter.mk 10
  c.add 5
}
