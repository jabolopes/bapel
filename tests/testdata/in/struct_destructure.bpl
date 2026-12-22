module struct_destructure

imports {
  bapel.collections
  bapel.core
  bapel.region
}

pub type Point = struct {
  x: i64,
  y: i64
}

pub type Outer = struct {
  label: i64,
  inner: Point
}

pub type Expr = variant {
  lit i64,
  add struct { lhs: i64, rhs: i64 }
}

pub fn let_struct() -> i64 {
  let p: Point = struct { x = 10, y = 20 };
  let { x, y: y1 } = p;
  let { x: a, &y } = p;
  *y <- *y + 1;
  let o: Outer = struct { label = 5, inner = p };
  let { label, inner: { x: ix } } = o;
  x + y1 + a + *y + label + ix
}

pub fn match_struct(e: Expr) -> i64 {
  match e {
    lit n => n,
    add { lhs, rhs } => lhs + rhs
  }
}

pub fn for_struct ['r: Region](pts: &Vec 'r Point) -> i64 {
  let sum = 0;
  for { x, y } in *pts {
    sum <- sum + x + y;
  };
  sum
}
