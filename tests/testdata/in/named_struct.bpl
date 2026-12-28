module named_struct

imports {
  bapel.collections
  bapel.core
  bapel.region
  bapel.sync
}

pub type Point = struct {
  x: i64,
  y: i64
}

pub fn make_point() -> Point {
  let p = struct Point { x = 1, y = 2 };
  p
}

scope ['r: Region] {
  pub type Box = struct {
    val: String 'r
  }

  pub fn test_vec_and_sync(reg: RegionHandle 'r) -> i64 {
    let pts = Vec.mk reg;
    pts.push (struct Point { x = 10, y = 20 });
    let sr: SyncRegion 'r Box = sync region creg : reg {
      let s = "hello".clone_into creg;
      struct Box { val = s }
    };
    sr.lock (fn [pts] (creg, b) {
      let s = b.val.clone_into creg;
      s.size () + pts.size ()
    })
  }
}
