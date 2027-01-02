module /* tests/testdata/in/autoderef.bpl:1 */autoderef

/* tests/testdata/in/autoderef.bpl:4-7 */ pub type Point = struct{x: i64, y: i64}

/* tests/testdata/in/autoderef.bpl:9-11 */ pub type Outer = struct{inner: Ptr Point}

in "tests/testdata/in/autoderef.bpl" in lines 13-17 impl Point {
  in "tests/testdata/in/autoderef.bpl" in lines 14-16 fn sum(self: Ptr Self) -> i64 {
  + (self.x, self.y)
}
}

in "tests/testdata/in/autoderef.bpl" in lines 19-21 fn readField(p: Ptr Point) -> i64 {
  + (p.x, p.y)
}

in "tests/testdata/in/autoderef.bpl" in lines 23-25 fn readNestedPtr(pp: Ptr (Ptr Point)) -> i64 {
  pp.x
}

in "tests/testdata/in/autoderef.bpl" in lines 27-29 fn readTupleElem(t: Ptr (i64, bool)) -> i64 {
  ifelse (t.1, {
  t.0
}, {
  0
})
}

in "tests/testdata/in/autoderef.bpl" in lines 31-33 fn readChained(o: Ptr Outer) -> i64 {
  + (o.inner.x, o.inner.sum ())
}
