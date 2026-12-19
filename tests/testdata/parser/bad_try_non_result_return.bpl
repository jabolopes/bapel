module /* tests/testdata/in/bad_try_non_result_return.bpl:2 */bad_try_non_result_return

in "tests/testdata/in/bad_try_non_result_return.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_try_non_result_return.bpl:5 */bapel.core
}

in "tests/testdata/in/bad_try_non_result_return.bpl" in lines 8-11 pub fn f(x: Result i64 i32) -> i64 {
  let y: i64 = (x)?
  y
}
