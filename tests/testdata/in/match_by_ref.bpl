module match_by_ref

imports {
  bapel.core
}

pub type Counter = variant {
  empty (),
  value struct { n: i64 }
}

pub fn increment(c: &Counter) -> i64 {
  match *c {
    empty _ => 0,
    value &v => {
      v.n <- v.n + 1;
      v.n
    }
  }
}

pub fn peek(c: &Counter) -> i64 {
  match *c {
    empty _ => 0,
    value &v => v.n
  }
}
