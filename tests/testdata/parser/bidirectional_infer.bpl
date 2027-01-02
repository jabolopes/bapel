module /* tests/testdata/in/bidirectional_infer.bpl:1 */bidirectional_infer

/* tests/testdata/in/bidirectional_infer.bpl:4-7 */ pub type Pair = struct{x: i64, y: i64}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 9-12 pub fn make_vec() -> Optional i64 {
  let v: Optional i64 = Optional.none ()
  v
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 14-16 pub fn make_ok_lit() -> Result i64 i32 {
  Result.ok 42
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 18-20 pub fn make_err_lit() -> Result i64 i32 {
  Result.err 7
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 22-24 pub fn make_ok_vec() -> Result (Optional i64) i32 {
  Result.ok (Optional.none ())
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 26-28 pub fn make_ok_struct() -> Result Pair i32 {
  Result.ok struct{x = 1, y = 2}
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 30-32 pub fn make_ok_tuple() -> Result (i64, i32) (String Static) {
  Result.ok (10, 20)
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 34-37 pub fn make_vec_annotated() -> Optional i64 {
  let v: Optional i64 = Optional.none [i64] ()
  v
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 39-41 pub fn make_ok_lit_annotated() -> Result i64 i32 {
  Result.ok [i64, i32] 42
}
