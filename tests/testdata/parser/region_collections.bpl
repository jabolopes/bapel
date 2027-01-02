module /* tests/testdata/in/region_collections.bpl:1 */region_collections

in "tests/testdata/in/region_collections.bpl" in lines 3-8
imports {
  /* tests/testdata/in/region_collections.bpl:4 */bapel.collections
  /* tests/testdata/in/region_collections.bpl:5 */bapel.core
  /* tests/testdata/in/region_collections.bpl:6 */bapel.format
  /* tests/testdata/in/region_collections.bpl:7 */bapel.region
}

in "tests/testdata/in/region_collections.bpl" in lines 10-34 fn testRegionCollections() -> i64 {
  region r : Global {
  let v: Vec r i64 = Vec.mk [r, i64] r
  v.push 10
  v.push 20
  let ms: MutSlice r i64 = v.as_mut_slice ()
  ms.set (0, 12)
  let sl: Slice r i64 = v.as_slice ()
  let sum: i64 = + (sl.get 0, sl.get 1)
  let sb: StringBuilder r = StringBuilder.mk [r] r
  sb.append "hello "
  sb.append "world"
  let rs: String r = sb.freeze ()
  let rs2: String r = rs.clone_into r
  let slen: i64 = rs2.size ()
  let m: Map r (String r) i64 = Map.mk [r, String r, i64] r
  m.insert ("a", 7)
  let k: String r = "a"
  let opt: Optional i64 = m.get (Ptr::mk k)
  let mv: i64 = case opt {
    some v -> v
    none _ -> 0
}
  + (+ (sum, slen), mv)
}
}
