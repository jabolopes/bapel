module /* tests/testdata/in/callback_ffi.bpl:1 */callback_ffi

in "tests/testdata/in/callback_ffi.bpl" in lines 4-6 fn invoke0(cb: () -> i64) -> i64 {
  cb ()
}

in "tests/testdata/in/callback_ffi.bpl" in lines 8-10 fn invoke1(cb: i64 -> i64, a: i64) -> i64 {
  cb a
}

in "tests/testdata/in/callback_ffi.bpl" in lines 12-14 fn invoke2(cb: (i64, i64) -> i64, a: i64, b: i64) -> i64 {
  cb (a, b)
}

in "tests/testdata/in/callback_ffi.bpl" in lines 16-18 fn add_pair(x: i64, y: i64) -> i64 {
  + (x, y)
}

in "tests/testdata/in/callback_ffi.bpl" in lines 20-22 fn zero_fn() -> i64 {
  42
}

in "tests/testdata/in/callback_ffi.bpl" in lines 24-30 pub fn test_callbacks() -> i64 {
  let r0 = invoke0 zero_fn
  let r1 = invoke0 (\(_: ()) -> {
  10
})
  let r2 = invoke2 (add_pair, 3, 4)
  let r3 = invoke1 (\(x: i64) -> {
  * (x, 2)
}, 5)
  + (+ (+ (r0, r1), r2), r3)
}
