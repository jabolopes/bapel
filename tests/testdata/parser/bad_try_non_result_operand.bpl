module /* tests/testdata/in/bad_try_non_result_operand.bpl:2 */bad_try_non_result_operand

in "tests/testdata/in/bad_try_non_result_operand.bpl" in lines 4-6
imports {
  /* tests/testdata/in/bad_try_non_result_operand.bpl:5 */bapel.core
}

in "tests/testdata/in/bad_try_non_result_operand.bpl" in lines 8-11 pub fn f(x: i64) -> Result i64 i32 {
  let y: i64 = (x)?
  Result::ok [i64, i32] y
}
