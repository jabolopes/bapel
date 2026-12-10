module /* tests/testdata/in/bidirectional_infer.in:1 */bidirectional_infer

in "tests/testdata/in/bidirectional_infer.in" in lines 3-6
imports {
  /* tests/testdata/in/bidirectional_infer.in:4 */bapel.core
  /* tests/testdata/in/bidirectional_infer.in:5 */bapel.stl
}

/* tests/testdata/in/bidirectional_infer.in:8-11 */ pub type Pair = struct{x: i64, y: i64}

in "tests/testdata/in/bidirectional_infer.in" in lines 13-16 pub fn make_vec() -> stl::vector i64 {
  let v: stl::vector i64 = stl::vector::mk ()
  v
}

in "tests/testdata/in/bidirectional_infer.in" in lines 18-20 pub fn make_ok_lit() -> Result i64 i32 {
  Result::ok 42
}

in "tests/testdata/in/bidirectional_infer.in" in lines 22-24 pub fn make_err_lit() -> Result i64 i32 {
  Result::err 7
}

in "tests/testdata/in/bidirectional_infer.in" in lines 26-28 pub fn make_ok_vec() -> Result (stl::vector i64) i32 {
  Result::ok (stl::vector::mk ())
}

in "tests/testdata/in/bidirectional_infer.in" in lines 30-32 pub fn make_ok_struct() -> Result Pair i32 {
  Result::ok struct{x = 1, y = 2}
}

in "tests/testdata/in/bidirectional_infer.in" in lines 34-36 pub fn make_ok_tuple() -> Result (i64, i32) stl::string {
  Result::ok (10, 20)
}

in "tests/testdata/in/bidirectional_infer.in" in lines 38-41 pub fn make_vec_annotated() -> stl::vector i64 {
  let v: stl::vector i64 = stl::vector::mk [i64] ()
  v
}

in "tests/testdata/in/bidirectional_infer.in" in lines 43-45 pub fn make_ok_lit_annotated() -> Result i64 i32 {
  Result::ok [i64, i32] 42
}
