module /* tests/testdata/in/loops.in:2 */loops

in "tests/testdata/in/loops.in" in lines 4-6
imports {
  /* tests/testdata/in/loops.in:5 */bapel.core
}

in "tests/testdata/in/loops.in" in lines 8-15 fn testLoop() -> () {
  let i: i64 = 0
  for < (i, 10) {
  core::print [i8] 1
  i <- + (i, 1)
}
  ()
}

in "tests/testdata/in/loops.in" in lines 17-28 fn testBreakContinueReturn(n: i64) -> i64 {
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
}
  sum
}

in "tests/testdata/in/loops.in" in lines 30-39 fn testTailForLoop(n: i64) -> () {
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
  core::print [i8] 1
}
}

in "tests/testdata/in/loops.in" in lines 41-45 fn testTailForEndingWithReturn(n: i64) -> () {
  for > (n, 0) {
  return ()
}
}

in "tests/testdata/in/loops.in" in lines 47-51 fn testTailForEndingWithBreak(n: i64) -> () {
  for > (n, 0) {
  break
}
}

in "tests/testdata/in/loops.in" in lines 53-57 fn testTailForEndingWithContinue(n: i64) -> () {
  for > (n, 0) {
  continue
}
}
