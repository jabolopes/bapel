module /* tests/testdata/in/loops.bpl:2 */loops

in "tests/testdata/in/loops.bpl" in lines 4-6
imports {
  /* tests/testdata/in/loops.bpl:5 */bapel.core
}

in "tests/testdata/in/loops.bpl" in lines 8-15 fn testLoop() -> () {
  let i: i64 = 0
  for < (i, 10) {
  print [i8] 1
  i <- + (i, 1)
}
  ()
}

in "tests/testdata/in/loops.bpl" in lines 17-28 fn testBreakContinueReturn(n: i64) -> i64 {
  let i: i64 = 0
  let sum: i64 = 0
  for < (i, n) {
  i <- + (i, 1)
  ifelse (== (i, 2), {
  continue
}, {
  ()
})
  ifelse (== (i, 5), {
  break
}, {
  ()
})
  ifelse (== (i, 9), {
  return 99
}, {
  ()
})
  sum <- + (sum, i)
  ()
}
  sum
}

in "tests/testdata/in/loops.bpl" in lines 30-39 fn testTailForLoop(n: i64) -> () {
  let i: i64 = 0
  for < (i, n) {
  i <- + (i, 1)
  ifelse (== (i, 2), {
  continue
}, {
  ()
})
  ifelse (== (i, 5), {
  break
}, {
  ()
})
  ifelse (== (i, 9), {
  return ()
}, {
  ()
})
  print [i8] 1
  ()
}
}

in "tests/testdata/in/loops.bpl" in lines 41-45 fn testTailForEndingWithReturn(n: i64) -> () {
  for > (n, 0) {
  return ()
}
}

in "tests/testdata/in/loops.bpl" in lines 47-51 fn testTailForEndingWithBreak(n: i64) -> () {
  for > (n, 0) {
  break
}
}

in "tests/testdata/in/loops.bpl" in lines 53-57 fn testTailForEndingWithContinue(n: i64) -> () {
  for > (n, 0) {
  continue
}
}

in "tests/testdata/in/loops.bpl" in lines 59-66 fn testInfiniteLoop(n: i64) -> i64 {
  let i: i64 = 0
  for {
  ifelse (>= (i, n), {
  break
}, {
  ()
})
  i <- + (i, 1)
  ()
}
  i
}

in "tests/testdata/in/loops.bpl" in lines 68-70 fn checkStep(i: i64) -> Result bool i64 {
  ifelse (< (i, 5), {
  Result::ok true
}, {
  Result::ok false
})
}

in "tests/testdata/in/loops.bpl" in lines 72-78 fn testTryInForCondition() -> Result i64 i64 {
  let i: i64 = 0
  for (checkStep i)? {
  i <- + (i, 1)
  ()
}
  Result::ok i
}

in "tests/testdata/in/loops.bpl" in lines 80-92 fn testBreakInMatch(opt: Optional i64) -> i64 {
  let sum: i64 = 0
  for {
  case opt {
    some v -> {
  sum <- + (sum, v)
  break
}
    none _ -> {
  break
}
}
}
  sum
}
