module /* tests/testdata/in/bad_try_mismatched_error.bpl:2 */bad_try_mismatched_error

in "tests/testdata/in/bad_try_mismatched_error.bpl" in lines 5-8 pub fn f(x: Result i64 i32) -> Result i64 bool {
  let y: i64 = (x)?
  Result.ok [i64, bool] y
}
