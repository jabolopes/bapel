module /* tests/testdata/in/loops.bpl:2 */loops

in "tests/testdata/in/loops.bpl" in lines 4-7
imports {
  /* tests/testdata/in/loops.bpl:5 */bapel.core
  /* tests/testdata/in/loops.bpl:6 */bapel.format
}

in "tests/testdata/in/loops.bpl" in lines 9-16 fn testLoop() -> () {
  let i: i64 = 0
  for < (i, 10) {
  print [i8] 1
  i <- + (i, 1)
}
  ()
}

in "tests/testdata/in/loops.bpl" in lines 18-29 fn testBreakContinueReturn(n: i64) -> i64 {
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

in "tests/testdata/in/loops.bpl" in lines 31-40 fn testTailForLoop(n: i64) -> () {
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

in "tests/testdata/in/loops.bpl" in lines 42-46 fn testTailForEndingWithReturn(n: i64) -> () {
  for > (n, 0) {
  return ()
}
}

in "tests/testdata/in/loops.bpl" in lines 48-52 fn testTailForEndingWithBreak(n: i64) -> () {
  for > (n, 0) {
  break
}
}

in "tests/testdata/in/loops.bpl" in lines 54-58 fn testTailForEndingWithContinue(n: i64) -> () {
  for > (n, 0) {
  continue
}
}

in "tests/testdata/in/loops.bpl" in lines 60-67 fn testInfiniteLoop(n: i64) -> i64 {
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

in "tests/testdata/in/loops.bpl" in lines 69-71 fn checkStep(i: i64) -> Result bool i64 {
  ifelse (< (i, 5), {
  Result.ok true
}, {
  Result.ok false
})
}

in "tests/testdata/in/loops.bpl" in lines 73-79 fn testTryInForCondition() -> Result i64 i64 {
  let i: i64 = 0
  for (checkStep i)? {
  i <- + (i, 1)
  ()
}
  Result.ok i
}

in "tests/testdata/in/loops.bpl" in lines 81-93 fn testBreakInMatch(opt: Optional i64) -> i64 {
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
