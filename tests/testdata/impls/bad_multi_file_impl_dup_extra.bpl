implements bad_multi_file_impl_dup

imports {
  bapel.core
}

impl Counter {
  fn get(self: &Self) -> i64 {
    self.val + 1
  }
}
