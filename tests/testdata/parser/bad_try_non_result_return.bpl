module /* tests/testdata/in/bad_try_non_result_return.bpl:2 */bad_try_non_result_return

in "tests/testdata/in/bad_try_non_result_return.bpl" in lines 5-8 pub fn f(x: Result i64 i32) -> i64 {
  let y: i64 = (x)?
  y
}
