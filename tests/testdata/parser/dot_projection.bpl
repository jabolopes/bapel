module /* tests/testdata/in/dot_projection.bpl:1 */dot_projection

in "tests/testdata/in/dot_projection.bpl" in lines 3-6
imports {
  /* tests/testdata/in/dot_projection.bpl:4 */bapel.collections
  /* tests/testdata/in/dot_projection.bpl:5 */bapel.region
}

/* tests/testdata/in/dot_projection.bpl:8-11 */ pub type Color = variant{red (), rgb (i32, i32, i32)}

/* tests/testdata/in/dot_projection.bpl:13-16 */ pub type MyOption :: ∗ -> ∗ = fun (a) (variant{none (), some 'a})

/* tests/testdata/in/dot_projection.bpl:18-21 */ pub type Point = struct{x: i64, y: i64}

in "tests/testdata/in/dot_projection.bpl" in lines 23-31 impl Point {
  in "tests/testdata/in/dot_projection.bpl" in lines 24-26 fn origin() -> Point {
  struct{x = 0, y = 0}
}
  in "tests/testdata/in/dot_projection.bpl" in lines 28-30 fn sum(self: Ptr Self) -> i64 {
  + (self.x, self.y)
}
}

in "tests/testdata/in/dot_projection.bpl" in lines 33-39 pub fn test_variants() -> (Color, Color, MyOption i64, MyOption i64) {
  let c1 = Color.red ()
  let c2 = Color.rgb (1, 2, 3)
  let o1 = MyOption.none [i64] ()
  let o2 = MyOption.some 42
  (c1, c2, o1, o2)
}

in "tests/testdata/in/dot_projection.bpl" in lines 41-60 pub fn test_associated() -> i64 {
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
