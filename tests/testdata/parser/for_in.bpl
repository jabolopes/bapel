module /* tests/testdata/in/for_in.bpl:1 */for_in

in "tests/testdata/in/for_in.bpl" in lines 3-7
imports {
  /* tests/testdata/in/for_in.bpl:4 */bapel.collections
  /* tests/testdata/in/for_in.bpl:5 */bapel.core
  /* tests/testdata/in/for_in.bpl:6 */bapel.region
}

/* tests/testdata/in/for_in.bpl:9-12 */ pub type Point = struct{x: i64, y: i64}

in "tests/testdata/in/for_in.bpl" in lines 14-103 pub fn test_for_in() -> i64 {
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
  ()
}
  for &x in v {
  x.set (* (x.get (), 10))
  ()
}
  let count = 0
  for _ in v {
  count <- + (count, 1)
  ()
}
  let pairs = 0
  for a in v {
  for b in v {
  pairs <- + (+ (pairs, a), b)
  ()
}
}
  let pts = Vec::mk [r, Point] r
  pts.push struct{x = 3, y = 4}
  let px = 0
  for &p in pts {
  px <- + (px, p.x)
  ()
}
  let rsum = 0
  for i in Range::mk (0, 5) {
  rsum <- + (rsum, i)
  ()
}
  let sl = v.as_slice ()
  let ssum = 0
  for x in sl {
  ssum <- + (ssum, x)
  ()
}
  for &x in sl {
  ssum <- + (ssum, x.get ())
  ()
}
  let msl = v.as_mut_slice ()
  for &x in msl {
  x.set (+ (x.get (), 1))
  ()
}
  let msum = 0
  for x in msl {
  msum <- + (msum, x)
  ()
}
  let mp = Map::mk [r, i64, i64] r
  mp.insert (1, 10)
  mp.insert (2, 20)
  let map_sum = 0
  for kv in mp {
  map_sum <- + (+ (map_sum, kv.0), kv.1)
  ()
}
  let st = Set::mk [r, i64] r
  st.insert 5
  st.insert 7
  let set_sum = 0
  for k in st {
  set_sum <- + (set_sum, k)
  ()
}
  + (+ (+ (+ (+ (+ (+ (+ (sum, count), pairs), px), rsum), ssum), msum), map_sum), set_sum)
}
}
