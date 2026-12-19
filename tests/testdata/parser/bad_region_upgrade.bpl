module /* tests/testdata/in/bad_region_upgrade.bpl:2 */bad_region_upgrade

/* tests/testdata/in/bad_region_upgrade.bpl:4-6 */ pub type Node = struct{val: i64}

in "tests/testdata/in/bad_region_upgrade.bpl" in lines 8-11 fn f(gp: RegionPtr Global Node) -> () {
  let gmp: RegionMutPtr Global Node = gp
  ()
}
