module for_in

imports {
  bapel.collections
  bapel.core
  bapel.region
}

pub type Point = struct {
  x: i64,
  y: i64
}

pub type Range = struct {
  cur: i64,
  end: i64
}

impl Iterator i64 for Range {
  fn next(self: &Self) -> Optional i64 {
    if self.cur < self.end {
      let v = self.cur;
      self.cur <- v + 1;
      Optional::some v
    } else {
      Optional::none ()
    }
  }
}

impl Iterable Range for Range {
  fn iter(self: &Self) -> Range {
    *self
  }
}

pub fn test_for_in() -> i64 {
  region r : Global {
    let v = Vec::mk [r, i64] r;
    v.push 1;
    v.push 2;
    v.push 3;

    // 1. Value iteration with continue & break
    let sum = 0;
    for x in v {
      if x == 2 {
        continue;
      }
      sum <- sum + x;
    }

    // 2. Mutable region-pointer iteration (for &x in v)
    for &x in v {
      x.set (x.get () * 10);
    }

    // 3. Discarded element (for _ in v)
    let count = 0;
    for _ in v {
      count <- count + 1;
    }

    // 4. Nested for-in loops
    let pairs = 0;
    for a in v {
      for b in v {
        pairs <- pairs + a + b;
      }
    }

    // 5. Struct iteration by region pointer (zero-copy)
    let pts = Vec::mk [r, Point] r;
    pts.push (struct { x = 3, y = 4 });
    let px = 0;
    for &p in pts {
      px <- px + p.x;
    }

    // 6. Value-only custom Range
    let rng: Range = struct { cur = 0, end = 5 };
    let rsum = 0;
    for i in rng {
      rsum <- rsum + i;
    }

    sum + count + pairs + px + rsum
  }
}
