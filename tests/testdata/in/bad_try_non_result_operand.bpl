// @expect-error: typecheck
module bad_try_non_result_operand

imports {
  bapel.core
}

pub fn f(x: i64) -> Result i64 i32 {
  let y: i64 = x?;
  Result.ok [i64, i32] y
}
