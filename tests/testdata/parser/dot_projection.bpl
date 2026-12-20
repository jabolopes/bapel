module /* tests/testdata/in/dot_projection.bpl:1 */dot_projection

in "tests/testdata/in/dot_projection.bpl" in lines 3-7
imports {
  /* tests/testdata/in/dot_projection.bpl:4 */bapel.collections
  /* tests/testdata/in/dot_projection.bpl:5 */bapel.core
  /* tests/testdata/in/dot_projection.bpl:6 */bapel.region
}

/* tests/testdata/in/dot_projection.bpl:9-12 */ pub type Color = variant{red (), rgb (i32, i32, i32)}

/* tests/testdata/in/dot_projection.bpl:14-17 */ pub type MyOption :: ∗ -> ∗ = fun (a) (variant{none (), some 'a})

/* tests/testdata/in/dot_projection.bpl:19-22 */ pub type Point = struct{x: i64, y: i64}

in "tests/testdata/in/dot_projection.bpl" in lines 24-32 impl Point {
  in "tests/testdata/in/dot_projection.bpl" in lines 25-27 fn origin() -> Point {
  struct{x = 0, y = 0}
}
  in "tests/testdata/in/dot_projection.bpl" in lines 29-31 fn sum(self: Ptr Self) -> i64 {
  + (self.x, self.y)
}
}

in "tests/testdata/in/dot_projection.bpl" in lines 34-40 pub fn test_variants() -> (Color, Color, MyOption i64, MyOption i64) {
  let c1 = Color.red ()
  let c2 = Color.rgb (1, 2, 3)
  let o1 = MyOption.none [i64] ()
  let o2 = MyOption.some 42
  (c1, c2, o1, o2)
}

in "tests/testdata/in/dot_projection.bpl" in lines 42-61 pub fn test_associated() -> i64 {
  let p = Point.origin ()
  let s1 = Point.sum (Ptr::mk p)
  let s2 = p.sum ()
  let opt: Optional i64 = Optional.some (+ (s1, s2))
  let res: Result i64 i64 = Result.ok 10
  let a = case opt {
    some v -> v
    none _ -> 0
}
  let b = case res {
    ok v -> v
    err e -> e
}
  region r : Global {
  let v = Vec.mk [r, i64] r
  v.push (+ (a, b))
  v.get 0
}
}
