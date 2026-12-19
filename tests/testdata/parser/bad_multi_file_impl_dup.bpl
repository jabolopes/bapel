module /* tests/testdata/in/bad_multi_file_impl_dup.bpl:2 */bad_multi_file_impl_dup

in "tests/testdata/in/bad_multi_file_impl_dup.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_multi_file_impl_dup.bpl:5 */bapel.core
}

in "tests/testdata/in/bad_multi_file_impl_dup.bpl" in lines 8-10
impls {
  /* tests/testdata/in/bad_multi_file_impl_dup.bpl:9 */ "../impls/bad_multi_file_impl_dup_extra.bpl"
}

/* tests/testdata/in/bad_multi_file_impl_dup.bpl:12-14 */ pub type Counter = struct{val: i64}

in "tests/testdata/in/bad_multi_file_impl_dup.bpl" in lines 16-20 impl Counter {
  in "tests/testdata/in/bad_multi_file_impl_dup.bpl" in lines 17-19 fn get(self: Ptr Self) -> i64 {
  self.val
}
}
