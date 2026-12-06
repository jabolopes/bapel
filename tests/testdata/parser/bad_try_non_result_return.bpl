module /* tests/testdata/in/bad_try_non_result_return.in:2 */bad_try_non_result_return

in "tests/testdata/in/bad_try_non_result_return.in" in lines 4-6
imports {
  /* tests/testdata/in/bad_try_non_result_return.in:5 */bapel.core
}

in "tests/testdata/in/bad_try_non_result_return.in" in lines 8-11 pub fn f(x: Result i64 i32) -> i64 {
  let y: i64 = (x)?
  y
}
