module /* tests/testdata/in/region_scope.bpl:1 */region_scope

in "tests/testdata/in/region_scope.bpl" in lines 3-5
imports {
  /* tests/testdata/in/region_scope.bpl:4 */bapel.region
}

/* tests/testdata/in/region_scope.bpl:7-9 */ pub type Node = struct{val: i64}

in "tests/testdata/in/region_scope.bpl" in lines 12-17 fn readNode ['r](p: RegionPtr 'r Node) -> i64 {
  ifelse (! (p.is_set ()), {
  return 0
}, {
  ()
})
  p.val
}

in "tests/testdata/in/region_scope.bpl" in lines 19-21 fn sumTwo ['r](a: RegionPtr 'r Node, b: RegionPtr 'r Node) -> i64 {
  + (readNode ['r] a, readNode ['r] b)
}

in "tests/testdata/in/region_scope.bpl" in lines 25-27 fn makeNode ['r](reg: RegionHandle 'r, v: i64) -> RegionMutPtr 'r Node {
  reg.alloc struct{val = v}
}

in "tests/testdata/in/region_scope.bpl" in lines 31-36 fn readWithOffset ['r](offset: i64, p: RegionPtr 'r Node) -> i64 {
  ifelse (! (p.is_set ()), {
  return 0
}, {
  ()
})
  + (p.val, offset)
}

in "tests/testdata/in/region_scope.bpl" in lines 39-47 fn testRegionScope() -> i64 {
  region rpc : Global {
  let a: RegionMutPtr rpc Node = makeNode [rpc] (rpc, 10)
  let b: RegionMutPtr rpc Node = rpc.alloc struct{val = 20}
  let s: i64 = sumTwo [rpc] (a, b)
  let w: i64 = readWithOffset [rpc] (5, a)
  + (s, w)
}
}
