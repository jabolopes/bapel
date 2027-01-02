module /* tests/testdata/in/errors.bpl:1 */errors

in "tests/testdata/in/errors.bpl" in lines 3-6
imports {
  /* tests/testdata/in/errors.bpl:4 */bapel.core
  /* tests/testdata/in/errors.bpl:5 */bapel.error
}

/* tests/testdata/in/errors.bpl:8-11 */ pub type MyError = variant{bad_input (), missing ()}

in "tests/testdata/in/errors.bpl" in lines 13-20 impl Error for MyError {
  in "tests/testdata/in/errors.bpl" in lines 14-19 fn error_code(self: Ptr Self) -> ErrorCode {
  case Ptr::get self {
    bad_input _ -> variant{ErrorCode invalid_argument = ()}
    missing _ -> variant{ErrorCode not_found = ()}
}
}
}

/* tests/testdata/in/errors.bpl:22-25 */ pub type Pair = struct{a: i64, b: i64}

in "tests/testdata/in/errors.bpl" in lines 27-29 pub fn make_ok(x: i64) -> Result i64 MyError {
  Result.ok [i64, MyError] x
}

in "tests/testdata/in/errors.bpl" in lines 31-33 pub fn make_err() -> Result i64 MyError {
  Result.err [i64, MyError] variant{MyError bad_input = ()}
}

in "tests/testdata/in/errors.bpl" in lines 35-38 pub fn propagate_basic(x: i64) -> Result i64 MyError {
  let v: i64 = (make_ok x)?
  Result.ok [i64, MyError] (+ (v, 1))
}

in "tests/testdata/in/errors.bpl" in lines 40-46 pub fn propagate_nested(x: i64) -> Result Pair MyError {
  let p: Pair = struct{a = (make_ok x)?, b = (make_ok (+ (x, 1)))?}
  Result.ok [Pair, MyError] p
}

in "tests/testdata/in/errors.bpl" in lines 48-57 pub fn propagate_in_loop(n: i64) -> Result i64 MyError {
  let sum: i64 = 0
  let i: i64 = 0
  for < (i, n) {
  let v: i64 = (make_ok i)?
  sum <- + (sum, v)
  i <- + (i, 1)
  ()
}
  Result.ok [i64, MyError] sum
}

in "tests/testdata/in/errors.bpl" in lines 59-63 pub fn propagate_assign(x: i64) -> Result i64 MyError {
  let acc: i64 = 0
  acc <- (make_ok x)?
  Result.ok [i64, MyError] acc
}

in "tests/testdata/in/errors.bpl" in lines 65-72 pub fn check_helpers(x: i64) -> i32 {
  let r: Result i64 MyError = make_ok x
  let _ok: bool = r.is_ok ()
  let _err: bool = r.is_err ()
  let _u: i64 = r.unwrap_or 0
  let code: ErrorCode = r.error_code ()
  code.to_i32 ()
}
