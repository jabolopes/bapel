module dot_projection

imports {
  bapel.collections
  bapel.core
  bapel.region
}

pub type Color = variant {
  red (),
  rgb (i32, i32, i32)
}

pub type MyOption ['a] = variant {
  none (),
  some 'a
}

pub type Point = struct {
  x: i64,
  y: i64
}

impl Point {
  fn origin() -> Point {
    struct { x = 0, y = 0 }
  }

  fn sum(self: &Self) -> i64 {
    self.x + self.y
  }
}

pub fn test_variants() -> (Color, Color, MyOption i64, MyOption i64) {
  let c1 = Color.red ();
  let c2 = Color.rgb (1, 2, 3);
  let o1 = MyOption.none [i64] ();
  let o2 = MyOption.some 42;
  (c1, c2, o1, o2)
}

pub fn test_associated() -> i64 {
  let p = Point.origin ();
  let s1 = Point.sum &p;
  let s2 = p.sum ();
  let opt: Optional i64 = Optional.some (s1 + s2);
  let res: Result i64 i64 = Result.ok 10;
  let a = match opt {
    some v => v,
    none _ => 0
  };
  let b = match res {
    ok v => v,
    err e => e
  };
  region r : Global {
    let v = Vec.mk [r, i64] r;
    v.push (a + b);
    v.get 0
  }
}
