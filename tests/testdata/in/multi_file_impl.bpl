module multi_file_impl

imports {
  bapel.core
}

impls {
  "../impls/multi_file_impl_extra.bpl"
}

pub type Counter = struct {
  val: i64
}

impl Counter {
  fn mk(v: i64) -> Counter {
    struct { val = v }
  }
  fn get(self: &Self) -> i64 {
    self.val
  }
}

pub fn test_counter() -> i64 {
  let c = Counter::mk 10;
  c.add 5
}
