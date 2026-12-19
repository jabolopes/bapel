module /* tests/testdata/in/region_scope.bpl:1 */region_scope

in "tests/testdata/in/region_scope.bpl" in lines 3-6
imports {
  /* tests/testdata/in/region_scope.bpl:4 */bapel.core
  /* tests/testdata/in/region_scope.bpl:5 */bapel.region
}

/* tests/testdata/in/region_scope.bpl:8-10 */ pub type Node = struct{val: i64}

in "tests/testdata/in/region_scope.bpl" in lines 13-18 fn readNode ['r](p: RegionPtr 'r Node) -> i64 {
  ifelse (! (p.is_set ()), {
  return 0
}, {
  ()
})
  p.val
}

in "tests/testdata/in/region_scope.bpl" in lines 20-22 fn sumTwo ['r](a: RegionPtr 'r Node, b: RegionPtr 'r Node) -> i64 {
  + (readNode ['r] a, readNode ['r] b)
}

in "tests/testdata/in/region_scope.bpl" in lines 26-28 fn makeNode ['r](reg: RegionHandle 'r, v: i64) -> RegionMutPtr 'r Node {
  reg.alloc struct{val = v}
}

in "tests/testdata/in/region_scope.bpl" in lines 32-37 fn readWithOffset ['r](offset: i64, p: RegionPtr 'r Node) -> i64 {
  ifelse (! (p.is_set ()), {
  return 0
}, {
  ()
})
  + (p.val, offset)
}

in "tests/testdata/in/region_scope.bpl" in lines 40-48 fn testRegionScope() -> i64 {
  region rpc : Global {
  let a: RegionMutPtr rpc Node = makeNode [rpc] (rpc, 10)
  let b: RegionMutPtr rpc Node = rpc.alloc struct{val = 20}
  let s: i64 = sumTwo [rpc] (a, b)
  let w: i64 = readWithOffset [rpc] (5, a)
  + (s, w)
}
}
