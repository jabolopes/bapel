module /* tests/testdata/in/block_semicolon.bpl:1 */block_semicolon

in "tests/testdata/in/block_semicolon.bpl" in lines 3-7
imports {
  /* tests/testdata/in/block_semicolon.bpl:4 */bapel.collections
  /* tests/testdata/in/block_semicolon.bpl:5 */bapel.core
  /* tests/testdata/in/block_semicolon.bpl:6 */bapel.region
}

in "tests/testdata/in/block_semicolon.bpl" in lines 10-12 pub fn push_one ['r](v: Ptr (Vec 'r i64), x: i64) -> () {
  v.push x
  ()
}

in "tests/testdata/in/block_semicolon.bpl" in lines 15-17 pub fn let_only() -> () {
  let x = 42
  ()
}

in "tests/testdata/in/block_semicolon.bpl" in lines 21-67 pub fn test_blocks(flag: bool) -> i64 {
  region r : Global {
  let v = Vec::mk [r, i64] r
  ifelse (flag, {
  v.push 10
  ()
}, {
  ()
})
  let opt = Optional::some 20
  case opt {
    some x -> {
  v.push x
  ()
}
    none _ -> ()
}
  let copy = Vec::mk [r, i64] r
  for x in v {
  copy.push x
  ()
}
  let early = ifelse (! flag, {
  return 0
}, {
  1
})
  let sum = 0
  for x in copy {
  ifelse (== (x, 10), {
  continue
}, {
  ()
})
  sum <- + (sum, x)
  ifelse (> (sum, 100), {
  break
}, {
  ()
})
}
  + (sum, early)
}
}
