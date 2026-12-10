module /* tests/testdata/in/region_lattice.in:1 */region_lattice

in "tests/testdata/in/region_lattice.in" in lines 3-5
imports {
  /* tests/testdata/in/region_lattice.in:4 */bapel.region
}

/* tests/testdata/in/region_lattice.in:7-9 */ pub type Node = struct{val: i64}

in "tests/testdata/in/region_lattice.in" in lines 11-13 fn acceptGlobal(p: RegionPtr Global Node) -> () {
  ()
}

in "tests/testdata/in/region_lattice.in" in lines 15-17 fn acceptAny ['r](p: RegionPtr 'r Node) -> () {
  ()
}

in "tests/testdata/in/region_lattice.in" in lines 19-37 fn testCovariantPtr(sp: RegionPtr Static Node, gp: RegionPtr Global Node, gmp: RegionMutPtr Global Node) -> () {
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

in "tests/testdata/in/region_lattice.in" in lines 39-43 fn testNonEscapingReturn(gp: RegionPtr Global Node) -> RegionPtr Global Node {
  region rpc : Global {
  gp
}
}

in "tests/testdata/in/region_lattice.in" in lines 45-53 fn testRegionPtrOps ['r](rp: RegionPtr 'r Node, rmp: RegionMutPtr 'r Node) -> i64 {
  ifelse (! (rp.is_set ()), {
  return 0
}, {
  ()
})
  ifelse (rmp.is_set (), {
  rmp.val <- 99
}, {
  ()
})
  rp.val
}

in "tests/testdata/in/region_lattice.in" in lines 55-66 fn testRegionJoin(cond: bool, sp: RegionPtr Static Node, gp: RegionPtr Global Node, gmp: RegionMutPtr Global Node) -> () {
  region rpc : Global {
  let p_rpc: RegionMutPtr rpc Node = rpc.alloc struct{val = 7}
  let j1: RegionPtr rpc Node = ifelse (cond, {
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
  acceptAny [rpc] j2
  acceptGlobal j3
  ()
}
}

in "tests/testdata/in/region_lattice.in" in lines 68-70 fn acceptSlice ['r](s: Slice 'r i64) -> i64 {
  s.size ()
}

in "tests/testdata/in/region_lattice.in" in lines 72-74 fn acceptStr ['r](s: RegionString 'r) -> i64 {
  s.size ()
}

in "tests/testdata/in/region_lattice.in" in lines 76-93 fn testCovariantSliceAndString(cond: bool, gs: Slice Global i64, gstr: RegionString Global) -> i64 {
  region rpc : Global {
  let v: RVec rpc i64 = RVec::mk [rpc, i64] rpc
  v.push 42
  let ms: MutSlice rpc i64 = v.as_mut_slice ()
  let s1: Slice rpc i64 = ms
  let s2: Slice rpc i64 = gs
  let rs1: RegionString rpc = gstr
  let rs2: RegionString rpc = rpc.copy_string "hi"
  let js: Slice rpc i64 = ifelse (cond, {
  gs
}, {
  ms
})
  let jstr: RegionString rpc = ifelse (cond, {
  gstr
}, {
  rs2
})
  + (+ (+ (+ (acceptSlice [rpc] s1, acceptSlice [rpc] s2), acceptSlice [rpc] js), acceptStr [rpc] rs1), acceptStr [rpc] jstr)
}
}
