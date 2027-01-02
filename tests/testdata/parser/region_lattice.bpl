module /* tests/testdata/in/region_lattice.bpl:1 */region_lattice

in "tests/testdata/in/region_lattice.bpl" in lines 3-6
imports {
  /* tests/testdata/in/region_lattice.bpl:4 */bapel.collections
  /* tests/testdata/in/region_lattice.bpl:5 */bapel.region
}

/* tests/testdata/in/region_lattice.bpl:8-10 */ pub type Node = struct{val: i64}

in "tests/testdata/in/region_lattice.bpl" in lines 12-14 fn acceptGlobal(p: RegionPtr Global Node) -> () {
  ()
}

in "tests/testdata/in/region_lattice.bpl" in lines 16-18 fn acceptAny ['r](p: RegionPtr 'r Node) -> () {
  ()
}

in "tests/testdata/in/region_lattice.bpl" in lines 20-38 fn testCovariantPtr(sp: RegionPtr Static Node, gp: RegionPtr Global Node, gmp: RegionMutPtr Global Node) -> () {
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
  ()
}
  ()
}
  ()
}

in "tests/testdata/in/region_lattice.bpl" in lines 40-44 fn testNonEscapingReturn(gp: RegionPtr Global Node) -> RegionPtr Global Node {
  region rpc : Global {
  gp
}
}

in "tests/testdata/in/region_lattice.bpl" in lines 46-54 fn testRegionPtrOps ['r](rp: RegionPtr 'r Node, rmp: RegionMutPtr 'r Node) -> i64 {
  ifelse (! (rp.is_set ()), {
  return 0
}, {
  ()
})
  ifelse (rmp.is_set (), {
  rmp.val <- 99
  ()
}, {
  ()
})
  rp.val
}

in "tests/testdata/in/region_lattice.bpl" in lines 56-69 fn testRegionJoin(cond: bool, sp: RegionPtr Static Node, gp: RegionPtr Global Node, gmp: RegionMutPtr Global Node) -> () {
  region rpc : Global {
  let p_rpc: RegionMutPtr rpc Node = rpc.alloc struct{val = 7}
  let j1: RegionPtr rpc Node = ifelse (cond, {
  gp
}, {
  p_rpc
})
  let j1_inferred = ifelse (cond, {
  gp
}, {
  p_rpc
})
  let j2: RegionPtr rpc Node = ifelse (cond, {
  gmp
}, {
  p_rpc
})
  let j3: RegionPtr Global Node = ifelse (cond, {
  sp
}, {
  gmp
})
  acceptAny [rpc] j1
  acceptAny [rpc] j1_inferred
  acceptAny [rpc] j2
  acceptGlobal j3
  ()
}
}

in "tests/testdata/in/region_lattice.bpl" in lines 71-73 fn acceptSlice ['r](s: Slice 'r i64) -> i64 {
  s.size ()
}

in "tests/testdata/in/region_lattice.bpl" in lines 75-77 fn acceptStr ['r](s: String 'r) -> i64 {
  s.size ()
}

in "tests/testdata/in/region_lattice.bpl" in lines 79-96 fn testCovariantSliceAndString(cond: bool, gs: Slice Global i64, gstr: String Global) -> i64 {
  region rpc : Global {
  let v: Vec rpc i64 = Vec.mk [rpc, i64] rpc
  v.push 42
  let ms: MutSlice rpc i64 = v.as_mut_slice ()
  let s1: Slice rpc i64 = ms
  let s2: Slice rpc i64 = gs
  let rs1: String rpc = gstr
  let rs2: String rpc = "hi".clone_into rpc
  let js: Slice rpc i64 = ifelse (cond, {
  gs
}, {
  ms
})
  let jstr: String rpc = ifelse (cond, {
  gstr
}, {
  rs2
})
  + (+ (+ (+ (acceptSlice [rpc] s1, acceptSlice [rpc] s2), acceptSlice [rpc] js), acceptStr [rpc] rs1), acceptStr [rpc] jstr)
}
}
