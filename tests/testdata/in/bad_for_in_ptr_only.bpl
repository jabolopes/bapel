// @expect-error: infer
module bad_for_in_ptr_only

imports {
  bapel.core
}

pub type Range = struct {
  cur: i64,
  end: i64
}

impl Iterator i64 for Range {
  fn next(self: &Self) -> Optional i64 {
    if self.cur < self.end {
      let v = self.cur;
      self.cur <- v + 1;
      Optional::some v
    } else {
      Optional::none ()
    }
  }
}

impl Iterable Range for Range {
  fn iter(self: &Self) -> Range {
    *self
  }
}

pub fn bad() -> i64 {
  let rng: Range = struct { cur = 0, end = 5 };
  let s = 0;
  for &i in rng {
    s <- s + 1;
  }
  s
}
