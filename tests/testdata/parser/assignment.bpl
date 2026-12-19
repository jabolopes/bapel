module /* tests/testdata/in/assignment.bpl:1 */assignment

in "tests/testdata/in/assignment.bpl" in lines 3-5
imports {
  /* tests/testdata/in/assignment.bpl:4 */bapel.core
}

/* tests/testdata/in/assignment.bpl:7-10 */ pub type Point = struct{x: i64, y: i64}

/* tests/testdata/in/assignment.bpl:12-14 */ pub type Outer = struct{inner: Point}

/* tests/testdata/in/assignment.bpl:16-18 */ pub type OuterPtr = struct{inner_ptr: Ptr Point}

in "tests/testdata/in/assignment.bpl" in lines 20-24 fn assignPrimitive() -> i64 {
  let x: i64 = 1
  x <- 2
  x
}

in "tests/testdata/in/assignment.bpl" in lines 26-31 fn assignStructField() -> Point {
  let p: Point = struct{x = 1, y = 2}
  p.x <- 10
  p.y <- 20
  p
}

in "tests/testdata/in/assignment.bpl" in lines 33-37 fn assignNestedField() -> Outer {
  let o: Outer = struct{inner = struct{x = 1, y = 2}}
  o.inner.x <- 30
  o
}

in "tests/testdata/in/assignment.bpl" in lines 39-42 fn assignThroughPtr(p: Ptr Point) -> () {
  p.x <- 40
  Ptr::get p.y <- 50
  ()
}

in "tests/testdata/in/assignment.bpl" in lines 44-46 fn assignChainedPtr(o: Ptr OuterPtr) -> () {
  o.inner_ptr.x <- 55
  ()
}

in "tests/testdata/in/assignment.bpl" in lines 48-50 fn assignDerefPtr(q: Ptr i64) -> () {
  Ptr::get q <- 60
  ()
}

in "tests/testdata/in/assignment.bpl" in lines 52-57 fn assignTupleElem() -> (i64, bool) {
  let t: (i64, bool) = (1, false)
  t.0 <- 70
  t.1 <- true
  t
}

in "tests/testdata/in/assignment.bpl" in lines 59-64 fn assignTupleDestructure() -> i64 {
  let a: i64 = 0
  let b: bool = false
  (a, b) <- (80, true)
  ifelse (b, {
  a
}, {
  0
})
}

in "tests/testdata/in/assignment.bpl" in lines 66-70 fn assignVariant() -> Result i64 i32 {
  let r: Result i64 i32 = Result::err 1
  r <- Result::ok 90
  r
}

in "tests/testdata/in/assignment.bpl" in lines 72-74 fn getVal() -> Result i64 i32 {
  Result::ok 100
}

in "tests/testdata/in/assignment.bpl" in lines 76-80 fn assignHoistedRhs(p: Ptr Point, cond: bool) -> Result () i32 {
  p.x <- (getVal ())?
  p.y <- ifelse (cond, {
  1
}, {
  2
})
  Result::ok ()
}
