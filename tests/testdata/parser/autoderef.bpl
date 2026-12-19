module /* tests/testdata/in/autoderef.bpl:1 */autoderef

in "tests/testdata/in/autoderef.bpl" in lines 3-5
imports {
  /* tests/testdata/in/autoderef.bpl:4 */bapel.core
}

/* tests/testdata/in/autoderef.bpl:7-10 */ pub type Point = struct{x: i64, y: i64}

/* tests/testdata/in/autoderef.bpl:12-14 */ pub type Outer = struct{inner: Ptr Point}

in "tests/testdata/in/autoderef.bpl" in lines 16-20 impl Point {
  in "tests/testdata/in/autoderef.bpl" in lines 17-19 fn sum(self: Ptr Self) -> i64 {
  + (self.x, self.y)
}
}

in "tests/testdata/in/autoderef.bpl" in lines 22-24 fn readField(p: Ptr Point) -> i64 {
  + (p.x, p.y)
}

in "tests/testdata/in/autoderef.bpl" in lines 26-28 fn readNestedPtr(pp: Ptr (Ptr Point)) -> i64 {
  pp.x
}

in "tests/testdata/in/autoderef.bpl" in lines 30-32 fn readTupleElem(t: Ptr (i64, bool)) -> i64 {
  ifelse (t.1, {
  t.0
}, {
  0
})
}

in "tests/testdata/in/autoderef.bpl" in lines 34-36 fn readChained(o: Ptr Outer) -> i64 {
  + (o.inner.x, o.inner.sum ())
}
