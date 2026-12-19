module /* tests/testdata/in/call_infer.bpl:1 */call_infer

in "tests/testdata/in/call_infer.bpl" in lines 3-7
imports {
  /* tests/testdata/in/call_infer.bpl:4 */bapel.collections
  /* tests/testdata/in/call_infer.bpl:5 */bapel.core
  /* tests/testdata/in/call_infer.bpl:6 */bapel.region
}

/* tests/testdata/in/call_infer.bpl:9-12 */ type Holder :: Region -> ∗ = fun (r) (struct{items: Vec 'r i64, opt: Optional i64})

in "tests/testdata/in/call_infer.bpl" in lines 14-20 pub fn test_opt(flag: bool) -> Optional i64 {
  ifelse (flag, {
  Optional::some 42
}, {
  Optional::none ()
})
}

in "tests/testdata/in/call_infer.bpl" in lines 22-27 pub fn test_res(flag: bool) -> Result i64 i64 {
  ifelse (flag, {
  return Result::ok 1
}, {
  ()
})
  Result::err 2
}

in "tests/testdata/in/call_infer.bpl" in lines 29-34 pub fn test_tuple(flag: bool) -> (Optional i64, i64) {
  ifelse (flag, {
  return (Optional::none (), 0)
}, {
  ()
})
  (Optional::some 7, 1)
}

in "tests/testdata/in/call_infer.bpl" in lines 36-52 pub fn test_collections() -> i64 {
  region r : Global {
  let v = Vec::mk r
  v.push 10
  let m = Map::mk r
  let k = String::from_view (r, "a")
  m.insert (k, 20)
  let s = Set::mk r
  s.insert k
  let h: Holder r = struct{items = Vec::empty (), opt = Optional::none ()}
  let _ = h
  + (+ (v.size (), m.size ()), s.size ())
}
}
