module callback_ffi

imports {
  bapel.core
}

fn invoke0(cb: () -> i64) -> i64 {
  cb ()
}

fn invoke1(cb: i64 -> i64, a: i64) -> i64 {
  cb a
}

fn invoke2(cb: (i64, i64) -> i64, a: i64, b: i64) -> i64 {
  cb (a, b)
}

fn add_pair(x: i64, y: i64) -> i64 {
  x + y
}

fn zero_fn() -> i64 {
  42
}

pub fn test_callbacks() -> i64 {
  let r0 = invoke0 zero_fn;
  let r1 = invoke0 (fn(_: ()) { 10 });
  let r2 = invoke2 (add_pair, 3, 4);
  let r3 = invoke1 (fn(x: i64) { x * 2 }, 5);
  r0 + r1 + r2 + r3
}
