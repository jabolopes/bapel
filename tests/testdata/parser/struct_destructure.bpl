module /* tests/testdata/in/struct_destructure.bpl:1 */struct_destructure

in "tests/testdata/in/struct_destructure.bpl" in lines 3-6
imports {
  /* tests/testdata/in/struct_destructure.bpl:4 */bapel.collections
  /* tests/testdata/in/struct_destructure.bpl:5 */bapel.region
}

/* tests/testdata/in/struct_destructure.bpl:8-11 */ pub type Point = struct{x: i64, y: i64}

/* tests/testdata/in/struct_destructure.bpl:13-16 */ pub type Outer = struct{label: i64, inner: Point}

/* tests/testdata/in/struct_destructure.bpl:18-21 */ pub type Expr = variant{lit i64, add struct{lhs: i64, rhs: i64}}

in "tests/testdata/in/struct_destructure.bpl" in lines 23-31 pub fn let_struct() -> i64 {
  let p: Point = struct{x = 10, y = 20}
  let {x: x, y: y1} = p
  let {x: a, y: &y} = p
  Ptr::get y <- + (Ptr::get y, 1)
  let o: Outer = struct{label = 5, inner = p}
  let {label: label, inner: {x: ix}} = o
  + (+ (+ (+ (+ (x, y1), a), Ptr::get y), label), ix)
}

in "tests/testdata/in/struct_destructure.bpl" in lines 33-38 pub fn match_struct(e: Expr) -> i64 {
  case e {
    lit n -> n
    add {lhs: lhs, rhs: rhs} -> + (lhs, rhs)
}
}

in "tests/testdata/in/struct_destructure.bpl" in lines 40-46 pub fn for_struct ['r](pts: Ptr (Vec 'r Point)) -> i64 {
  let sum = 0
  for {x: x, y: y} in Ptr::get pts {
  sum <- + (+ (sum, x), y)
  ()
}
  sum
}
