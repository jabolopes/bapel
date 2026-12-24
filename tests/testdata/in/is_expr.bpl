module is_expr

imports {
  bapel.core
}

pub type Val = variant {
  none (),
  num i64,
  pair (i64, i64),
  node struct { x: i64, y: i64 }
}

pub fn check_bool(v: Val) -> bool {
  let a = v is num;
  let b = v is num _;
  let c = !(v is none);
  a && b && c
}

pub fn if_is_basic(a: Optional i64, b: Optional i64) -> i64 {
  let out = 0;
  if a is some x && b is some y && x > y {
    out <- x + y;
  }
  out
}

pub fn if_is_by_ref(v: &Val) -> i64 {
  if *v is num &n {
    *n <- *n + 10;
  }
  if *v is pair (a, &b) {
    *b <- a + *b;
  }
  if *v is node { x, &y } {
    *y <- x + *y;
  }
  match *v {
    num n => n,
    pair (_, b) => b,
    node { x: _, y } => y,
    none _ => 0
  }
}

fn next_val(cur: &i64) -> Optional i64 {
  if *cur <= 0 {
    return Optional.none ();
  }
  let v = *cur;
  *cur <- v - 1;
  Optional.some v
}

pub fn for_is_loop(n: i64) -> i64 {
  let cur = n;
  let sum = 0;
  for next_val &cur is some x {
    sum <- sum + x;
  }
  sum
}
