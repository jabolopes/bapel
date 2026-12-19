module /* tests/testdata/in/scoping.bpl:1 */scoping

/* tests/testdata/in/scoping.bpl:3-6 */ pub type Opt :: ∗ -> ∗ = fun (a) (variant{none (), some 'a})

in "tests/testdata/in/scoping.bpl" in lines 8-15 pub fn nested_block_shadow() -> i64 {
  let x: i64 = 10
  let b: bool = {
  let x: bool = true
  x
}
  ifelse (b, {
  + (x, 1)
}, {
  x
})
}

in "tests/testdata/in/scoping.bpl" in lines 17-27 pub fn sibling_blocks() -> i64 {
  let a: i64 = {
  let y: i64 = 5
  y
}
  let b: bool = {
  let y: bool = true
  y
}
  ifelse (b, {
  a
}, {
  0
})
}

in "tests/testdata/in/scoping.bpl" in lines 29-33 pub fn lambda_shadow() -> i64 {
  let x: i64 = 42
  let f: bool -> bool = \(x: bool) -> {
  x
}
  ifelse (f true, {
  x
}, {
  0
})
}

in "tests/testdata/in/scoping.bpl" in lines 35-42 pub fn match_arm_shadow(o: Opt bool) -> i64 {
  let v: i64 = 7
  let b: bool = case o {
    none _ -> false
    some v -> v
}
  ifelse (b, {
  v
}, {
  0
})
}
