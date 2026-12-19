// @expect-error: infer
module bad_try_non_result_return

imports {
  bapel.core
}

pub fn f(x: Result i64 i32) -> i64 {
  let y: i64 = x?;
  y
}
