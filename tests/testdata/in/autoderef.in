module autoderef

imports {
  bapel.core
}

pub type Point = struct {
  x: i64,
  y: i64
}

pub type Outer = struct {
  inner: &Point
}

impl Point {
  fn sum(self: &Self) -> i64 {
    self.x + self.y
  }
}

fn readField(p: &Point) -> i64 {
  p.x + p.y
}

fn readNestedPtr(pp: &(&Point)) -> i64 {
  pp.x
}

fn readTupleElem(t: &(i64, bool)) -> i64 {
  if t.1 { t.0 } else { 0 }
}

fn readChained(o: &Outer) -> i64 {
  o.inner.x + o.inner.sum ()
}
