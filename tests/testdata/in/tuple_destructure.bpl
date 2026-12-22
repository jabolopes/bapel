module tuple_destructure

imports {
  bapel.collections
  bapel.core
  bapel.region
}

pub type Pair = variant {
  none (),
  pair (i64, i64)
}

pub fn let_destructure() -> i64 {
  let (a, b) = (10, 20);
  let (c, (d, _)) = (1, (2, 3));
  let (x, &y) = (100, 200);
  *y <- *y + 1;
  let v = 5;
  let &z = v;
  *z <- *z + 1;
  a + b + c + d + x + *y + *z
}

pub fn match_destructure(p: Pair) -> i64 {
  match p {
    none _ => 0,
    pair (a, b) => a + b
  }
}

pub fn for_destructure ['r: Region](m: &Map 'r i64 i64) -> i64 {
  let sum = 0;
  for (k, v) in *m {
    sum <- sum + k + v;
  };
  sum
}
