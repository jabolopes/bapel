module /* tests/testdata/in/region_collections.in:1 */region_collections

in "tests/testdata/in/region_collections.in" in lines 3-7
imports {
  /* tests/testdata/in/region_collections.in:4 */bapel.core
  /* tests/testdata/in/region_collections.in:5 */bapel.region
  /* tests/testdata/in/region_collections.in:6 */bapel.stl
}

in "tests/testdata/in/region_collections.in" in lines 9-33 fn testRegionCollections() -> i64 {
  region r : Global {
  let v: Vec r i64 = Vec::mk [r, i64] r
  v.push 10
  v.push 20
  let ms: MutSlice r i64 = v.as_mut_slice ()
  ms.set (0, 12)
  let sl: Slice r i64 = v.as_slice ()
  let sum: i64 = + (sl.get 0, sl.get 1)
  let sb: StringBuilder r = StringBuilder::mk [r] r
  sb.append "hello "
  sb.append "world"
  let rs: String r = sb.freeze ()
  let rs2: String r = r.copy_string (rs.view ())
  let slen: i64 = rs2.size ()
  let m: Map r stl::string i64 = Map::mk [r, stl::string, i64] r
  m.insert (stl::string::from_view "a", 7)
  let k: stl::string = stl::string::from_view "a"
  let opt: Optional i64 = m.get (Ptr::mk k)
  let mv: i64 = ifelse (opt.has_value (), {
  opt.get_value ()
}, {
  0
})
  + (+ (sum, slen), mv)
}
}
