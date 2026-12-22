// @expect-error: typecheck
module bad_try_mismatched_error

imports {
  bapel.core
}

pub fn f(x: Result i64 i32) -> Result i64 bool {
  let y: i64 = x?;
  Result.ok [i64, bool] y
}
