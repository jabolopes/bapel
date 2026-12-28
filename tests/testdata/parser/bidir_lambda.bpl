module /* tests/testdata/in/bidir_lambda.bpl:1 */bidir_lambda

in "tests/testdata/in/bidir_lambda.bpl" in lines 3-7
imports {
  /* tests/testdata/in/bidir_lambda.bpl:4 */bapel.core
  /* tests/testdata/in/bidir_lambda.bpl:5 */bapel.region
  /* tests/testdata/in/bidir_lambda.bpl:6 */bapel.sync
}

in "tests/testdata/in/bidir_lambda.bpl" in lines 9-11 fn apply(f: i64 -> i64, x: i64) -> i64 {
  f x
}

in "tests/testdata/in/bidir_lambda.bpl" in lines 13-15 pub fn test_plain() -> i64 {
  apply (\(x) -> {
  + (x, 1)
}, 41)
}

/* tests/testdata/in/bidir_lambda.bpl:18-20 */ type Box :: Region -> ∗ = fun (r) (struct{val: String 'r})

in "tests/testdata/in/bidir_lambda.bpl" in lines 22-31 pub fn test_sync ['r](reg: RegionHandle 'r) -> i64 {
  let sr: SyncRegion 'r Box = SyncRegion::mk (reg, Λ'creg. \(creg: RegionHandle 'creg) -> {
  let b: Box 'creg = struct{val = "hi"}
  b
})
  sr.lock (\(creg) -> \(b) -> {
  let s = b.val.clone_into creg
  s.size ()
})
}
