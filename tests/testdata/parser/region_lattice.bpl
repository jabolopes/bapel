module /* tests/testdata/in/region_lattice.in:2 */region_lattice

/* tests/testdata/in/region_lattice.in:4-6 */ pub type Node = struct{val: i64}

in "tests/testdata/in/region_lattice.in" in lines 8-10 fn acceptGlobal(p: RegionPtr Global Node) -> () {
  ()
}

in "tests/testdata/in/region_lattice.in" in lines 12-14 fn acceptAny ['r](p: RegionPtr 'r Node) -> () {
  ()
}

in "tests/testdata/in/region_lattice.in" in lines 16-34 fn testCovariantPtr(sp: RegionPtr Static Node, gp: RegionPtr Global Node, gmp: RegionMutPtr Global Node) -> () {
  acceptGlobal sp
  acceptGlobal gmp
  region rpc : Global {
  let p1: RegionPtr rpc Node = sp
  let p2: RegionPtr rpc Node = gp
  let p3: RegionPtr rpc Node = gmp
  acceptAny [rpc] p1
  acceptAny [rpc] p2
  acceptAny [rpc] p3
  region child : rpc {
  let p4: RegionPtr child Node = p1
  acceptAny [child] p4
}
}
}

in "tests/testdata/in/region_lattice.in" in lines 36-40 fn testNonEscapingReturn(gp: RegionPtr Global Node) -> RegionPtr Global Node {
  region rpc : Global {
  gp
}
}
