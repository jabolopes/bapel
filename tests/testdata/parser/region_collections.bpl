module /* tests/testdata/in/region_collections.in:1 */region_collections

in "tests/testdata/in/region_collections.in" in lines 3-7
imports {
  /* tests/testdata/in/region_collections.in:4 */bapel.core
  /* tests/testdata/in/region_collections.in:5 */bapel.region
  /* tests/testdata/in/region_collections.in:6 */bapel.stl
}

in "tests/testdata/in/region_collections.in" in lines 9-28 fn testRegionCollections() -> i64 {
  region r : Global {
  let v: RVec r i64 = RVec::mk [r, i64] r
  v.push 10
  v.push 20
  let sum: i64 = + (v.get 0, v.get 1)
  let sb: StringBuilder r = StringBuilder::mk [r] r
  sb.append "hello "
  sb.append "world"
  let slen: i64 = sb.size ()
  let m: RMap r String i64 = RMap::mk [r, String, i64] r
  m.insert (String::from_view "a", 7)
  let k: String = String::from_view "a"
  let opt: Optional i64 = m.get (Ptr::mk k)
  let mv: i64 = ifelse (opt.has_value (), {
  opt.get_value ()
}, {
  0
})
  + (+ (sum, slen), mv)
}
}
