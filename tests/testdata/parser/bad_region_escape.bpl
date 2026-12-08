module /* tests/testdata/in/bad_region_escape.in:2 */bad_region_escape

/* tests/testdata/in/bad_region_escape.in:4-6 */ pub type Node = struct{val: i64}

in "tests/testdata/in/bad_region_escape.in" in lines 8-13 fn leak(gp: RegionPtr Global Node) -> RegionPtr Global Node {
  region rpc : Global {
  let rp: RegionPtr rpc Node = gp
  rp
}
}
