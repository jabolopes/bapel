module /* tests/testdata/in/bad_multi_file_impl_dup.bpl:2 */bad_multi_file_impl_dup

in "tests/testdata/in/bad_multi_file_impl_dup.bpl" in lines 5-7
impls {
  /* tests/testdata/in/bad_multi_file_impl_dup.bpl:6 */ "../impls/bad_multi_file_impl_dup_extra.bpl"
}

/* tests/testdata/in/bad_multi_file_impl_dup.bpl:9-11 */ pub type Counter = struct{val: i64}

in "tests/testdata/in/bad_multi_file_impl_dup.bpl" in lines 13-17 impl Counter {
  in "tests/testdata/in/bad_multi_file_impl_dup.bpl" in lines 14-16 fn get(self: Ptr Self) -> i64 {
  self.val
}
}
