module f_bounded_traits

pub trait Same ['rhs] {
  fn same(self: Self, other: 'rhs) -> bool
}

impl Same i64 for i64 {
  fn same(self: Self, other: i64) -> bool {
    self == other
  }
}

fn check_same['a: Same 'a](x: 'a, y: 'a) -> bool {
  Same.same (x, y)
}

fn run(a: i64, b: i64) -> bool {
  check_same (a, b) && a < b
}
