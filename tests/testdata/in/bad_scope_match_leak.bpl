// @expect-error: infer
module bad_scope_match_leak

pub type Opt = variant {
  none (),
  some i64
}

pub fn f(o: Opt) -> i64 {
  let _: i64 = match o {
    none _ => 0,
    some v => v
  };
  v
}
