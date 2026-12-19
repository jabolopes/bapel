module /* tests/testdata/in/region_global.bpl:1 */region_global

in "tests/testdata/in/region_global.bpl" in lines 3-6
imports {
  /* tests/testdata/in/region_global.bpl:4 */bapel.core
  /* tests/testdata/in/region_global.bpl:5 */bapel.region
}

/* tests/testdata/in/region_global.bpl:8-10 */ pub type Node = struct{val: i64}

in "tests/testdata/in/region_global.bpl" in lines 12-24 fn testGlobalAlloc() -> i64 {
  let p: GlobalMutPtr Node = global_alloc struct{val = 42}
  ifelse (! (p.is_set ()), {
  return 0
}, {
  ()
})
  p.set struct{val = 99}
  let rp: GlobalPtr Node = p.as_ptr ()
  ifelse (rp.is_set (), {
  let n: Node = rp.get ()
  return n.val
}, {
  ()
})
  0
}

in "tests/testdata/in/region_global.bpl" in lines 26-29 fn testUnsetAndOom() -> bool {
  let u: GlobalPtr i64 = GlobalPtr::unset ()
  && (! (u.is_set ()), ! (global_is_oom ()))
}
