module /* tests/testdata/in/bidir_lambda.bpl:1 */bidir_lambda

in "tests/testdata/in/bidir_lambda.bpl" in lines 3-6
imports {
  /* tests/testdata/in/bidir_lambda.bpl:4 */bapel.region
  /* tests/testdata/in/bidir_lambda.bpl:5 */bapel.sync
}

in "tests/testdata/in/bidir_lambda.bpl" in lines 8-10 fn apply(f: i64 -> i64, x: i64) -> i64 {
  f x
}

in "tests/testdata/in/bidir_lambda.bpl" in lines 12-14 pub fn test_plain() -> i64 {
  apply (\(x) -> {
  + (x, 1)
}, 41)
}

/* tests/testdata/in/bidir_lambda.bpl:17-19 */ type Box :: Region -> ∗ = fun (r) (struct{val: String 'r})

in "tests/testdata/in/bidir_lambda.bpl" in lines 21-30 pub fn test_sync ['r](reg: RegionHandle 'r) -> i64 {
  let sr: SyncRegion 'r Box = SyncRegion::mk (reg, Λ'creg. \(creg: RegionHandle 'creg) -> {
  let b: Box 'creg = struct{val = "hi"}
  b
})
  sr.lock (\(creg) -> \(b) -> {
  let s = b.val.clone_into creg
  s.size ()
})
}
