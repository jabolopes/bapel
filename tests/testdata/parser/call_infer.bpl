module /* tests/testdata/in/call_infer.in:1 */call_infer

in "tests/testdata/in/call_infer.in" in lines 3-6
imports {
  /* tests/testdata/in/call_infer.in:4 */bapel.core
  /* tests/testdata/in/call_infer.in:5 */bapel.region
}

/* tests/testdata/in/call_infer.in:8-11 */ type Holder :: Region -> ∗ = fun (r) (struct{items: Vec 'r i64, opt: Optional i64})

in "tests/testdata/in/call_infer.in" in lines 13-19 pub fn test_opt(flag: bool) -> Optional i64 {
  ifelse (flag, {
  Optional::make_optional 42
}, {
  Optional::none ()
})
}

in "tests/testdata/in/call_infer.in" in lines 21-26 pub fn test_res(flag: bool) -> Result i64 i64 {
  ifelse (flag, {
  return Result::ok 1
}, {
  ()
})
  Result::err 2
}

in "tests/testdata/in/call_infer.in" in lines 28-33 pub fn test_tuple(flag: bool) -> (Optional i64, i64) {
  ifelse (flag, {
  return (Optional::none (), 0)
}, {
  ()
})
  (Optional::make_optional 7, 1)
}

in "tests/testdata/in/call_infer.in" in lines 35-51 pub fn test_collections() -> i64 {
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
