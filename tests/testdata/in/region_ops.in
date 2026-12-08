module region_ops

imports {
  bapel.core
  bapel.region
}

pub type Node = struct {
  val: i64
}

fn readNode ['r: Region](p: 'r.Ptr Node) -> i64 {
  if !(p.is_set ()) {
    return 0;
  }
  p.val
}

fn testRegionAllocAndDefer() -> i64 {
  let result: i64 = 0;
  region rpc : Global {
    let p: rpc.MutPtr Node = rpc.alloc (struct { val = 10 });
    if p.is_set () {
      p.val <- 42;
      result <- readNode [rpc] p;
    }
    rpc.defer (fn (_: ()) {
      ()
    });
    if rpc.is_oom () {
      result <- -1;
    }
    region child : rpc {
      let c: child.MutPtr Node = child.alloc (struct { val = 7 });
      if c.is_set () {
        result <- result + readNode [child] c;
      }
    };
  };
  result
}
