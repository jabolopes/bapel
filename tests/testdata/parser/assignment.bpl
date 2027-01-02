module /* tests/testdata/in/assignment.bpl:1 */assignment

/* tests/testdata/in/assignment.bpl:4-7 */ pub type Point = struct{x: i64, y: i64}

/* tests/testdata/in/assignment.bpl:9-11 */ pub type Outer = struct{inner: Point}

/* tests/testdata/in/assignment.bpl:13-15 */ pub type OuterPtr = struct{inner_ptr: Ptr Point}

in "tests/testdata/in/assignment.bpl" in lines 17-21 fn assignPrimitive() -> i64 {
  let x: i64 = 1
  x <- 2
  x
}

in "tests/testdata/in/assignment.bpl" in lines 23-28 fn assignStructField() -> Point {
  let p: Point = struct{x = 1, y = 2}
  p.x <- 10
  p.y <- 20
  p
}

in "tests/testdata/in/assignment.bpl" in lines 30-34 fn assignNestedField() -> Outer {
  let o: Outer = struct{inner = struct{x = 1, y = 2}}
  o.inner.x <- 30
  o
}

in "tests/testdata/in/assignment.bpl" in lines 36-39 fn assignThroughPtr(p: Ptr Point) -> () {
  p.x <- 40
  Ptr::get p.y <- 50
  ()
}

in "tests/testdata/in/assignment.bpl" in lines 41-43 fn assignChainedPtr(o: Ptr OuterPtr) -> () {
  o.inner_ptr.x <- 55
  ()
}

in "tests/testdata/in/assignment.bpl" in lines 45-47 fn assignDerefPtr(q: Ptr i64) -> () {
  Ptr::get q <- 60
  ()
}

in "tests/testdata/in/assignment.bpl" in lines 49-54 fn assignTupleElem() -> (i64, bool) {
  let t: (i64, bool) = (1, false)
  t.0 <- 70
  t.1 <- true
  t
}

in "tests/testdata/in/assignment.bpl" in lines 56-61 fn assignTupleDestructure() -> i64 {
  let a: i64 = 0
  let b: bool = false
  (a, b) <- (80, true)
  ifelse (b, {
  a
}, {
  0
})
}

in "tests/testdata/in/assignment.bpl" in lines 63-67 fn assignVariant() -> Result i64 i32 {
  let r: Result i64 i32 = Result.err 1
  r <- Result.ok 90
  r
}

in "tests/testdata/in/assignment.bpl" in lines 69-71 fn getVal() -> Result i64 i32 {
  Result.ok 100
}

in "tests/testdata/in/assignment.bpl" in lines 73-77 fn assignHoistedRhs(p: Ptr Point, cond: bool) -> Result () i32 {
  p.x <- (getVal ())?
  p.y <- ifelse (cond, {
  1
}, {
  2
})
  Result.ok ()
}
