module /* tests/testdata/in/bad_region_sibling.bpl:2 */bad_region_sibling

/* tests/testdata/in/bad_region_sibling.bpl:4-6 */ pub type Node = struct{val: i64}

in "tests/testdata/in/bad_region_sibling.bpl" in lines 8-16 fn f(gp: RegionPtr Global Node) -> () {
  region r1 : Global {
  let p1: RegionPtr r1 Node = gp
  region r2 : Global {
  let p2: RegionPtr r2 Node = p1
  ()
}
  ()
}
  ()
}
