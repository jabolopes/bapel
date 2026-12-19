// @expect-error: infer
module bad_multi_file_impl_dup

imports {
  bapel.core
}

impls {
  "../impls/bad_multi_file_impl_dup_extra.bpl"
}

pub type Counter = struct {
  val: i64
}

impl Counter {
  fn get(self: &Self) -> i64 {
    self.val
  }
}
