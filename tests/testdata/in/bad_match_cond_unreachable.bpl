// @expect-error: normalize
module bad_match_cond_unreachable


pub fn f(x: i64) -> i64 {
  match {
    _ => 0,
    x > 0 => 1
  }
}
