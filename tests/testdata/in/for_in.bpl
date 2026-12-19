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

    // 6. Range (bapel.collections)
    let rsum = 0;
    for i in Range::mk (0, 5) {
      rsum <- rsum + i;
    }

    // 7. Slice (value & read-only region pointer)
    let sl = v.as_slice ();
    let ssum = 0;
    for x in sl {
      ssum <- ssum + x;
    }
    for &x in sl {
      ssum <- ssum + x.get ();
    }

    // 8. MutSlice (value & mutable region pointer)
    let msl = v.as_mut_slice ();
    for &x in msl {
      x.set (x.get () + 1);
    }
    let msum = 0;
    for x in msl {
      msum <- msum + x;
    }

    // 9. Map (entries by value)
    let mp = Map::mk [r, i64, i64] r;
    mp.insert (1, 10);
    mp.insert (2, 20);
    let map_sum = 0;
    for kv in mp {
      map_sum <- map_sum + kv.0 + kv.1;
    }

    // 10. Set (elements by value)
    let st = Set::mk [r, i64] r;
    st.insert 5;
    st.insert 7;
    let set_sum = 0;
    for k in st {
      set_sum <- set_sum + k;
    }

    sum + count + pairs + px + rsum + ssum + msum + map_sum + set_sum
  }
}
