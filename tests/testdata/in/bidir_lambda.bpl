module bidir_lambda

imports {
  bapel.core
  bapel.region
  bapel.sync
}

fn apply(f: i64 -> i64, x: i64) -> i64 {
  f x
}

pub fn test_plain() -> i64 {
  apply (fn (x) { x + 1 }, 41)
}

scope ['r: Region] {
  type Box = struct {
    val: String 'r
  }

  pub fn test_sync(reg: RegionHandle 'r) -> i64 {
    let sr: SyncRegion 'r Box = sync region creg : reg {
      let b: Box 'creg = struct { val = "hi" };
      b
    };
    sr.lock (fn (creg, b) {
      let s = b.val.clone_into creg;
      s.size ()
    })
  }
}
