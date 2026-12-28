module /* tests/testdata/in/named_struct.bpl:1 */named_struct

in "tests/testdata/in/named_struct.bpl" in lines 3-8
imports {
  /* tests/testdata/in/named_struct.bpl:4 */bapel.collections
  /* tests/testdata/in/named_struct.bpl:5 */bapel.core
  /* tests/testdata/in/named_struct.bpl:6 */bapel.region
  /* tests/testdata/in/named_struct.bpl:7 */bapel.sync
}

/* tests/testdata/in/named_struct.bpl:10-13 */ pub type Point = struct{x: i64, y: i64}

in "tests/testdata/in/named_struct.bpl" in lines 15-18 pub fn make_point() -> Point {
  let p = struct Point{x = 1, y = 2}
  p
}

/* tests/testdata/in/named_struct.bpl:21-23 */ pub type Box :: Region -> ∗ = fun (r) (struct{val: String 'r})

in "tests/testdata/in/named_struct.bpl" in lines 25-36 pub fn test_vec_and_sync ['r](reg: RegionHandle 'r) -> i64 {
  let pts = Vec.mk reg
  pts.push struct Point{x = 10, y = 20}
  let sr: SyncRegion 'r Box = SyncRegion::mk (reg, Λ'creg. \(creg: RegionHandle 'creg) -> {
  let s = "hello".clone_into creg
  struct Box{val = s}
})
  sr.lock (\(creg) -> \(b) -> {
  let s = b.val.clone_into creg
  + (s.size (), pts.size ())
})
}
