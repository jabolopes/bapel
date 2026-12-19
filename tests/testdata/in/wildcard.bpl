module wildcard

imports {
  bapel.core
}

pub fn make_ok(x: i64) -> Result i64 i32 {
  Result::ok [i64, i32] x
}

pub fn multiple_wildcards(x: i64) -> i64 {
  let _: i64 = x + 1;
  let _ = x + 2;
  let _: bool = x > 0;
  let _: i64 = if x > 0 { x } else { 0 };
  x
}

pub fn wildcard_with_try(x: i64) -> Result i64 i32 {
  let _: i64 = make_ok x?;
  let _: i64 = make_ok (x + 1)?;
  make_ok (x + 2)?;
  Result::ok [i64, i32] x
}
