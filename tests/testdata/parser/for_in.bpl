module /* tests/testdata/in/for_in.bpl:1 */for_in

in "tests/testdata/in/for_in.bpl" in lines 3-7
imports {
  /* tests/testdata/in/for_in.bpl:4 */bapel.collections
  /* tests/testdata/in/for_in.bpl:5 */bapel.core
  /* tests/testdata/in/for_in.bpl:6 */bapel.region
}

/* tests/testdata/in/for_in.bpl:9-12 */ pub type Point = struct{x: i64, y: i64}

/* tests/testdata/in/for_in.bpl:14-17 */ pub type Range = struct{cur: i64, end: i64}

in "tests/testdata/in/for_in.bpl" in lines 19-29 impl Iterator i64 for Range {
  in "tests/testdata/in/for_in.bpl" in lines 20-28 fn next(self: Ptr Self) -> Optional i64 {
  ifelse (< (self.cur, self.end), {
  let v = self.cur
  self.cur <- + (v, 1)
  Optional::some v
}, {
  Optional::none ()
})
}
}

in "tests/testdata/in/for_in.bpl" in lines 31-35 impl Iterable Range for Range {
  in "tests/testdata/in/for_in.bpl" in lines 32-34 fn iter(self: Ptr Self) -> Range {
  Ptr::get self
}
}

in "tests/testdata/in/for_in.bpl" in lines 37-89 pub fn test_for_in() -> i64 {
  region r : Global {
  let v = Vec::mk [r, i64] r
  v.push 1
  v.push 2
  v.push 3
  let sum = 0
  for x in v {
  ifelse (== (x, 2), {
  continue
}, {
  ()
})
  sum <- + (sum, x)
}
  for &x in v {
  x.set (* (x.get (), 10))
}
  let count = 0
  for _ in v {
  count <- + (count, 1)
}
  let pairs = 0
  for a in v {
  for b in v {
  pairs <- + (+ (pairs, a), b)
}
}
  let pts = Vec::mk [r, Point] r
  pts.push struct{x = 3, y = 4}
  let px = 0
  for &p in pts {
  px <- + (px, p.x)
}
  let rng: Range = struct{cur = 0, end = 5}
  let rsum = 0
  for i in rng {
  rsum <- + (rsum, i)
}
  + (+ (+ (+ (sum, count), pairs), px), rsum)
}
}
