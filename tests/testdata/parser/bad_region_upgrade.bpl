module /* tests/testdata/in/bad_region_upgrade.in:2 */bad_region_upgrade

/* tests/testdata/in/bad_region_upgrade.in:4-6 */ pub type Node = struct{val: i64}

in "tests/testdata/in/bad_region_upgrade.in" in lines 8-11 fn f(gp: RegionPtr Global Node) -> () {
  let gmp: RegionMutPtr Global Node = gp
  ()
}
