module match_cond

imports {
  bapel.core
}

pub fn classify(a: Optional i64, b: Optional i64, c: i64) -> i64 {
  match {
    a is some x && b is some y && x > y => x + y,
    a is some x && x > 0 => x,
    c == 42 => 42,
    _ => 0
  }
}

pub fn update_first(a: &Optional i64, b: &Optional i64) -> () {
  match {
    *a is some &x => { *x <- *x + 1; },
    *b is some &y => { *y <- *y + 2; }
  }
}
