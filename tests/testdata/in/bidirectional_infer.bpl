module bidirectional_infer

imports {
  bapel.core
}

pub type Pair = struct {
  x: i64,
  y: i64
}

pub fn make_vec() -> Optional i64 {
  let v: Optional i64 = Optional::none ();
  v
}

pub fn make_ok_lit() -> Result i64 i32 {
  Result::ok 42
}

pub fn make_err_lit() -> Result i64 i32 {
  Result::err 7
}

pub fn make_ok_vec() -> Result (Optional i64) i32 {
  Result::ok (Optional::none ())
}

pub fn make_ok_struct() -> Result Pair i32 {
  Result::ok (struct { x = 1, y = 2 })
}

pub fn make_ok_tuple() -> Result (i64, i32) (String Static) {
  Result::ok (10, 20)
}

pub fn make_vec_annotated() -> Optional i64 {
  let v: Optional i64 = Optional::none [i64] ();
  v
}

pub fn make_ok_lit_annotated() -> Result i64 i32 {
  Result::ok [i64, i32] 42
}
