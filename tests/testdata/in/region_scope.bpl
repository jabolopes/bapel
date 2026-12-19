module region_scope

imports {
  bapel.core
  bapel.region
}

pub type Node = struct {
  val: i64
}

scope ['r: Region] {
  fn readNode(p: 'r.Ptr Node) -> i64 {
    if !(p.is_set ()) {
      return 0;
    }
    p.val
  }

  fn sumTwo(a: 'r.Ptr Node, b: 'r.Ptr Node) -> i64 {
    (readNode ['r] a) + (readNode ['r] b)
  }
}

scope ['r: Region](reg: RegionHandle 'r) {
  fn makeNode(v: i64) -> 'r.MutPtr Node {
    reg.alloc (struct { val = v })
  }
}

scope ['r: Region](offset: i64) {
  fn readWithOffset(p: 'r.Ptr Node) -> i64 {
    if !(p.is_set ()) {
      return 0;
    }
    p.val + offset
  }
}

fn testRegionScope() -> i64 {
  region rpc : Global {
    let a: rpc.MutPtr Node = makeNode [rpc] (rpc, 10);
    let b: rpc.MutPtr Node = rpc.alloc (struct { val = 20 });
    let s: i64 = sumTwo [rpc] (a, b);
    let w: i64 = readWithOffset [rpc] (5, a);
    s + w
  }
}
