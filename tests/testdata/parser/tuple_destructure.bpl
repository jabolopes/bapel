module /* tests/testdata/in/tuple_destructure.bpl:1 */tuple_destructure

in "tests/testdata/in/tuple_destructure.bpl" in lines 3-7
imports {
  /* tests/testdata/in/tuple_destructure.bpl:4 */bapel.collections
  /* tests/testdata/in/tuple_destructure.bpl:5 */bapel.core
  /* tests/testdata/in/tuple_destructure.bpl:6 */bapel.region
}

/* tests/testdata/in/tuple_destructure.bpl:9-12 */ pub type Pair = variant{none (), pair (i64, i64)}

in "tests/testdata/in/tuple_destructure.bpl" in lines 14-23 pub fn let_destructure() -> i64 {
  let (a, b) = (10, 20)
  let (c, (d, _)) = (1, (2, 3))
  let (x, &y) = (100, 200)
  Ptr::get y <- + (Ptr::get y, 1)
  let v = 5
  let &z = v
  Ptr::get z <- + (Ptr::get z, 1)
  + (+ (+ (+ (+ (+ (a, b), c), d), x), Ptr::get y), Ptr::get z)
}

in "tests/testdata/in/tuple_destructure.bpl" in lines 25-30 pub fn match_destructure(p: Pair) -> i64 {
  case p {
    none _ -> 0
    pair (a, b) -> + (a, b)
}
}

in "tests/testdata/in/tuple_destructure.bpl" in lines 32-38 pub fn for_destructure ['r](m: Ptr (Map 'r i64 i64)) -> i64 {
  let sum = 0
  for (k, v) in Ptr::get m {
  sum <- + (+ (sum, k), v)
  ()
}
  sum
}
