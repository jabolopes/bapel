module /* tests/testdata/in/is_expr.bpl:1 */is_expr

in "tests/testdata/in/is_expr.bpl" in lines 3-5
imports {
  /* tests/testdata/in/is_expr.bpl:4 */bapel.core
}

/* tests/testdata/in/is_expr.bpl:7-12 */ pub type Val = variant{none (), num i64, pair (i64, i64), node struct{x: i64, y: i64}}

in "tests/testdata/in/is_expr.bpl" in lines 14-19 pub fn check_bool(v: Val) -> bool {
  let a = (v is num _)
  let b = (v is num _)
  let c = ! (v is none _)
  && (&& (a, b), c)
}

in "tests/testdata/in/is_expr.bpl" in lines 21-27 pub fn if_is_basic(a: Optional i64, b: Optional i64) -> i64 {
  let out = 0
  ifelse (&& (&& ((a is some x), (b is some y)), > (x, y)), {
  out <- + (x, y)
  ()
}, {
  ()
})
  out
}

in "tests/testdata/in/is_expr.bpl" in lines 29-45 pub fn if_is_by_ref(v: Ptr Val) -> i64 {
  ifelse ((Ptr::get v is num &n), {
  Ptr::get n <- + (Ptr::get n, 10)
  ()
}, {
  ()
})
  ifelse ((Ptr::get v is pair (a, &b)), {
  Ptr::get b <- + (a, Ptr::get b)
  ()
}, {
  ()
})
  ifelse ((Ptr::get v is node {x: x, y: &y}), {
  Ptr::get y <- + (x, Ptr::get y)
  ()
}, {
  ()
})
  case Ptr::get v {
    num n -> n
    pair (_, b) -> b
    node {x: _, y: y} -> y
    none _ -> 0
}
}

in "tests/testdata/in/is_expr.bpl" in lines 47-54 fn next_val(cur: Ptr i64) -> Optional i64 {
  ifelse (<= (Ptr::get cur, 0), {
  return Optional.none ()
}, {
  ()
})
  let v = Ptr::get cur
  Ptr::get cur <- - (v, 1)
  Optional.some v
}

in "tests/testdata/in/is_expr.bpl" in lines 56-63 pub fn for_is_loop(n: i64) -> i64 {
  let cur = n
  let sum = 0
  for (next_val (Ptr::mk cur) is some x) {
  sum <- + (sum, x)
  ()
}
  sum
}
