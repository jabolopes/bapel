module /* tests/testdata/in/bad_try_mismatched_error.in:2 */bad_try_mismatched_error

in "tests/testdata/in/bad_try_mismatched_error.in" in lines 4-6
imports {
  /* tests/testdata/in/bad_try_mismatched_error.in:5 */bapel.core
}

in "tests/testdata/in/bad_try_mismatched_error.in" in lines 8-11 pub fn f(x: Result i64 i32) -> Result i64 bool {
  let y: i64 = (x)?
  Result::ok [i64] [bool] y
}
