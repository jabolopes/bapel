module /* tests/testdata/in/bidirectional_infer.bpl:1 */bidirectional_infer

in "tests/testdata/in/bidirectional_infer.bpl" in lines 3-5
imports {
  /* tests/testdata/in/bidirectional_infer.bpl:4 */bapel.core
}

/* tests/testdata/in/bidirectional_infer.bpl:7-10 */ pub type Pair = struct{x: i64, y: i64}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 12-15 pub fn make_vec() -> Optional i64 {
  let v: Optional i64 = Optional::none ()
  v
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 17-19 pub fn make_ok_lit() -> Result i64 i32 {
  Result::ok 42
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 21-23 pub fn make_err_lit() -> Result i64 i32 {
  Result::err 7
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 25-27 pub fn make_ok_vec() -> Result (Optional i64) i32 {
  Result::ok (Optional::none ())
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 29-31 pub fn make_ok_struct() -> Result Pair i32 {
  Result::ok struct{x = 1, y = 2}
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 33-35 pub fn make_ok_tuple() -> Result (i64, i32) (String Static) {
  Result::ok (10, 20)
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 37-40 pub fn make_vec_annotated() -> Optional i64 {
  let v: Optional i64 = Optional::none [i64] ()
  v
}

in "tests/testdata/in/bidirectional_infer.bpl" in lines 42-44 pub fn make_ok_lit_annotated() -> Result i64 i32 {
  Result::ok [i64, i32] 42
}
