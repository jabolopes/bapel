module /* tests/testdata/in/region_ops.bpl:1 */region_ops

in "tests/testdata/in/region_ops.bpl" in lines 3-6
imports {
  /* tests/testdata/in/region_ops.bpl:4 */bapel.core
  /* tests/testdata/in/region_ops.bpl:5 */bapel.region
}

/* tests/testdata/in/region_ops.bpl:8-10 */ pub type Node = struct{val: i64}

in "tests/testdata/in/region_ops.bpl" in lines 12-17 fn readNode ['r](p: RegionPtr 'r Node) -> i64 {
  ifelse (! (p.is_set ()), {
  return 0
}, {
  ()
})
  p.val
}

in "tests/testdata/in/region_ops.bpl" in lines 19-41 fn testRegionAllocAndDefer() -> i64 {
  let result: i64 = 0
  region rpc : Global {
  let p: RegionMutPtr rpc Node = rpc.alloc struct{val = 10}
  ifelse (p.is_set (), {
  p.val <- 42
  result <- readNode [rpc] p
  ()
}, {
  ()
})
  rpc.defer (\(_: ()) -> {
  ()
})
  ifelse (rpc.is_oom (), {
  result <- - (0, 1)
  ()
}, {
  ()
})
  region child : rpc {
  let c: RegionMutPtr child Node = child.alloc struct{val = 7}
  ifelse (c.is_set (), {
  result <- + (result, readNode [child] c)
  ()
}, {
  ()
})
}
  ()
}
  result
}
