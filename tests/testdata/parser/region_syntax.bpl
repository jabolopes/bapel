module /* tests/testdata/in/region_syntax.bpl:2 */region_syntax

/* tests/testdata/in/region_syntax.bpl:4-6 */ pub type Node = struct{val: i64}

/* tests/testdata/in/region_syntax.bpl:8-11 */ pub type Box :: Region -> ∗ -> ∗ = fun (r) (fun (t) (struct{ptr: RegionPtr 'r 't, mut_ptr: RegionMutPtr 'r 't}))

in "tests/testdata/in/region_syntax.bpl" in lines 13-15 fn readNode ['r](p: RegionPtr 'r Node) -> i64 {
  42
}

in "tests/testdata/in/region_syntax.bpl" in lines 17-22 fn withRegion() -> i64 {
  region rpc : global {
  let x: i64 = 1
  x
}
}
