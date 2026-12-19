implements multi_file_impl

imports {
  bapel.core
}

impl Counter {
  fn add(self: &Self, n: i64) -> i64 {
    self.get () + n
  }
}
