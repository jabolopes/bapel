module /* tests/testdata/in/bad_region_mutptr_covariant.bpl:2 */bad_region_mutptr_covariant

/* tests/testdata/in/bad_region_mutptr_covariant.bpl:4-6 */ pub type Node = struct{val: i64}

in "tests/testdata/in/bad_region_mutptr_covariant.bpl" in lines 8-13 fn f(gmp: RegionMutPtr Global Node) -> () {
  region rpc : Global {
  let rmp: RegionMutPtr rpc Node = gmp
  ()
}
  ()
}
